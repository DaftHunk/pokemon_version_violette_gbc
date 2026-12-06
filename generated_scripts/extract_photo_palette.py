#!/usr/bin/env python3
"""Generate GBC palette files for every PNG in the Photo gfx folder.

Usage: python generated_scripts/extract_photo_palette.py [folder]   (default: gfx/photo)

For each <name>.png this writes:
  <name>.hex	palettes of 4 colors (one group of 4 lines per palette)
  <name>.q.png  the image quantized to exactly those colors (rgbgfx requires
				PNG pixels to match the hex colors, like poketcg2's cards)

Palette planning: every 8x8 tile must fit inside ONE 4-color palette (a GBC
tile cannot mix palettes), so tiles with the most colors are placed first and
each new tile either reuses an existing palette or creates a new one (max 4:
the viewer maps card palettes to BG palettes 4-7 only).
When that exact split is possible no pixel is recolored; otherwise the script
falls back to k-means quantization (fewer colors, some loss).

The original PNGs are never modified. rgbgfx itself converts <name>.q.png to
.2bpp / .gbcpal / .attrmap at build time (see the gfx/photo/%.2bpp Makefile rule).
Idempotent: re-running only refreshes the .hex / .q.png files.
"""
import os
import struct
import sys
import zlib

try:
	import bgb_lut  # BGB LCD calibration table (generated)
except ImportError:
	bgb_lut = None

MAX_PALS = 4		  # GBC BG has 8 palettes; the viewer maps card palettes to BG 4-7 only


def read_png(path):
	"""Minimal PNG reader -> (w, h, [(r,g,b), ...]) row-major, truecolor/RGBA/palette."""
	data = open(path, 'rb').read()
	assert data[:8] == b'\x89PNG\r\n\x1a\n', 'not a png: ' + path
	pos, idat, plte = 8, b'', b''
	while pos < len(data):
		ln, = struct.unpack('>I', data[pos:pos+4])
		typ = data[pos+4:pos+8]
		chunk = data[pos+8:pos+8+ln]
		if typ == b'IHDR':
			w, h, depth, ctype = struct.unpack('>IIBB', chunk[:10])
			assert depth == 8, '8-bit only'
		elif typ == b'PLTE':
			plte = chunk
		elif typ == b'IDAT':
			idat += chunk
		pos += 12 + ln
	n = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]
	raw = zlib.decompress(idat)
	px, p, prev = [], 0, bytearray(w * n)
	for y in range(h):
		f = raw[p]; p += 1
		line = bytearray(raw[p:p + w * n]); p += w * n
		if f == 1:
			for i in range(n, w * n):
				line[i] = (line[i] + line[i - n]) & 255
		elif f == 2:
			for i in range(w * n):
				line[i] = (line[i] + prev[i]) & 255
		elif f == 3:
			for i in range(w * n):
				a = line[i - n] if i >= n else 0
				line[i] = (line[i] + ((a + prev[i]) >> 1)) & 255
		elif f == 4:
			for i in range(w * n):
				a = line[i - n] if i >= n else 0
				b = prev[i]
				c = prev[i - n] if i >= n else 0
				pp = a + b - c
				pa, pb, pc = abs(pp - a), abs(pp - b), abs(pp - c)
				pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
				line[i] = (line[i] + pr) & 255
		prev = line
		for x in range(w):
			o = x * n
			if ctype == 3:
				o = line[o] * 3
				px.append((plte[o], plte[o + 1], plte[o + 2]))
			else:
				px.append((line[o], line[o + 1], line[o + 2]))
	return w, h, px


def write_if_changed(path, data):
	"""Write bytes only when they differ, so unchanged files keep a stable
	mtime and make has nothing to rebuild when nothing changed."""
	try:
		if open(path, 'rb').read() == data:
			return
	except OSError:
		pass
	open(path, 'wb').write(data)


