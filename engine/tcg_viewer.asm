; TCG card viewer, Pokemon TCG 2 style: the card is drawn at native size in
; vChars2 on the window map (vBGMap1, $9C00) while the window covers the whole
; screen (hWY = 0). GBC: the card palettes go to BG palettes 4..npal+3 and the
; card's attr map selects them per tile (attr = attrmap + 4). Every other
; window tile (the fond rows 0-11 and the name dialog rows 12-17) is pinned to
; BG pal 0, the UI palette: the window attr map is otherwise stale (the last
; OpenText transfer wrote per-position palettes derived from the map view,
; values that can include the card pals 4 and 5, which checkerboarded the name
; dialog with fossil's near-black color 0). On DMG a single packed
; palette is derived from the card's first palette.
; While the LCD is off, the tile map is written straight to $9C00 (20 bytes
; per 32-byte row) and the attributes straight to VRAM bank 1, so the first
; frame after EnableLCD is complete and does not depend on the VBlank
; auto-transfer. The BG map at $9800 is never touched: the window covers
; the whole screen, and the overworld view there (a wrapped 32-row window
; at wMapViewVRAMPointer, not screen-aligned rows) stays pristine for the
; exit reveal.
; DisplayTCGCard and DisplayPinballPlace take the image index in d, saved to
; wTileMapBackup2+337 by each entry BEFORE its ld de (the table load would
; clobber d; d, not a: the callba far-call stub loads the bank into a), and saves hTilesetType in
; wTileMapBackup2+336; RestoreAfterTCGCard restores it and redraws the map.
; Every card is the same frozen size, the full overlay above the text box:
; gen_tcg_cards.py rejects PNGs of any other size.
; The same viewer shows the Pinball places (gfx/pinball, PinballPlaceTable):
; DisplayPinballPlace takes the place index in d; no photo album, no unlock
; event, the place is always shown straight from the map scripts.
TCG_CARD_WIDTH  EQU 16 ; tiles
TCG_CARD_HEIGHT EQU 12 ; tiles (BG rows 0-11)

DisplayTCGCard::
	ld a, d ; save the card index BEFORE ld de: it would clobber d
	ld [wTileMapBackup2+337], a
	ld de, TCGCardTable
	jr TCGViewShared
; Pinball places (gfx/pinball) go through the same viewer, only the table
; differs: shown straight from the map scripts, no photo album, no unlock
; event. The pinball table lives in this same bank (SECTION "TCG Viewer").
DisplayPinballPlace::
	ld a, d
	ld [wTileMapBackup2+337], a
	ld de, PinballPlaceTable
TCGViewShared:
	ldh a, [hTilesetType]
	ld [wTileMapBackup2+336], a ; in WRAM, never on the stack: our ret would pop it
	xor a
	ldh [hTilesetType], a ; freeze animated tiles (they read vChars2)
	; stop every per-VBlank writer that could fight our VRAM writes, but leave
	; hFlagsFFFA alone: the attribute transfers (OpenText/CloseText) need bit 4
	xor a
	ldh [hRedrawRowOrColumnMode], a
	ldh [H_VBCOPYBGSRC], a ; disable VBlankCopyBgMap (low byte is the enable flag)
	ldh [H_VBCOPYSIZE], a ; disable VBlankCopy
	ldh [H_VBCOPYDOUBLESIZE], a ; disable VBlankCopyDouble
	ld [wDisableVBlankWYUpdate], a ; VBlank always applies hWY to rWY
	ldh [hWY], a
	ldh [rWY], a ; window covers the whole screen, not just the text box rows
	ldh a, [hVblankBackup]
	and %11111100
	ldh [hVblankBackup], a
	ld a, vBGMap1 / $100
	ld [H_AUTOBGTRANSFERDEST + 1], a
	xor a
	ld [H_AUTOBGTRANSFERDEST], a ; AutoBgMapTransfer refreshes $9C00 from wTileMap
	ldh [H_AUTOBGTRANSFERENABLED], a ; re-enabled once the screen is ready
	ld a, [wTileMapBackup2+337] ; the card index saved at the top
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl ; hl = a * 8
	add hl, de ; de = the entry point's table
	; copy the 8-byte entry to wTileMapBackup2
	ld de, wTileMapBackup2
	ld bc, 8
.entryCopy
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .entryCopy
	call TCGFadeAllToBlack ; smooth fade to black, no whiteout flash
	xor a
	ld [wUpdateSpritesEnabled], a
	call ClearSprites
	; copy gbcpal (npal * 8 bytes) to wTileMapBackup2+64
	; FarCopyData switches the ROM bank from ROM0 (safe): a banked routine
	; must never write MBC1RomBank itself or the $4000-$7FFF window remaps
	; under the CPU
	ld a, [wTileMapBackup2+7] ; npal
	add a
	add a
	add a
	ld c, a
	ld b, 0 ; bc = npal * 8
	ld hl, wTileMapBackup2+5
	ld a, [hli]
	ld h, [hl]
	ld l, a ; hl = gbcpal
	push hl
	ld de, wTileMapBackup2+64
	ld a, [wTileMapBackup2] ; bank
	pop hl
	call FarCopyData
	; copy the attrmap (w * h bytes) to wTileMapBackup2+128
	ld e, TCG_CARD_WIDTH
	ld d, TCG_CARD_HEIGHT
	xor a
	ld c, a
.attrSize
	ld a, d
	or a
	jr z, .attrSizeDone
	ld a, c
	add e
	ld c, a
	dec d
	jr .attrSize
.attrSizeDone ; c = w * h
	ld b, 0 ; bc = w * h (attrmap buffer is +128..+319: at most 16 * 12 = 192 tiles)
	ld hl, wTileMapBackup2+3
	ld a, [hli]
	ld h, [hl]
	ld l, a ; hl = attrmap
	push hl
	ld de, wTileMapBackup2+128
	ld a, [wTileMapBackup2] ; bank
	pop hl
	call FarCopyData
	; find the white index in palette 0 (first 8 bytes of the gbcpal copy)
	ld hl, wTileMapBackup2+64
	ld b, 0
	ld c, 4
.whiteScan
	ld a, [hli]
	ld e, a
	ld a, [hli]
	cp $7f
	jr nz, .whiteNext
	ld a, e
	cp $ff
	jr z, .whiteFound
.whiteNext
	inc b
	dec c
	jr nz, .whiteScan
	ld b, 1 ; fallback
.whiteFound
	; build the solid fond tile at wTileMapBackup2+320 (2bpp rows of lo/hi)
	ld a, b
	and 1
	jr z, .loZero
	ld a, $ff
	jr .loDone
.loZero
	xor a
.loDone
	ld c, a ; lo byte
	ld a, b
	srl a
	and 1
	jr z, .hiZero
	ld a, $ff
	jr .hiDone
.hiZero
	xor a
.hiDone
	ld d, a ; hi byte
	ld hl, wTileMapBackup2+320
	ld e, 8
.fondTile
	ld [hl], c
	inc hl
	ld [hl], d
	inc hl
	dec e
	jr nz, .fondTile
	; build wTileMap: fond tiles on rows 0-11 ($7F blank on the UI palette on
	; GBC, the solid white-index tile $00 on DMG), card tiles $01.. centered
	; LCDC bit4=0 (signed addressing, base $9000): ids $00-$7f -> vChars2 ($9000), ids $80-$ff
	ld a, SCREEN_WIDTH - TCG_CARD_WIDTH
	srl a
	ld [wTileMapBackup2+10], a ; x0 = (20 - 16) / 2
	ld a, SCREEN_HEIGHT - 6 - TCG_CARD_HEIGHT
	ld [wTileMapBackup2+11], a ; y0 = 12 - 12 = 0: bottom-aligned above the text box
	ld hl, wTileMap
	ld bc, 12 * SCREEN_WIDTH ; rows 0-11 only: rows 12-17 keep the text box
	ld e, $7F ; GBC fond: the blank tile renders the UI palette's white
	ldh a, [hGBC]
	and a
	jr nz, .fillValueReady
	ld e, $00 ; DMG fond: the solid tile built from pal 0's white index
	; (color 0 can be the card's darkest shade on DMG, a blank tile would
	; be black: the solid white-index tile keeps the light fond)
.fillValueReady ; fill value kept in e: a is clobbered by the bc == 0 test below
.tileFill
	ld a, e
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .tileFill
	; hl = wTileMap + y0 * 20 + x0
	ld a, [wTileMapBackup2+11]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl ; *4
	push hl
	add hl, hl
	add hl, hl ; *16
	pop de
	add hl, de ; *20
	ld a, [wTileMapBackup2+10]
	ld e, a
	ld d, 0
	add hl, de ; hl = y0 * 20 + x0
	ld de, wTileMap
	add hl, de ; hl = wTileMap + y0 * 20 + x0
	ld d, TCG_CARD_HEIGHT ; rows left
	ld a, $00 ; card tile ids start at $01 (inc c below); card gfx is at vChars2+16
	ld c, a ; tile counter
.cardRow
	push hl
	ld e, TCG_CARD_WIDTH ; cols left
.cardCol
	inc c
	ld a, c
	cp 96 ; tiles 96+ wrap to ids 1.. in VRAM bank 1 (bank 0 tiles 96..127 are the textbox frame)
	jr c, .cardIdOk
	sub a, 95
.cardIdOk
	ld [hl], a
	inc hl
	dec e
	jr nz, .cardCol
	pop hl
	push bc
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec d
	jr nz, .cardRow
	; LCD off: load gfx, attributes and the tile map straight to VRAM (same
	; pattern as PrepareDiplomaScreen). The LCD is off, so VRAM writes cannot
	; race the display and the first frame after EnableLCD is complete
	call DisableLCD
	call DelayFrame
	ldh a, [hGBC]
	and a
	jp z, .dmg
	; the fade left the GBC palette buffer black: refill it from the
	; masters with the screen off. This bypasses the rBGP-change check in
	; UpdateGBCPal_BGP (rBGP did not change, so it would skip the rebuild
	; and leave the caption in the dark), and the transfer skips its LY
	; wait while the LCD is off
	callba UpdateEnhancedGBCPal_BGP
	; GBC: card palettes go to BG pals 4..npal+3 (BG pals 0-3 are the game's
	; active palettes, refilled by _UpdateGBCPal_BGP; pals 4-7 are free)
	ld a, $80 | 32 ; rBGPI = auto-increment, index 32 = pal 4 color 0
	ldh [rBGPI], a
	ld hl, wTileMapBackup2+64
	ld a, [wTileMapBackup2+7] ; npal
	add a
	add a
	add a ; a = npal * 8
	ld c, a
	ld b, 0 ; bc = npal * 8, single counter (c is NOT reloaded per palette)
.gbcPal
	ld a, [hli]
	ldh [rBGPD], a
	dec bc
	ld a, b
	or c
	jr nz, .gbcPal
	; window attr rows 0-11: the fond, pinned to palette 0 (the UI white: a
	; card can lack a pure white, and its brightest shade is still a card
	; color, here orange). Rows 12-17: the name dialog, pinned to pal 0 too.
	; The window attr map is otherwise stale: the last OpenText transfer
	; wrote per-position palettes derived from the map view tiles behind
	; that dialog, including values 4 and 5 (the card pals), which made the
	; dialog checkerboard between fossil's near-black color 0 and the
	; game's light colors. The BG attr map at $9800 is never touched: the
	; window covers the whole screen, and the overworld attribute view
	; there must stay pristine
	ld a, 1
	ldh [rVBK], a ; attr maps live in VRAM bank 1 (only bit 0 of rVBK matters)
	ld hl, vBGMap1
	ld bc, 12 * 32
.attrFill1
	xor a ; attr 0 = BG pal 0 (a is re-set every iteration)
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .attrFill1
	ld hl, vBGMap1 + 12 * 32
	ld bc, 6 * 32
.attrFill2
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .attrFill2
	; per-tile palette attributes for the card: attr = attrmap + 4
	; (the card uses BG pals 4..npal+3, the game keeps BG pals 0-3)
	ld a, [wTileMapBackup2+11] ; y0
	ld l, a
	ld h, 0
	rept 5
	add hl, hl ; *32
	endr
	ld a, [wTileMapBackup2+10] ; x0
	ld e, a
	ld d, 0
	add hl, de ; hl = y0 * 32 + x0
	ld de, vBGMap1
	add hl, de ; hl = vBGMap1 + y0 * 32 + x0
	push hl
	ld hl, wTileMapBackup2+128
	pop de ; de = vBGMap1 + y0 * 32 + x0, hl = the attrmap copy
	call .attrCard
	xor a
	ldh [rVBK], a
	jr .gfx
.dmg
	; packed rBGP derived from palette 0 luminances (rgbgfx's index order)
	ld hl, wTileMapBackup2+64
	ld de, wTileMapBackup2+344
	ld b, 4
.lum
	ld a, [hli]
	ld c, a ; lo
	ld a, [hli]
	ld [wTileMapBackup2+348], a ; hi
	ld a, c
	and $1f
	ld [wTileMapBackup2+349], a ; r
	ld a, c
	srl a
	srl a
	srl a
	srl a
	srl a
	ld c, a ; lo >> 5
	ld a, [wTileMapBackup2+348]
	add a
	add a
	add a ; hi << 3
	and $1f
	or c
	and $1f
	ld c, a ; g
	ld a, [wTileMapBackup2+349]
	add c
	ld c, a ; r + g
	ld a, [wTileMapBackup2+348]
	srl a
	srl a
	add c ; + b
	ld [de], a
	inc de
	dec b
	jr nz, .lum
	xor a
	ld [wTileMapBackup2+351], a
	ld c, 0 ; i
.rank
	ld a, c
	ld hl, wTileMapBackup2+344
	add l
	ld l, a
	ld a, [hl]
	ld b, a ; lum_i
	ld hl, wTileMapBackup2+344
	ld d, 4
	xor a
	ld e, a ; rank
.rankJ
	ld a, [hli]
	cp b
	jr c, .rankNext
	jr z, .rankNext
	inc e
.rankNext
	dec d
	jr nz, .rankJ
	ld a, e
	ld b, c
	inc b
.rankShift
	dec b
	jr z, .rankShifted
	add a
	add a
	jr .rankShift
.rankShifted
	ld hl, wTileMapBackup2+351
	or [hl]
	ld [hl], a
	inc c
	ld a, c
	cp 4
	jr nz, .rank
	ld a, [wTileMapBackup2+351]
	ldh [rBGP], a
.gfx
	; fond tile : vChars2 tile 0 (WRAM source: the bank is ignored)
	ld a, [wTileMapBackup2]
	ld hl, wTileMapBackup2+320
	ld de, vChars2
	ld bc, 16
	call FarCopyData2
	; card gfx : vChars2 tile 1
	ld e, TCG_CARD_WIDTH
	ld d, TCG_CARD_HEIGHT
	xor a
	ld c, a
.gfxBytes
	ld a, d
	or a
	jr z, .gfxBytesDone
	ld a, c
	add e
	ld c, a
	dec d
	jr .gfxBytes
.gfxBytesDone ; c = w * h tiles
	ld a, c
	ld [wTileMapBackup2+15], a ; total tile count
	cp 96
	jr c, .gfxOneBank
	ld c, 95 ; bank 0 $9000 holds tiles 1..95 only ($9010-$95ff, $9600-$97ff is the textbox frame)
.gfxOneBank
	ld a, [wTileMapBackup2+1]
	ld [wTileMapBackup2+12], a
	ld a, [wTileMapBackup2+2]
	ld [wTileMapBackup2+13], a ; save gfx ptr at +12
	ld l, c
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl ; hl = chunk tiles * 16 bytes
	ld b, h
	ld c, l
	ld hl, wTileMapBackup2+12
	ld a, [hli]
	ld h, [hl]
	ld l, a ; hl = gfx
	ld de, vChars2+16
	ld a, [wTileMapBackup2] ; bank
	call FarCopyData2
	ld a, [wTileMapBackup2+15]
	cp 96
	jr c, .gfxBankDone
	; tiles 96+ : same $9000 area in VRAM bank 1 (attr bit 3 selects it)
	ld a, 1
	ldh [rVBK], a
	ld a, [wTileMapBackup2+15]
	sub a, 95
	ld c, a
	ld b, 0
	rept 4
	sla c
	rl b
	endr ; bc = chunk2 * 16 bytes
	ld hl, wTileMapBackup2+12
	ld a, [hli]
	ld h, [hl]
	ld l, a ; hl = gfx
	ld de, 95 * 16
	add hl, de ; hl = gfx + chunk1
	ld de, vChars2+16
	ld a, [wTileMapBackup2] ; bank
	call FarCopyData2
	xor a
	ldh [rVBK], a
.gfxBankDone
	; copy wTileMap to the window VRAM map ourselves (the LCD is off): 18
	; rows of 20 bytes into 32-byte VRAM rows. The BG map at $9800 is never
	; touched: the window covers the whole screen, and the overworld view
	; there (a wrapped 32-row window at wMapViewVRAMPointer, not
	; screen-aligned rows) must stay pristine for the exit reveal
	ld hl, wTileMap
	ld de, vBGMap1
	call .copyMap
	; keep the stock auto-transfer enabled from here so the caption printed
	; by PrintText into wTileMap rows 12-17 shows up normally
	ld a, 1
	ldh [H_AUTOBGTRANSFERENABLED], a
	call EnableLCD
	xor a
	ldh [hWY], a
	ldh [rWY], a ; keep the window on the whole screen
	ret

.copyMap ; hl = source (wTileMap), de = VRAM map dest; 18 rows of 20 bytes
	ld b, SCREEN_HEIGHT
.copyRow
	push bc
	ld bc, SCREEN_WIDTH
.copyCol
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .copyCol
	pop bc
	ld a, e
	add 32 - SCREEN_WIDTH ; skip the 12 off-screen columns
	ld e, a
	jr nc, .copyRowNext
	inc d
.copyRowNext
	dec b
	jr nz, .copyRow
	ret

.attrCard ; hl = src attrmap (WRAM), de = VRAM attr dest at (x0,y0); fixed card size
	xor a
	ld [wTileMapBackup2+14], a ; tile counter, 1-based like .cardCol
	ld b, TCG_CARD_HEIGHT ; rows
.attrRowC
	push bc
	ld c, TCG_CARD_WIDTH ; cols
.attrColC
	ld a, [hli]
	add a, 4 ; attr = palette index + 4 (card pals live in BG pals 4..7)
	ld b, a
	ld a, [wTileMapBackup2+14]
	inc a
	ld [wTileMapBackup2+14], a
	cp 96
	jr c, .attrNoBank
	set 3, b ; tiles 96+ live in VRAM bank 1
.attrNoBank
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .attrColC
	pop bc
	ld a, e
	add 32
	ld e, a
	jr nc, .attrNC
	inc d
.attrNC
	ld a, e
	sub TCG_CARD_WIDTH
	ld e, a
	jr nc, .attrRowNext
	inc d
.attrRowNext
	dec b
	jr nz, .attrRowC
	ret

TCGFadeAllToBlack:
; fade all 8 BG palettes to near-black, one vblank per step, the same
; cumulative steps as the stock smooth GBC fade (c = 2, 4, ..., 30).
; DecrementAllColorsGBC_improved works on w2GBCFullPalBuffer destructively
; and pumps it to the hardware, so the buffer ends up black: the caller
; must refill it from the masters before anything needs real colors.
; No-op on DMG.
	ldh a, [hGBC]
	and a
	ret z
	ld c, 2
	ld b, 2
.loop
	push bc
	ld d, c
	callba DecrementAllColorsGBC_improved
	pop bc
	ld a, c
	add b
	ld c, a
	cp 32
	jr c, .loop
	ret

TCGSyncCardPalsAndFadeAllToBlack::
; The hide-the-card half of RestoreAfterTCGCard, shared with the photo
; album's return path (.photoShown): on GBC, sync ALL 8 BG pals from the
; hardware into w2GBCFullPalBuffer, then fade them to near-black, one
; vblank per step, the same cumulative steps as the stock smooth GBC fade.
; The fade (DecrementAllColorsGBC_improved) works on the whole buffer and
; pumps all of it back, so the buffer must match the screen exactly: the
; card area uses BG pals 4..npal+3 (written straight to the hardware), but
; pals 0-3 on screen belong to the game (the name dialog and the screen
; around the card), while the buffer's copy of them is stale-black from
; the ENTRY fade (the decrement is destructive and the card never refills
; pals 0-3). Syncing only the card pals would slam the dialog area to
; black on the fade's first pump: the visible tile color change.
; No-op on DMG (the callers white out there instead).
	ldh a, [hGBC]
	and a
	ret z
	; rSVBK uses the stock set/res bit idiom: the stack lives in the
	; bankable WRAM window, so no push/pop may cross the bank switch
	ld a, [rIE]
	push af
	xor a
	ld [rIE], a
	ld a, [rSVBK]
	set 1, a
	ld [rSVBK], a
	ld a, $80 ; rBGPI: auto-increment, start at BG pal 0
	ldh [rBGPI], a
	ld hl, w2GBCFullPalBuffer
	ld c, 64 ; all 8 BG pals, buffer bytes 0-63
.syncPalBuffer
	ldh a, [rBGPD]
	ld [hli], a
	dec c
	jr nz, .syncPalBuffer
	ld a, [rSVBK]
	res 1, a
	ld [rSVBK], a
	pop af
	ld [rIE], a
	call TCGFadeAllToBlack ; the whole screen fades from its real colors
	ret

RestoreAfterTCGCard::
; fade the whole screen to black to hide the exit (TCGSyncCardPalsAndFadeAllToBlack,
; shared with the photo album return), then put the map back.
; The stock fade helpers either flash the DMG palettes (GBFadeDecCommon ramps
; BGP brighter toward $ff, the classic warp flashes) or run the smooth GBC
; path gated on the 60fps option with a double speed switch, so neither is
; usable here. Instead this calls the stock per-color decrement routine
; directly (one vblank per step, all 8 BG pals), like the smooth fade does.
; The card wrote its palettes straight to the hardware: sync ALL 8 BG pals
; from the hardware into w2GBCFullPalBuffer first (see
; TCGSyncCardPalsAndFadeAllToBlack; the fade pumps the whole buffer, so any
; pal left stale there would repaint its tiles mid-fade).
; After the fade everything is rebuilt like the printer's exit and
; CloseTextDisplay do it: map view, attributes and tileset tiles. The BG
; map at $9800 is never rewritten: the card only drew on the window map, so
; the overworld view there is still pristine and slides back in like after
; any dialogue. The overworld palettes are reinstalled
; last, which pops the restored map back on screen; the text engine's own
; CloseTextDisplay after TextScriptEnd then finishes the job idempotently.
	call TCGSyncCardPalsAndFadeAllToBlack
	ld a, 1
	ld [wUpdateSpritesEnabled], a ; the display froze sprite updates
	call LoadCurrentMapView ; wTileMap = full map view again (rows 0-11 were card)
	callba MakeAndTransferOverworldBGMapAttributes_CloseText ; $9800 attrs = overworld again
	call ReloadTilesetTilePatterns ; tileset tiles back in vChars2 (screen is black)
	; the BG map at $9800 still holds the pristine overworld view (the card
	; only drew on the window map): nothing to rewrite, it slides back in
	; like after any dialogue
	ld a, SCREEN_HEIGHT_PIXELS
	ldh [hWY], a
	ldh [rWY], a ; window off, like CloseTextDisplay does
	call RunDefaultPaletteCommand ; GBC: reinstall the 8 overworld palettes
	ld a, [wTileMapBackup2+336]
	ldh [hTilesetType], a ; animated tiles again
	call DisableWaitingAfterTextDisplay ; close without the trailing A/B wait
	ret
