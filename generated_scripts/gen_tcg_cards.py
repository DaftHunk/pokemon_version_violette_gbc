#!/usr/bin/env python3
"""Generate the TCG card and Pinball place assets from the PNGs.

Usage: python generated_scripts/gen_tcg_cards.py    (run it by hand, make
never runs it)

Two sets share the same viewer (engine/tcg_viewer.asm) and the same frozen
format; they only differ by their directory and their labels:
  - gfx/tcg: the TCG cards, indexed by the photo album
    (engine/menu/photo_album.asm: names, hints, one event flag per card);
  - gfx/pinball: the Pinball places, shown straight from the map scripts,
    no photo album, no unlock event.

Scope (06/12): the generator owns ONLY the per-image asset files and their
hookup in the asm build; every name, index and order decision is yours.
The hand-maintained constants files are the MASTER LISTS:
constants/tcg_cards.asm and constants/pinball_places.asm, written with the
project's const_def/const idiom (auto-incrementing, like item_constants):
the LINE ORDER of the `const TCG_CARD_*` / `const PINBALL_PLACE_*` lines
IS the card order, and the *_COUNT lines are `EQU const_value` (computed
by rgbasm itself). For every gfx/<set>/<name>.png the generator refreshes
<name>.hex and the quantized <name>.q.png (via extract_tcg_palette.py,
rewritten only when they change), then regenerates four files FOLLOWING
that line order:
  - gfx/tcg.asm and gfx/pinball.asm: one ROMX section per image, INCBIN
    labels + size ASSERTs;
  - data/tcg_cards.asm and data/pinball_places.asm: the viewer's 8-byte
    entry table, each entry tagged with its index in comment.
It fails loudly on any mismatch in either direction: a PNG without its
const line, a const line without its PNG (the stem must match the
constant name lowercased), or a missing *_COUNT line. Nothing is ever
deleted: removing an image and its generated files is a manual step (a
stale .2bpp that nothing INCBINs is inert).

The card binaries (.2bpp/.gbcpal/.attrmap) are NOT built here: make's
rules build them from the .q.png/.hex.

So adding an image is: drop the PNG in gfx/tcg or gfx/pinball (same name
as the constant, lowercased), add a `const TCG_CARD_<NAME>` line WHERE YOU
WANT IT in the constants file, run this script, then use the constant in
a map script (ld d, TCG_CARD_<NAME> / callba DisplayTCGCard, or ld d,
PINBALL_PLACE_<NAME> / callba DisplayPinballPlace). The state file
gfx/tcg.state (names, sizes, mtimes of both sets' PNGs, of the two
constants files and of the two generator scripts) makes a run with no
changes a no-op; it only exits early when the four generated asm files
exist too.

Viewer limits enforced here:
  - image size exactly 16x12 tiles (128x96 px): every card is the same
    frozen size (see TCG_CARD_WIDTH/TCG_CARD_HEIGHT in
    engine/tcg_viewer.asm; the overlay covers BG rows 0-11 above the text
    box and the attrmap buffer holds 192 tiles);
  - at most 4 palettes (the viewer maps them to BG palettes 4-7; palettes
    0-3 belong to the game, and a 5th would wrap into palette 0).
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # repo root
CARD_W_TILES = 16  # frozen card size, matches TCG_CARD_WIDTH
CARD_H_TILES = 12  # frozen card size, matches TCG_CARD_HEIGHT
MAX_PALS = 4

# The two image sets. 'label' builds the gfx/attrmap/pal labels (PinballGFX_
# Celadoncity...), 'table' the entry table read by the viewer entry point,
# 'consts' the hand-maintained master list, 'const' the constant prefix,
# 'count' the total constant.
SETS = [
	{
		'dir': 'tcg',
		'gfx': 'gfx/tcg.asm',
		'data': 'data/tcg_cards.asm',
		'consts': 'constants/tcg_cards.asm',
		'const': 'TCG_CARD_',
		'count': 'TCG_CARD_COUNT',
		'label': 'TCGCard',
		'table': 'TCGCardTable',
		'human': 'TCG card',
		'item': 'carte',
		'plural': 'cartes',
	},
	{
		'dir': 'pinball',
		'gfx': 'gfx/pinball.asm',
		'data': 'data/pinball_places.asm',
		'consts': 'constants/pinball_places.asm',
		'const': 'PINBALL_PLACE_',
		'count': 'PINBALL_PLACE_COUNT',
		'label': 'Pinball',
		'table': 'PinballPlaceTable',
		'human': 'Pinball place',
		'item': 'lieu',
		'plural': 'lieux',
	},
]

sys.path.insert(0, os.path.join(ROOT, 'generated_scripts'))
import extract_tcg_palette as extract


def camel(name):
	"""surfing_pikachu_lv13 -> SurfingPikachuLv13"""
	parts = [p for p in re.split(r'[^0-9A-Za-z]+', name) if p]
	return ''.join(p[:1].upper() + p[1:] for p in parts)


def read_order(s):
	"""Parse the hand-maintained constants file (s['consts']): the LINE
	ORDER of the `const TCG_CARD_*` / `const PINBALL_PLACE_*` lines IS the
	card order (const_def/const auto-number them, so there is no index to
	maintain: insert a line anywhere). The constants file is the master
	list, the generated files follow it. Returns [(stem, png_name), ...]
	in line order, or exits loudly on any mismatch in either direction."""
	path = os.path.join(ROOT, s['consts'])
	try:
		text = open(path, 'r').read()
	except OSError:
		raise SystemExit(s['consts'] + ' introuvable : c\'est la liste maitresse '
						 '(const_def/const + ' + s['count'] + '), cree-la a la main')
	stems = []
	for line in text.splitlines():
		m = re.match(r'\s*const\s+([A-Za-z_][A-Za-z0-9_]*)', line)
		if not m:
			continue
		name = m.group(1)
		if name.startswith(s['const']):
			stems.append(name[len(s['const']):].lower())
	if not stems:
		raise SystemExit(s['consts'] + ' : aucune ligne "const ' + s['const']
						 + '..." (l\'ordre des lignes EST l\'ordre des ' + s['plural'] + ')')
	if not re.search(r'^\s*' + s['count'] + r'\s+EQU\b', text, re.M):
		raise SystemExit(s['consts'] + ' : manque la ligne "' + s['count']
						 + ' EQU const_value" (l\'album et les ASSERTs en ont besoin)')
	gfx_dir = os.path.join(ROOT, 'gfx', s['dir'])
	by_stem = {}
	for f in os.listdir(gfx_dir):
		if f.lower().endswith('.png') and not f.lower().endswith('.q.png'):
			by_stem.setdefault(os.path.splitext(f)[0].lower(), f)
	if not by_stem:
		raise SystemExit('aucun PNG dans ' + gfx_dir + ' : mets les '
						 + s['plural'] + ' dedans')
	unknown = sorted(set(by_stem) - set(stems))
	if unknown:
		raise SystemExit('PNG sans constante dans gfx/%s : %s (ajoute la ligne '
						 '"const %s..." dans %s ou enleve le PNG)'
						 % (s['dir'], ', '.join(unknown), s['const'], s['consts']))
	missing = sorted(set(stems) - set(by_stem))
	if missing:
		raise SystemExit('%s : constante(s) sans PNG : %s (manque %s dans '
						 'gfx/%s)' % (s['consts'], ', '.join(missing),
									  '/'.join(missing), s['dir']))
	return [(stem, by_stem[stem]) for stem in stems]


def render_includes(cards, s):
	"""gfx/<set>.asm content: one ROMX section per card, in the constants
	file order (a card is ~3.3 KB, so a full collection does not fit a
	single bank: rgblink spreads the sections over the free banks), with
	the INCBIN labels + size ASSERTs."""
	lines = [
		'; %s graphics, auto-generated by generated_scripts/gen_tcg_cards.py.' % s['human'],
		'; Do not edit: the sections follow %s (the master list).' % s['consts'],
		'; One ROMX section per card: rgblink places them in the free banks',
		'; (~4 cards per bank, a card is 16*12*16 + 16*12 + 32 bytes).',
	]
	for stem, w, h, npal in cards:
		lbl = camel(stem)
		base = 'gfx/%s/' % s['dir'] + stem
		gfx = s['label'] + 'GFX'
		attr = s['label'] + 'AttrMap'
		pal = s['label'] + 'Pal'
		lines += [
			'SECTION "%s %s", ROMX' % (s['human'], lbl),
			'%s_%s:: INCBIN "%s.2bpp"' % (gfx, lbl, base),
			'%s_%s:: INCBIN "%s.attrmap"' % (attr, lbl, base),
			'%s_%s:: INCBIN "%s.gbcpal"' % (pal, lbl, base),
			'\tASSERT %s_%s - %s_%s == %d * %d * 16' % (attr, lbl, gfx, lbl, w, h),
			'\tASSERT %s_%s - %s_%s == %d * %d' % (pal, lbl, attr, lbl, w, h),
		]
	return '\r\n'.join(lines) + '\r\n'


def render_table(cards, s):
	"""data/<set>_cards.asm content: the entry table read by the viewer, in
	the constants file order."""
	lines = [
		'; %s table, auto-generated by generated_scripts/gen_tcg_cards.py.' % s['human'],
		'; Do not edit: the order and the indices come from %s:' % s['consts'],
		'; the hand-maintained master list (the const line order).',
		'; Every card is the same frozen size (16x12 tiles, see engine/tcg_viewer.asm).',
		'; Each entry index is in the first line comment.',
		'; 8-byte entries:',
		'; +0 bank, +1 gfx (2bpp), +3 attrmap, +5 gbcpal, +7 npal',
		'',
		'%s:' % s['table'],
	]
	for i, (stem, w, h, npal) in enumerate(cards):
		lbl = camel(stem)
		lines += [
			'\tdb BANK(%sGFX_%s) ; %d' % (s['label'], lbl, i),
			'\tdw %sGFX_%s' % (s['label'], lbl),
			'\tdw %sAttrMap_%s' % (s['label'], lbl),
			'\tdw %sPal_%s' % (s['label'], lbl),
			'\tdb %d ; npal' % npal,
		]
	return '\r\n'.join(lines) + '\r\n'


def card_state():
	"""Snapshot of every generation input: both sets' PNGs (name, size,
	mtime), both master lists (the constants files) and the two generator
	scripts. Stored in gfx/tcg.state by main()."""
	items = []
	for s in SETS:
		gfx_dir = os.path.join(ROOT, 'gfx', s['dir'])
		for name in sorted(f for f in os.listdir(gfx_dir)
						   if f.lower().endswith('.png') and not f.lower().endswith('.q.png')):
			st = os.stat(os.path.join(gfx_dir, name))
			items.append('%s/%s %d %d' % (s['dir'], name, st.st_size, int(st.st_mtime)))
		try:
			st = os.stat(os.path.join(ROOT, s['consts']))
			items.append('%s %d %d' % (s['consts'], st.st_size, int(st.st_mtime)))
		except OSError:
			items.append(s['consts'] + ' MANQUANT')  # forces a run: read_order will explain
	for script in ('gen_tcg_cards.py', 'extract_tcg_palette.py'):
		p = os.path.join(os.path.dirname(os.path.abspath(__file__)), script)
		st = os.stat(p)
		items.append('%s %d %d' % (script, st.st_size, int(st.st_mtime)))
	return '\n'.join(items).encode('ascii')


def main():
	state_path = os.path.join(ROOT, 'gfx', 'tcg.state')
	state = card_state()
	outputs = []
	for s in SETS:
		outputs += [os.path.join(ROOT, p) for p in (s['gfx'], s['data'])]
	if all(os.path.exists(p) for p in outputs):
		try:
			if open(state_path, 'rb').read() == state:
				return  # nothing added, removed or touched
		except OSError:
			pass  # no state file yet: generate
	for s in SETS:
		gfx_dir = os.path.join(ROOT, 'gfx', s['dir'])
		ordered = read_order(s)  # [(stem, png_name)] in the const line order
		cards = []
		for i, (stem, png_name) in enumerate(ordered):
			w, h, npal = extract.gen(os.path.join(gfx_dir, png_name))
			if w != CARD_W_TILES or h != CARD_H_TILES:
				raise SystemExit('%s.png : %dx%d tuiles, taille figée %dx%d (%dx%d px)'
								 % (stem, w, h, CARD_W_TILES, CARD_H_TILES,
									CARD_W_TILES * 8, CARD_H_TILES * 8))
			if npal > MAX_PALS:
				raise SystemExit('%s.png : %d palettes, trop (max %d)'
								 % (stem, npal, MAX_PALS))
			cards.append((stem, w, h, npal))
			print('%s: %s %d, %dx%d tuiles, %d palette(s)'
				  % (stem, s['item'], i, w, h, npal))
		extract.write_if_changed(os.path.join(ROOT, s['gfx']),
								 render_includes(cards, s).encode('ascii'))
		extract.write_if_changed(os.path.join(ROOT, s['data']),
								 render_table(cards, s).encode('ascii'))
	extract.write_if_changed(state_path, state)


if __name__ == '__main__':
	main()