def lum(c):
	return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def kmeans(px, k, iters=60):
	"""Deterministic k-means; returns list of k distinct centroid colors."""
	uniq = sorted(set(px))
	if len(uniq) <= k:
		cents = list(uniq)
	else:
		uniq.sort(key=lum)
		cents = [uniq[0], uniq[-1]]
		step = max(1, len(uniq) // (k * 2))
		for c in uniq[::step]:
			if len(cents) >= k:
				break
			if all(sum((c[i] - m[i]) ** 2 for i in range(3)) > 900 for m in cents):
				cents.append(c)
		while len(cents) < k:
			best, bd = None, -1
			for c in uniq:
				d = min(sum((c[i] - m[i]) ** 2 for i in range(3)) for m in cents)
				if d > bd:
					bd, best = d, c
				cents.append(best)
	for _ in range(iters):
		sums = [[0, 0, 0, 0] for _ in cents]
		for c in px:
			d = [sum((c[i] - m[i]) ** 2 for i in range(3)) for m in cents]
			s = sums[d.index(min(d))]
			s[0] += c[0]; s[1] += c[1]; s[2] += c[2]; s[3] += 1
		new = [(s[0] // s[3], s[1] // s[3], s[2] // s[3]) if s[3] else cents[i]
			   for i, s in enumerate(sums)]
		if new == cents:
			break
		cents = new
	out = []
	for c in cents:
		if all(sum((c[i] - o[i]) ** 2 for i in range(3)) > 64 for o in out):
			out.append(c)
	return out


def tile_color_sets(w, h, px):
	"""For each 8x8 tile, the set of its distinct colors."""
	sets = []
	for ty in range(h // 8):
		for tx in range(w // 8):
			s = set()
			for y in range(ty * 8, ty * 8 + 8):
				for x in range(tx * 8, tx * 8 + 8):
					s.add(px[y * w + x])
			sets.append(s)
	return sets


def plan_palettes(tilesets, max_pals=MAX_PALS):
	"""Greedy planner: every tile's colors must fit inside one 4-color palette
	(a GBC tile cannot mix palettes). Tiles with the most colors go first so
	small tiles reuse existing palettes. Returns a list of palettes (sets of
	<= 4 colors), or None if a tile has > 4 colors or palettes run out."""
	pals = []
	for s in sorted(tilesets, key=len, reverse=True):
		if any(s <= p for p in pals):
			continue
		if len(s) > 4 or len(pals) >= max_pals:
			return None
		pals.append(set(s))
	return pals


def pad_color(p):
	"""A color not in p, to pad a palette to 4 distinct colors for rgbgfx."""
	for c in [(0, 0, 0), (255, 255, 255), (128, 128, 128), (1, 2, 3)]:
		if c not in p:
			return c
	return (1, 2, 3)


def write_png(path, w, h, px):
	"""Minimal truecolor PNG writer."""
	def chunk(t, d):
		return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
	raw = bytearray()
	for y in range(h):
		raw.append(0)
		for x in range(w):
			raw += bytes(px[y * w + x])
	png = (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
		   + chunk(b'IDAT', zlib.compress(bytes(raw), 9)) + chunk(b'IEND', b''))
	write_if_changed(path, png)


def nearest(c, colors):
	d = [sum((c[i] - m[i]) ** 2 for i in range(3)) for m in colors]
	return colors[d.index(min(d))]


def gen(path):
	w, h, px = read_png(path)
	assert w % 8 == 0 and h % 8 == 0, 'size must be a multiple of 8: ' + path
	tilesets = tile_color_sets(w, h, px)
	pals = plan_palettes(tilesets)
	if pals is not None:
		# exact split: every pixel already belongs to its tile's palette
		qpx = list(px)
		pal_colors = []
		for p in pals:
			pc = sorted(p, key=lum, reverse=True)
			while len(pc) < 4:
				pc.append(pad_color(p))
			pal_colors.append(pc)
	else:
		# fallback: k-means quantization for images with > 4 colors in one tile
		uniq = sorted(set(px), key=lum, reverse=True)
		cents = kmeans(px, min(8, max(4, len(uniq))))
		pals = [set(cents)]
		pal_colors = [sorted(set(cents), key=lum, reverse=True)]
		while len(pal_colors[0]) < 4:
			pal_colors[0].append(pad_color(set(pal_colors[0])))
		qpx = [nearest(c, pal_colors[0]) for c in px]
	if bgb_lut is not None:
		# BGB LCD calibration: feed BGB the palette entries its GBC LCD
		# curve renders as the intended colors (see bgb_lut.py)
		recolor = {}
		for pc in pal_colors:
			for c in pc:
				if c not in recolor:
					recolor[c] = bgb_lut.recolor(c)
		for i, pc in enumerate(pal_colors):
			fixed = []
			for c in pc:
				n = recolor[c]
				if n in fixed:  # two entries converged: pad a fresh slot
					n = pad_color(set(fixed))
				fixed.append(n)
			pal_colors[i] = sorted(fixed, key=lum, reverse=True)
		qpx = [recolor[c] for c in qpx]
	base = os.path.splitext(path)[0]
	hex_data = ''.join('%02x%02x%02x\n' % c
					  for pc in pal_colors for c in pc).encode('ascii')
	write_if_changed(base + '.hex', hex_data)
	write_png(base + '.q.png', w, h, qpx)
	print('%s: %dx%d px = %dx%d tiles, %d palette(s)' %
		  (os.path.basename(path), w, h, w // 8, h // 8, len(pal_colors)))
	for i, pc in enumerate(pal_colors):
		print('  pal%d: %s' % (i, ' '.join('%02x%02x%02x' % c for c in pc)))
	return w // 8, h // 8, len(pal_colors)


def main():
	root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # repo root
	folder = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, 'gfx', 'photo')
	if not os.path.isdir(folder):
		raise SystemExit('dossier introuvable: ' + folder + ' -> crée gfx/photo et mets les PNG dedans')
	pngs = sorted(f for f in os.listdir(folder)
				  if f.lower().endswith('.png') and not f.lower().endswith('.q.png'))
	if not pngs:
		raise SystemExit('no png in ' + folder)
	for name in pngs:
		gen(os.path.join(folder, name))


if __name__ == '__main__':
	main()
