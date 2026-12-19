; Picross minigame, ported from the Spaceworld 1997 demo (pokegold-spaceworld).
; 16x16 nonogram. A colors the cell under the cursor, B marks it with an X,
; pressing the same button again clears it; holding A or B while moving
; sweeps the last set cell type over the entered cells. SELECT or START
; quits at any time. Once the puzzle matches the solution, any button exits.

; screen placement (tiles, 20x18 map)
PICROSS_TABLE_X EQU 7   ; top-left tile of the table
PICROSS_TABLE_Y EQU 6

; VRAM layout, BG tiles at $8000 with unsigned tile ids (LCDC bit 4 = 1)
PICROSS_BG_TILES EQU $8000   ; ids $00-$03: background, bush, ground
PICROSS_COL_DIGITS EQU $8040 ; ids $04-$33: 4 column hint strips, 12 tiles each
PICROSS_ROW_DIGITS EQU $8340 ; ids $34-$6d: 4 row hint strips, 15 tiles each
PICROSS_TABLE EQU $8700	     ; ids $70+9*grid: 16 grids of 9 tiles, ends at $9000

PicrossMinigame::
	; smooth fade to black like the photo viewer's entry, so the screen
	; surgery below (blank palettes, LCD off, VRAM rewrite) happens
	; behind a blackout instead of cutting abruptly; no-op on DMG, where
	; BlankPals cuts straight to black. The sync variant reads the live
	; hardware palettes, which are the truth on screen here.
	callba PhotoSyncCardPalsAndFadeAllToBlack
	call Picross_BlankPals
	call Delay3
	ldh a, [hTilesetType]
	push af
	xor a
	ldh [hTilesetType], a
	ld a, [wUpdateSpritesEnabled]
	push af
	ld a, $ff
	ld [wUpdateSpritesEnabled], a
	ldh a, [rIE]
	push af
	xor a
	ldh [rIF], a
	ld a, IE_VBLANK | IE_STAT | IE_TIMER | IE_SERIAL
	ldh [rIE], a
	ld a, STAT_MODE_0 ; request an interrupt at the start of each HBlank
	ldh [rSTAT], a
	ldh a, [H_AUTOBGTRANSFERDEST + 1]
	push af
	ld a, HIGH(vBGMap0)
	ldh [H_AUTOBGTRANSFERDEST + 1], a
	xor a
	ldh [hLCDCPointer], a
	call Picross_Init
	call Picross_Run
	call Picross_ClearBorder
	; Picross_Init cleared hFlagsFFFA bit 4 to stop the enhanced-GBC
	; attribute and palette machinery while the minigame owns the screen.
	; Restore it before the exit path: RunDefaultPaletteCommand, GBPalNormal
	; and the OpenText/CloseText attribute transfers all early out while
	; the bit is clear (see DisplayPhoto, which leaves hFlagsFFFA alone)
	ld hl, hFlagsFFFA
	set 4, [hl]
	; smooth fade to black like the photo viewer's exit: the picross
	; wrote its palettes straight to the color RAM, so sync them into
	; the palette buffer first (the sync variant), then hide the map
	; reload behind a blackout; no-op on DMG, where the palette zeroing
	; below cuts straight to black
	callba PhotoSyncCardPalsAndFadeAllToBlack
	; epilogue, same as Pikachu's Beach
	xor a
	ldh [rBGP], a
	call UpdateGBCPal_BGP
	ldh [rOBP0], a
	call UpdateGBCPal_OBP0
	ldh [rOBP1], a
	call UpdateGBCPal_OBP1
	; ClearObjectAnimationBuffers lives in bank $13, not home: a plain
	; call would land on $4000 of whatever bank is mapped, which here is
	; this minigame itself ($3f:4000), re-entering PicrossMinigame from its
	; own epilogue and restarting the picross on every exit instead of
	; returning to the caller script. Use a far call like the beach does
	; implicitly by living in the same bank as its callee.
	callba ClearObjectAnimationBuffers
	call ClearSprites
	xor a
	ldh [hLCDCPointer], a
	ldh [hSCX], a
	ldh [hSCY], a
	ld a, SCREEN_HEIGHT_PX ; keep the window below the visible screen
	ldh [hWY], a
	ld a, LCDC_ON | LCDC_WIN9C00 | LCDC_WIN_ON | LCDC_OBJ_ON | LCDC_BG_ON
	ldh [rLCDC], a
	call DelayFrame
	pop af
	ldh [H_AUTOBGTRANSFERDEST + 1], a
	xor a
	ldh [rIF], a
	pop af
	ldh [rIE], a
	xor a
	ldh [rSTAT], a
	call ReloadMapAfterSurfingMinigame
	; repair the BG map attributes while the screen is still black:
	; Picross_LoadTilemap zeroed them for its own tiles, and the
	; reloaded map would otherwise render in wrong colors until the
	; next attribute transfer catches up (the buggy-tiles flash)
	callba MakeAndTransferOverworldBGMapAttributes_CloseText
	; reinstall the overworld palettes last, like RestoreAfterPhoto:
	; the map pops back in full color with its attributes repaired,
	; instead of painting the reload with the picross's stale ones
	call RunDefaultPaletteCommand
	call PlayDefaultMusic
	call GBPalNormal
	pop af
	ld [wUpdateSpritesEnabled], a
	pop af
	ldh [hTilesetType], a
	ret

Picross_BlankPals:
	xor a
	ldh [rBGP], a
	call UpdateGBCPal_BGP
	ldh [rOBP0], a
	call UpdateGBCPal_OBP0
	ldh [rOBP1], a
	call UpdateGBCPal_OBP1
	ret

Picross_Init:
	di
	call ClearSprites
	call DisableLCD
	; clear the minigame state
	ld hl, wPicrossCursorCellX
	ld bc, wPicrossDataEnd - wPicrossCursorCellX
	xor a
	call FillMemory
	; no background auto-transfer while the minigame owns the screen
	xor a
	ldh [H_AUTOBGTRANSFERENABLED], a
	; pick one of the table's puzzles and stage its party icon in WRAM
	; (all pool icons fit the hint slots: max 5 digit groups per column,
	; 6 per row; oversized icons were removed from the table)
	; The mask matches the table's capacity (sixteen), not its current
	; size: a slot past Picross_IconIdsEnd is read from the graphics
	; data that follows the table and is used as an icon id, so an
	; eleven-entry table drew Nidoqueen and Graveler bytes as puzzles.
	; Redraw until the pick lands inside the table.
.pickIcon
	call Random
	and 15
	cp Picross_IconIdsEnd - Picross_IconIds
	jr nc, .pickIcon
	ld e, a
	ld d, 0
	ld hl, Picross_IconIds
	add hl, de
	ld a, [hl]           ; party icon id
	ld [wFlyUserIconId], a
	callba GetFlyUserIconPointer ; hl = icon graphics address
	; the callba return path restores the previous ROM bank into a,
	; so the icon bank returned by GetFlyUserIconPointer is lost;
	; recompute it from the icon id before the far copy
	ld a, [wFlyUserIconId]
	cp $80
	ld a, BANK(MonIcons)
	jr c, .copyIcon
	ld a, BANK(MonIcons2)
.copyIcon
	ld de, wPicrossGridBuffer
	ld bc, 128
	call FarCopyData2    ; copy straight from the party icon table
	ld hl, wPicrossGridBuffer
	call Picross_BuildSolution
	call Picross_LoadGFX
	call Picross_LoadTilemap
	call Picross_CountDigits
	call Picross_DrawColumnDigits
	call Picross_DrawRowDigits
	; LCD and palettes
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	; write the palettes straight into the color RAM while the LCD is
	; still off. All 8 BG palettes get the same colors: on GBC the
	; playfield inherits the BG map attributes of the previous screen,
	; and any tile left on a foreign palette would break the silhouette
	; into several colors. UpdateGBCPal_* is avoided on purpose: with
	; the enhanced GBC option active it zeroes rIE and repoints sp for
	; its transfer, which is unsafe inside this di block.
	ld a, %11100100	   ; DMG fallback, 3 white, 2 light, 1 dark, 0 black
	ldh [rBGP], a
	ld a, %11010000
	ldh [rOBP0], a
	ld hl, PicrossPalettes   ; GBC: all 8 BG palettes, low byte first
	ld c, 64
	ld a, $80                ; auto-increment from color 0
	ldh [rBGPI], a
.bgpLoop
	ld a, [hli]
	ldh [rBGPD], a
	dec c
	jr nz, .bgpLoop
	ld hl, PicrossPalettes
	ld c, 8
	ld a, $80
	ldh [rOBPI], a
.obpLoop
	ld a, [hli]
	ldh [rOBPD], a
	dec c
	jr nz, .obpLoop
	; kill the VBlank leftovers of the dialogue: the armed one-shot
	; transfers fire on the first frames and stamp stale tiles over
	; the picross screen, and input masking would eat A and B
	xor a
	ld [wJoyIgnore], a
	ldh [H_VBCOPYSIZE], a
	ldh [H_VBCOPYDOUBLESIZE], a
	ldh [H_VBCOPYBGSRC], a   ; low byte 0 disables the BG map chunk copy
	ldh [hRedrawRowOrColumnMode], a
	ldh [hVblankBackup], a   ; also gates the enhanced-GBC attribute redraw
	ld hl, hFlagsFFFA
	res 1, [hl]              ; keep the VBlankCopy grid uploads enabled
	res 4, [hl]              ; stop the enhanced-GBC palette machinery
	ld a, LCDC_ON | LCDC_BG8000 | LCDC_BG_ON ; BG map $9800, tiles $8000 unsigned, no window, no OBJ
	ldh [rLCDC], a
	reti

Picross_BuildSolution:
; in: hl = 64-byte 16x16 2bpp icon (interleaved lo/hi pairs)
; a cell belongs to the solution when BOTH bitplanes are set: only the
; black outline pixels of the icon, like the Spaceworld GoThroughLayout
	ld a, l
	ld [wPicrossPatternPtr], a
	ld a, h
	ld [wPicrossPatternPtr + 1], a
	ld hl, wPicrossSolution
	ld c, 0			   ; row
.rowLoop
	ld a, c
	ld b, a
	srl a
	srl a
	srl a
	add a
	add a
	add a
	add a
	add a			 ; 32 * (row / 8): left tile of the tile pair
	ld e, a
	ld a, b
	and 7			; row within the tile
	add a			; x2: icon rows are interleaved (lo, hi) pairs
	add a, e		; plane 0 of the left tile row
	ld e, a
	ld d, 0
	push hl			   ; save the destination pointer
	ld a, [wPicrossPatternPtr]
	ld l, a
	ld a, [wPicrossPatternPtr + 1]
	ld h, a
	add hl, de		; icon + plane 0 of the left tile row
	ld a, [hl]
	ld d, a			; plane 0 (d is free here)
	ld a, l
	add a, 1		; hi byte of the interleaved pair
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry
	ld a, [hl]
	and d			; plane 1 AND plane 0: outline pixels only
	ld b, a			; solution byte for the left 8 cells
	ld a, l
	add a, 15		; right tile: +16 bytes minus the +1 above
	ld l, a
	jr nc, .noCarry2
	inc h
.noCarry2
	ld a, [hl]
	ld d, a			; plane 0 of the right tile
	ld a, l
	add a, 1		; hi byte of the interleaved pair
	ld l, a
	jr nc, .noCarry3
	inc h
.noCarry3
	ld a, [hl]
	and d			; plane 1 AND plane 0: outline pixels only
	ld d, a               ; right 8 cells
	pop hl                ; destination
	ld a, b
	ld [hli], a
	ld a, d
	ld [hli], a
	inc c
	ld a, c
	cp 16
	jr c, .rowLoop
	ret

Picross_LoadGFX:
	; background tiles
	ld hl, PicrossBackgroundGFX
	ld de, PICROSS_BG_TILES
	ld bc, 4 * 16
	call CopyData
	; column hint strips: 4 strips of 4 rows x 3 tiles, all rows use
	; HighlightsGFX tiles 0-2
	ld de, PICROSS_COL_DIGITS
	ld b, 16			  ; 16 rows of 3 tiles
.colLoop
	push bc
	ld hl, PicrossHighlightsGFX
	ld bc, 3 * 16
	call CopyData
	pop bc
	dec b
	jr nz, .colLoop
	; row hint strips: 4 strips of 3 rows x 5 tiles
	; strip row r uses HighlightsGFX tile (3 + r) repeated 5 times
	ld de, PICROSS_ROW_DIGITS
	ld b, 4			   ; strips
.rowStripLoop
	push bc
	ld hl, PicrossHighlightsGFX + 3 * 16
	ld c, 5
	call Picross_CopyTileCTimes
	ld hl, PicrossHighlightsGFX + 4 * 16
	ld c, 5
	call Picross_CopyTileCTimes
	ld hl, PicrossHighlightsGFX + 5 * 16
	ld c, 5
	call Picross_CopyTileCTimes
	pop bc
	dec b
	jr nz, .rowStripLoop
	; table grids: 16 identical 9-tile grids
	ld de, PICROSS_TABLE
	ld b, 16
.gridLoop
	push bc
	ld hl, PicrossGridGFX
	ld bc, 9 * 16
	call CopyData
	pop bc
	dec b
	jr nz, .gridLoop
	ret

Picross_CopyTileCTimes:
; fill c tiles at de with the 16-byte tile at hl
	ld b, c
.tileLoop
	push hl
	ld c, 16
.byteLoop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .byteLoop
	pop hl
	dec b
	jr nz, .tileLoop
	ret

Picross_LoadTilemap:
	; clear GBC BG attributes so leftover palettes don't recolor the screen
	ld a, 1
	ldh [rVBK], a
	xor a
	ld hl, vBGMap0
	ld bc, $400
	call FillMemory
	xor a
	ldh [rVBK], a
	; fill the screen with the background tile
	ld a, $00
	ld hl, wTileMap
	ld bc, 20 * 18
	call FillMemory
	; bush decoration, 5x4 at (1,1)
	ld hl, wTileMap + 20 + 1
	ld bc, 5
	ld a, $01
	call FillMemory
	ld hl, wTileMap + 40 + 1
	ld bc, 5
	ld a, $01
	call FillMemory
	ld hl, wTileMap + 60 + 1
	ld bc, 5
	ld a, $02
	call FillMemory
	ld hl, wTileMap + 80 + 1
	ld bc, 5
	ld a, $03
	call FillMemory
	; column hint strips: strip g at (7 + 3g, 1..4), ids $04 + 12g
	ld hl, wTileMap + 20 + 7
	ld a, $04
	ld b, 4			   ; strips
.colStripLoop
	push bc
	push hl
	ld b, 4			   ; tile rows
.colRowLoop
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	ld de, 20 - 2
	add hl, de
	dec b
	jr nz, .colRowLoop
	pop hl
	ld de, 3
	add hl, de
	pop bc
	dec b
	jr nz, .colStripLoop
	; row hint strips: strip g at (1..5, 6 + 3g), ids $34 + 15g, row-major 5 wide
	ld hl, wTileMap + 6 * 20 + 1
	ld a, $34
	ld b, 4			   ; strips
.rowStripLoop
	push bc
	push hl
	ld b, 3			   ; tile rows
.rowRowLoop
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	ld de, 20 - 4
	add hl, de
	dec b
	jr nz, .rowRowLoop
	pop hl
	ld de, 3 * 20
	add hl, de
	pop bc
	dec b
	jr nz, .rowStripLoop
	; table grids: grid g at (7 + 3*(g&3), 6 + 3*(g/4)), ids $70 + 9g
	ld hl, wTileMap + 6 * 20 + 7
	ld a, $70
	ld b, 4			   ; grid rows
.gridRowLoop
	push hl
	ld c, 4			   ; grids per row
.gridLoop
	push hl
	push bc
	ld b, 3			   ; tile rows
.gridTileRow
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	ld de, 20 - 2
	add hl, de
	dec b
	jr nz, .gridTileRow
	pop bc
	pop hl
	ld de, 3
	add hl, de
	dec c
	jr nz, .gridLoop
	pop hl
	ld de, 3 * 20
	add hl, de
	dec b
	jr nz, .gridRowLoop
	; upload the tilemap
	ld hl, wTileMap
	ld de, vBGMap0
	ld b, SCREEN_HEIGHT
; VRAM rows are 32 bytes wide, not SCREEN_WIDTH
.rowLoop
	push bc
	ld bc, SCREEN_WIDTH
	call CopyData
	ld a, e
	add a, TILEMAP_WIDTH - SCREEN_WIDTH
	ld e, a
	jr nc, .noCarry
	inc d
.noCarry
	pop bc
	dec b
	jr nz, .rowLoop
	; GBC only: dedicate the map positions around the board to private
	; copies of the background tile in VRAM bank 1, so the cursor frame
	; can draw its top and left lines over the outer border, where the
	; Spaceworld OAM sprite drew them over the P logos. The border uses
	; the $00 background tiles, shared with the whole screen: painting
	; them would stamp ghosts everywhere, and no bank 0 tile slot is
	; free. The GBC attribute bank bit routes these positions to bank 1.
	; On DMG the frame keeps its three visible sides instead
	ldh a, [rKEY1]
	bit 7, a           ; DMG reads open bus $ff here, GBC reads 0
	jr nz, .noBorderTiles
	ld a, 1
	ld [wPicrossGBC], a
	; map ids, bank 0: top border row 5, cols 6..18 -> ids $00..$0c
	; (col 6 is the corner shared with the left border)
	ld hl, vBGMap0 + 5 * TILEMAP_WIDTH + 6
	xor a
	ld b, 13
.topIdLoop
	ld [hli], a
	inc a
	dec b
	jr nz, .topIdLoop
	; left border col 6, rows 6..17 -> ids $10..$1b
	ld hl, vBGMap0 + 6 * TILEMAP_WIDTH + 6
	ld a, $10
	ld b, 12
.leftIdLoop
	ld [hl], a
	inc a
	ld de, TILEMAP_WIDTH
	add hl, de
	dec b
	jr nz, .leftIdLoop
	; attributes, bank 1: palette 0 + tile data from VRAM bank 1
	ld a, 1
	ldh [rVBK], a
	ld hl, vBGMap0 + 5 * TILEMAP_WIDTH + 6
	ld a, $08
	ld b, 13
.topAttrLoop
	ld [hli], a
	dec b
	jr nz, .topAttrLoop
	ld hl, vBGMap0 + 6 * TILEMAP_WIDTH + 6
	ld b, 12
.leftAttrLoop
	ld [hl], a
	ld de, TILEMAP_WIDTH
	add hl, de
	dec b
	jr nz, .leftAttrLoop
	; fill the 28 bank 1 tile slots with the pristine background tile,
	; so the border positions show the P logos until a line is drawn
	ld de, $8000
	ld b, 28
.slotFillLoop
	push de
	push bc
	ld hl, PicrossBackgroundGFX
	ld bc, 16
	call CopyData
	pop bc
	pop de
	ld a, e
	add a, 16
	ld e, a
	jr nc, .noSlotCarry
	inc d
.noSlotCarry
	dec b
	jr nz, .slotFillLoop
	xor a
	ldh [rVBK], a
	; no border line drawn yet
	ld a, $ff
	ld [wPicrossBorderTopSlot], a
	ld [wPicrossBorderLeftSlot], a
.noBorderTiles
	ret

Picross_CountDigits:
	; count runs of solved cells: up to 5 per column, 6 per row
	xor a
	ld hl, wPicrossColDigits
	ld bc, 16 * 5
	call FillMemory
	ld hl, wPicrossRowDigits
	ld bc, 16 * 6
	call FillMemory
	; columns
	ld c, 0				; column x
.colLoop
	push bc
	; hl = wPicrossSolution + (x / 8)
	ld a, c
	srl a
	srl a
	srl a
	ld e, a
	ld d, 0
	ld hl, wPicrossSolution
	add hl, de
	push hl
	; hl = wPicrossColDigits + 5 * x
	ld a, c
	add a
	add a
	add a, c
	ld e, a
	ld d, 0
	ld hl, wPicrossColDigits
	add hl, de
	pop de				 ; de = solution pointer
	; b = bit mask of column x = $80 >> (x & 7)
	ld a, c
	and 7
	jr z, .maskZero
	ld b, a
	ld a, %10000000
.maskShift
	rrca
	dec b
	jr nz, .maskShift
	ld b, a			; keep the column bit mask in b
	jr .maskDone
.maskZero
	ld b, %10000000
.maskDone
	ld a, 4			 ; 4 free slots after the first
	ld [wPicrossScratchMask], a
	ld c, 16			   ; 16 cells down the column
.yLoop
	ld a, [de]
	and b
	jr z, .bit0
	inc [hl]			   ; extend or start a run
	jr .nextY
.bit0
	ld a, [hl]
	and a
	jr z, .nextY
	ld a, [wPicrossScratchMask]
	and a
	jr z, .nextY		; slots full, stay on the last one
	dec a
	ld [wPicrossScratchMask], a
	inc hl				 ; run just ended, next slot
.nextY
	inc de
	inc de
	dec c
	jr nz, .yLoop
	pop bc
	inc c
	ld a, c
	cp 16
	jr c, .colLoop
	; rows
	ld c, 0				; row y
.rowLoop
	push bc
	; hl = wPicrossRowDigits + 6 * y
	ld a, c
	ld b, a
	add a
	add a
	add a, b
	add a, b
	ld e, a
	ld d, 0
	ld hl, wPicrossRowDigits
	add hl, de
	push hl
	; de = wPicrossSolution + 2 * y
	ld a, c
	add a
	ld e, a
	ld d, 0
	ld hl, wPicrossSolution
	add hl, de
	ld d, h               ; de = solution pointer (no ex de,hl on SM83)
	ld e, l
	pop hl				 ; hl = digit slots, de = solution pointer
	ld b, %10000000		; mask, rotates right each cell
	ld a, 5			 ; 5 free slots after the first
	ld [wPicrossScratchMask], a
	ld c, 16			   ; 16 cells across the row
.xLoop
	ld a, [de]
	and b
	jr z, .rbit0
	inc [hl]
	jr .rnext
.rbit0
	ld a, [hl]
	and a
	jr z, .rnext
	ld a, [wPicrossScratchMask]
	and a
	jr z, .rnext		; slots full, stay on the last one
	dec a
	ld [wPicrossScratchMask], a
	inc hl
.rnext
	srl b
	jr nz, .rnoAdv
	ld b, %10000000
	inc de				 ; carry into the next solution byte
.rnoAdv
	dec c
	jr nz, .xLoop
	pop bc
	inc c
	ld a, c
	cp 16
	jr c, .rowLoop
	ret

Picross_DrawColumnDigits:
	ld c, 0				; column x
.colLoop
	push bc
	; block base = Picross_ColStripAddrs[x / 4]
	ld a, c
	srl a
	srl a
	ld e, a
	ld d, 0
	ld hl, Picross_ColStripAddrs
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, l
	ld [wPicrossScratchBase2], a
	ld a, h
	ld [wPicrossScratchBase2 + 1], a
	ld b, 0				; run index
.runLoop
	push bc
	; hl = wPicrossColDigits + 5 * x + run
	ld a, c
	add a
	add a
	add a, c
	ld e, a
	ld d, 0
	ld hl, wPicrossColDigits
	add hl, de
	ld e, b
	ld d, 0
	add hl, de
	ld a, [hl]
	and a
	jr nz, .draw
	; no run here: an entirely empty column shows a 0 in its first
	; slot, like the Spaceworld hint strips
	ld a, b
	and a
	jr nz, .next
	xor a
	call Picross_SetDigitPatternPtr
	jr .place
.draw
	call Picross_SetDigitPatternPtr
.place
	; d = x0 = 6 * (x & 3)
	ld a, c
	and 3
	ld e, a
	add a
	add a, e
	add a
	ld d, a
	; e = y0 = 6 * run
	ld a, b
	ld e, a
	add a
	add a, e
	add a
	ld e, a
	ld a, [wPicrossScratchBase2]
	ld l, a
	ld a, [wPicrossScratchBase2 + 1]
	ld h, a
	ld b, 3
	call Picross_DrawPattern
.next
	pop bc
	inc b
	ld a, b
	cp 5
	jr c, .runLoop
	pop bc
	inc c
	ld a, c
	cp 16
	jr c, .colLoop
	ret

Picross_DrawRowDigits:
	ld c, 0				; row y
.rowLoop
	push bc
	; block base = Picross_RowStripAddrs[y / 4]
	ld a, c
	srl a
	srl a
	ld e, a
	ld d, 0
	ld hl, Picross_RowStripAddrs
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, l
	ld [wPicrossScratchBase2], a
	ld a, h
	ld [wPicrossScratchBase2 + 1], a
	ld b, 0				; run index
.runLoop
	push bc
	; hl = wPicrossRowDigits + 6 * y + run
	ld a, c
	ld e, a
	add a
	add a
	add a, e
	add a, e
	ld l, a
	ld h, 0
	ld e, b
	ld d, 0
	add hl, de
	ld de, wPicrossRowDigits
	add hl, de
	ld a, [hl]
	and a
	jr nz, .draw
	; no run here: an entirely empty row shows a 0 in its first
	; slot, like the Spaceworld hint strips
	ld a, b
	and a
	jr nz, .next
	xor a
	call Picross_SetDigitPatternPtr
	jr .place
.draw
	call Picross_SetDigitPatternPtr
.place
	; d = x0 = 6 * run
	ld a, b
	ld e, a
	add a
	add a, e
	add a
	ld d, a
	; e = y0 = 6 * (y & 3)
	ld a, c
	and 3
	ld e, a
	add a
	add a, e
	add a
	ld e, a
	ld a, [wPicrossScratchBase2]
	ld l, a
	ld a, [wPicrossScratchBase2 + 1]
	ld h, a
	ld b, 5
	call Picross_DrawPattern
.next
	pop bc
	inc b
	ld a, b
	cp 6
	jr c, .runLoop
	pop bc
	inc c
	ld a, c
	cp 16
	jr c, .rowLoop
	ret

Picross_SetDigitPatternPtr:
; in: a = digit (1-16)
; out: [wPicrossPatternPtr] = PicrossNumbersGFX + 16 * digit
	ld e, a
	ld d, 0
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, PicrossNumbersGFX
	add hl, de
	ld a, l
	ld [wPicrossPatternPtr], a
	ld a, h
	ld [wPicrossPatternPtr + 1], a
	ret

Picross_DrawPattern:
; Draw the 5x6 2bpp pattern at [wPicrossPatternPtr] into a block of tiles.
; Pixels are ORed in, so the block must be pristine or rebuilt first.
; Source and destination both use the standard 2bpp row layout: each row
; is a (plane 0, plane 1) byte pair.
; b = block width in tiles, d = pattern x0, e = pattern y0, hl = block base
	ld a, b
	ld [wPicrossScratchW], a
	ld a, d
	ld [wPicrossScratchX0], a
	ld a, e
	ld [wPicrossScratchY0], a
	ld a, l
	ld [wPicrossScratchBase], a
	ld a, h
	ld [wPicrossScratchBase + 1], a
	ld a, [wPicrossPatternPtr]
	ld l, a
	ld a, [wPicrossPatternPtr + 1]
	ld h, a
	ld c, 0			   ; pattern row
.rowLoop
	; interleaved 2bpp: row c is a (plane 0, plane 1) byte pair
	ld a, [hli]		; plane 0 row c
	ld [wPicrossScratchP0], a
	ld a, [hli]		; plane 1 row c
	ld [wPicrossScratchP1], a
	push hl			   ; source for the next row
	ld a, [wPicrossScratchY0]
	add a, c
	ld [wPicrossScratchY], a
	ld b, 0			   ; pattern column
.pixelLoop
	push bc
	ld a, [wPicrossScratchX0]
	add a, b
	ld [wPicrossScratchX], a
	; e later: pattern bit mask = $80 >> pattern column
	; computed first because Picross_PatternPixelAddr clobbers b and de
	ld a, b
	and a
	jr z, .pmaskZero
	ld e, a
	ld a, %10000000
.pmaskShift
	srl a
	dec e
	jr nz, .pmaskShift
	jr .pmaskDone
.pmaskZero
	ld a, %10000000
.pmaskDone
	ld [wPicrossScratchMask], a
	call Picross_PatternPixelAddr ; hl = plane0 byte, a = dest bit mask
	ld d, a			   ; dest bit mask
	ld a, [wPicrossScratchMask]
	ld e, a
	; plane 0
	ld a, [wPicrossScratchP0]
	and e
	jr z, .plane1
	ld a, [hl]
	or d
	ld [hl], a
.plane1
	ld a, [wPicrossScratchP1]
	and e
	jr z, .nextPixel
	push hl
	ld a, l
	add a, 1		; plane 1 follows plane 0 in the row pair
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry
	ld a, [hl]
	or d
	ld [hl], a
	pop hl
.nextPixel
	pop bc
	inc b
	ld a, b
	cp 5
	jr c, .pixelLoop
	pop hl				; source for the next row
	inc c
	ld a, c
	cp 6
	jr c, .rowLoop
	ret

Picross_PatternPixelAddr:
; in: [wPicrossScratchX], [wPicrossScratchY]
; out: hl = address of the plane0 byte, a = bit mask of the pixel
	ld a, [wPicrossScratchY]
	srl a
	srl a
	srl a				 ; tile row
	ld e, a
	ld hl, 0
	ld a, e
	and a
	jr z, .rowMulDone
	ld b, a
.rowMul				 ; hl = tile row * block width
	ld a, [wPicrossScratchW]
	add a, l
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry
	dec b
	jr nz, .rowMul
.rowMulDone
	ld a, [wPicrossScratchX]
	srl a
	srl a
	srl a				 ; tile column
	ld e, a
	ld d, 0
	add hl, de
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl			 ; * 16 bytes per tile
	ld a, [wPicrossScratchBase]
	ld e, a
	ld a, [wPicrossScratchBase + 1]
	ld d, a
	add hl, de
	ld a, [wPicrossScratchY]
	and 7
	add a, a		; plane 0 of row y is at 2 * (y & 7)
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wPicrossScratchX]
	and 7
	jr z, .maskZero
	ld b, a
	ld a, %10000000
.maskShift
	rrca
	dec b
	jr nz, .maskShift
	jr .maskDone
.maskZero
	ld a, %10000000
.maskDone
	ret

Picross_ReplacePattern:
; Overwrite the 5x5 2bpp pattern at [wPicrossPatternPtr] into a block of
; tiles. Unlike Picross_DrawPattern, both bit planes of every pixel are
; replaced, so the pattern fully covers the base image instead of
; blending with it. Source and destination both use the standard 2bpp
; row layout: each row is a (plane 0, plane 1) byte pair.
; b = block width in tiles, d = pattern x0, e = pattern y0, hl = block base
	ld a, b
	ld [wPicrossScratchW], a
	ld a, d
	ld [wPicrossScratchX0], a
	ld a, e
	ld [wPicrossScratchY0], a
	ld a, l
	ld [wPicrossScratchBase], a
	ld a, h
	ld [wPicrossScratchBase + 1], a
	ld a, [wPicrossPatternPtr]
	ld l, a
	ld a, [wPicrossPatternPtr + 1]
	ld h, a
	ld c, 0				; pattern row
.rowLoop
	ld a, [hli]			; plane 0 row c
	ld [wPicrossScratchP0], a
	ld a, [hli]			; plane 1 row c
	ld [wPicrossScratchP1], a
	push hl				; source for the next row
	ld a, [wPicrossScratchY0]
	add a, c
	ld [wPicrossScratchY], a
	ld b, 0				; pattern column
.pixelLoop
	push bc
	ld a, [wPicrossScratchX0]
	add a, b
	ld [wPicrossScratchX], a
	ld a, b
	and a
	jr z, .pmaskZero
	ld e, a
	ld a, %10000000
.pmaskShift
	srl a
	dec e
	jr nz, .pmaskShift
	jr .pmaskDone
.pmaskZero
	ld a, %10000000
.pmaskDone
	ld [wPicrossScratchMask], a
	call Picross_PatternPixelAddr	; hl = plane 0 byte, a = dest bit mask
	ld d, a				; dest bit mask
	ld a, d
	cpl
	ld e, a				; inverted dest bit mask
	ld a, [wPicrossScratchMask]
	ld c, a				; pattern bit mask
	; plane 0
	ld a, [wPicrossScratchP0]
	and c
	jr z, .p0clear
	ld a, [hl]
	or d
	ld [hl], a
	jr .plane1
.p0clear
	ld a, [hl]
	and e
	ld [hl], a
.plane1
	push hl
	ld a, l
	add a, 1			; plane 1 follows plane 0 in the row pair
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry
	ld a, [wPicrossScratchP1]
	and c
	jr z, .p1clear
	ld a, [hl]
	or d
	ld [hl], a
	jr .p1done
.p1clear
	ld a, [hl]
	and e
	ld [hl], a
.p1done
	pop hl
	pop bc
	inc b
	ld a, b
	cp 5
	jr c, .pixelLoop
	pop hl				; source for the next row
	inc c
	ld a, c
	cp 5
	jr c, .rowLoop
	ret

Picross_SetBlackPixel:
; OR a black pixel (both bit planes) at (d, e) of the block defined by
; wPicrossScratchBase and wPicrossScratchW
	ld a, d
	ld [wPicrossScratchX], a
	ld a, e
	ld [wPicrossScratchY], a
	call Picross_PatternPixelAddr	; hl = plane 0 byte, a = bit mask
	ld d, a
	ld a, [hl]
	or d
	ld [hl], a
	inc hl				; plane 1 follows plane 0
	ld a, [hl]
	or d
	ld [hl], a
	ret

Picross_DrawHLine:
; OR-black horizontal line: d = x, e = y, b = length
.loop
	push bc
	push de
	call Picross_SetBlackPixel
	pop de
	pop bc
	inc d
	dec b
	jr nz, .loop
	ret

Picross_DrawVLine:
; OR-black vertical line: d = x, e = y, b = length
.loop
	push bc
	push de
	call Picross_SetBlackPixel
	pop de
	pop bc
	inc e
	dec b
	jr nz, .loop
	ret

Picross_Run:
	; draw the initial cursor frame, once the init's di block is over
	ld a, 1
	ld [wPicrossCursorVisible], a
	call Picross_RedrawCurrentGrid
	call Picross_RedrawCursorSpills
.loop
	call DelayFrame
	call Joypad
	; SELECT or START quits at any time; the Spaceworld picross exits
	; on START, and a pad mapping without SELECT can still leave
	ldh a, [hJoyPressed]
	and SELECT | START
	ret nz
	ld a, [wPicrossSolved]
	and a
	jr z, .playing
	; solved: any button exits
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON | START
	ret nz
	jr .loop
.playing
	call Picross_UpdateBlink
	call Picross_UpdateDust
	call Picross_MoveCursor
	call Picross_HandleAB
	jr .loop

Picross_UpdateBlink:
; the Spaceworld cursor frameset blinks: 8 frames visible, 8 hidden
	ld hl, wPicrossBlinkTimer
	inc [hl]
	ld a, [hl]
	cp 8
	ret c
	ld [hl], 0
	ld a, [wPicrossCursorVisible]
	xor 1
	ld [wPicrossCursorVisible], a
	; Picross_RedrawGrid checks the flag, so both phases just redraw
	; the grids holding the cursor frame and its spill lines
	call Picross_RedrawCurrentGrid
	call Picross_RedrawCursorSpills
	ret

Picross_UpdateDust:
; the dust poof over the last colored cell: first frame, second frame,
; then it disappears with the timer
	ld hl, wPicrossDustTimer
	ld a, [hl]
	and a
	ret z
	dec [hl]
	jr z, .erase
	ld a, [hl]
	cp 4
	ret nz
	; half of the timer left: switch to the second frame
	call Picross_RedrawDustGrid
	ret
.erase
	call Picross_RedrawDustGrid
	ret

Picross_MoveCursor:
	ld hl, wPicrossMoveDelay
	ld a, [hl]
	and a
	jr z, .checkKeys
	dec [hl]
	ret
.checkKeys
	ldh a, [hJoyHeld]
	and D_UP
	jr nz, .up
	ldh a, [hJoyHeld]
	and D_DOWN
	jr nz, .down
	ldh a, [hJoyHeld]
	and D_LEFT
	jr nz, .left
	ldh a, [hJoyHeld]
	and D_RIGHT
	jr nz, .right
	ret
 .up
	ld a, [wPicrossCursorCellY]
	and a
	ret z
	call Picross_GridNumber
	ld c, a                          ; c = the grid being left
	ld a, [wPicrossCursorCellX]
	ld [wPicrossScratchX0], a        ; old cell, to erase its spill lines
	ld a, [wPicrossCursorCellY]
	ld [wPicrossScratchY0], a
	dec a
	ld [wPicrossCursorCellY], a
	jr .moved
.down
	ld a, [wPicrossCursorCellY]
	cp 15
	ret nc
	call Picross_GridNumber
	ld c, a                          ; c = the grid being left
	ld a, [wPicrossCursorCellX]
	ld [wPicrossScratchX0], a        ; old cell, to erase its spill lines
	ld a, [wPicrossCursorCellY]
	ld [wPicrossScratchY0], a
	inc a
	ld [wPicrossCursorCellY], a
	jr .moved
.left
	ld a, [wPicrossCursorCellX]
	and a
	ret z
	call Picross_GridNumber
	ld c, a                          ; c = the grid being left
	ld a, [wPicrossCursorCellX]
	ld [wPicrossScratchX0], a        ; old cell, to erase its spill lines
	dec a
	ld [wPicrossCursorCellX], a
	ld a, [wPicrossCursorCellY]
	ld [wPicrossScratchY0], a
	jr .moved
.right
	ld a, [wPicrossCursorCellX]
	cp 15
	ret nc
	call Picross_GridNumber
	ld c, a                          ; c = the grid being left
	ld a, [wPicrossCursorCellX]
	ld [wPicrossScratchX0], a        ; old cell, to erase its spill lines
	inc a
	ld [wPicrossCursorCellX], a
	ld a, [wPicrossCursorCellY]
	ld [wPicrossScratchY0], a
.moved
	ld a, 8			; auto-repeat delay
	ld [wPicrossMoveDelay], a
	; erase the frame at the old position. Plan every erase first:
	; Picross_RedrawGrid clobbers c and the scratch bytes, so the old
	; grid number and the erase decisions go through WRAM. The grids
	; above and to the left of the old one hold the old frame's spill
	; lines when it sat on its grid's top row / left column, and they
	; are redrawn without any shortcut: a skipped one leaves a black
	; line behind on the block separators.
	ld a, c
	ld [wPicrossOldGrid], a
	xor a
	ld [wPicrossEraseFlags], a
	ld a, [wPicrossScratchY0]
	and 3
	jr nz, .planNoAbove
	ld a, c
	and $0c				; old grid row * 4
	jr z, .planNoAbove
	ld hl, wPicrossEraseFlags
	set 0, [hl]
.planNoAbove
	ld a, [wPicrossScratchX0]
	and 3
	jr nz, .planNoLeft
	ld a, c
	and 3
	jr z, .planNoLeft		; left playfield column
	ld hl, wPicrossEraseFlags
	set 1, [hl]
.planNoLeft
	ld a, [wPicrossEraseFlags]
	bit 0, a
	jr z, .noOldAbove
	ld a, [wPicrossOldGrid]
	sub 4
	call Picross_RedrawGrid
.noOldAbove
	ld a, [wPicrossEraseFlags]
	bit 1, a
	jr z, .noOldLeft
	ld a, [wPicrossOldGrid]
	dec a
	call Picross_RedrawGrid
.noOldLeft
	call Picross_GridNumber		; a = the grid the cursor entered
	ld b, a
	ld a, [wPicrossOldGrid]
	cp b
	jr z, .noOldOwn			; same 4x4 grid, one upload is enough
	call Picross_RedrawGrid		; a = old grid: erase its frame
.noOldOwn
	; sweep painting: with A or B held, the entered cell takes the
	; last set cell type, like the Spaceworld SetTargetCellType
	ldh a, [hJoyHeld]
	and A_BUTTON | B_BUTTON
	call nz, Picross_PaintCell
	call Picross_RedrawCurrentGrid	; draw the frame at the new position
	call Picross_RedrawCursorSpills	; and its spill lines
	ret

Picross_HandleAB:
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr nz, .a
	ldh a, [hJoyPressed]
	and B_BUTTON
	jr nz, .b
	ret
.a
	call Picross_CellOffset
	ld b, a
	ld hl, wPicrossColored
	add hl, de
	ld a, [hl]
	and b
	jr nz, .clearColored
	ld a, [hl]
	or b
	ld [hl], a
	ld hl, wPicrossMarked
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	ld a, 1
	jr .acted
.clearColored
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	xor a
	jr .acted
.b
	call Picross_CellOffset
	ld b, a
	ld hl, wPicrossMarked
	add hl, de
	ld a, [hl]
	and b
	jr nz, .clearMarked
	ld a, [hl]
	or b
	ld [hl], a
	ld hl, wPicrossColored
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	ld a, 2
	jr .acted
.clearMarked
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	xor a
.acted
	; remember the resulting cell type for the sweep painting
	ld [wPicrossCurrentCellType], a
	cp 1
	jr nz, .noDust
	call Picross_StartDust		; poof on the newly colored cell
.noDust
	call Picross_RedrawCurrentGrid
	call Picross_CheckSolved
	ret

Picross_PaintCell:
; overwrite the cell under the cursor with wPicrossCurrentCellType,
; the sweep counterpart of the A/B toggle: with a direction held the
; Spaceworld SetTargetCellType overwrites instead of toggling
	ld a, [wPicrossCurrentCellType]
	cp 2
	jr z, .marked
	cp 1
	jr z, .colored
	; type 0: empty, sweep-erase both bits
	call Picross_CellOffset
	ld b, a
	ld hl, wPicrossColored
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	ld hl, wPicrossMarked
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	ret
.colored
	call Picross_CellOffset
	ld b, a
	ld hl, wPicrossColored
	add hl, de
	ld a, b
	or [hl]
	ld [hl], a
	ld hl, wPicrossMarked
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	call Picross_StartDust
	call Picross_CheckSolved
	ret
.marked
	call Picross_CellOffset
	ld b, a
	ld hl, wPicrossMarked
	add hl, de
	ld a, b
	or [hl]
	ld [hl], a
	ld hl, wPicrossColored
	add hl, de
	ld a, b
	cpl
	and [hl]
	ld [hl], a
	call Picross_CheckSolved
	ret

Picross_StartDust:
; start the dust poof over the cell under the cursor
	ld a, 8
	ld [wPicrossDustTimer], a
	ld a, [wPicrossCursorCellX]
	ld [wPicrossDustCellX], a
	ld a, [wPicrossCursorCellY]
	ld [wPicrossDustCellY], a
	ret

Picross_RedrawDustGrid:
; redraw the 4x4 grid holding the dust cell
	ld a, [wPicrossDustCellY]
	srl a
	srl a
	add a
	add a
	ld b, a
	ld a, [wPicrossDustCellX]
	srl a
	srl a
	or b
	call Picross_RedrawGrid
	ret

Picross_CellOffset:
; out: de = byte offset into the cell bit arrays, a = bit mask
	ld a, [wPicrossCursorCellX]
	ld b, a
	srl a
	srl a
	srl a
	ld c, a
	ld a, [wPicrossCursorCellY]
	add a
	add a, c			  ; 2y + x/8
	ld e, a
	ld d, 0
	ld a, [wPicrossCursorCellX]
	and 7
	jr z, .maskZero
	ld b, a
	ld a, %10000000
.shift
	rrca
	dec b
	jr nz, .shift
	jr .done
.maskZero
	ld a, %10000000
.done
	ret

Picross_GridNumber:
; a = number (0-15) of the 4x4 grid containing the cursor
	ld a, [wPicrossCursorCellY]
	srl a
	srl a
	add a
	add a				 ; 4 * (cellY / 4)
	ld b, a
	ld a, [wPicrossCursorCellX]
	srl a
	srl a
	add a, b			 ; + cellX / 4
	ret

Picross_RedrawCurrentGrid:
	call Picross_GridNumber
Picross_RedrawGrid:
; a = grid number (0-15)
	ld [wPicrossScratchGrid], a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl			 ; 16 * grid
	push hl
	add hl, hl
	add hl, hl
	add hl, hl			 ; 128 * grid
	pop de
	add hl, de			 ; 144 * grid
	ld de, PICROSS_TABLE
	add hl, de
	push hl				; VRAM destination
	; rebuild the 9-tile image from the pristine tiles
	ld hl, PicrossGridGFX
	ld de, wPicrossGridBuffer
	ld bc, 9 * 16
	call CopyData
	; local cursor cell, $ff if the cursor is outside this grid
	ld a, [wPicrossScratchGrid]
	and 3
	add a
	add a			; 4 * (grid & 3)
	ld b, a
	ld a, [wPicrossCursorCellX]
	sub b
	jr c, .noCursor
	cp 4
	jr nc, .noCursor
	ld e, a
	ld a, [wPicrossScratchGrid]
	srl a
	srl a			; grid / 4
	add a
	add a			; 4 * (grid / 4)
	ld b, a
	ld a, [wPicrossCursorCellY]
	sub b
	jr c, .noCursor
	cp 4
	jr nc, .noCursor
	add a
	add a
	add a, e		; 4 * local y + local x
	ld [wPicrossScratchCursorCell], a
	jr .cursorReady
.noCursor
	ld a, $ff
	ld [wPicrossScratchCursorCell], a
.cursorReady
	; overlay the cell states
	ld c, 0				; local cell index
.cellLoop
	ld a, [wPicrossScratchGrid]
	and 3
	add a
	add a				 ; 4 * (grid & 3)
	ld b, a
	ld a, c
	and 3
	add a, b
	ld [wPicrossScratchX], a   ; global x
	ld a, [wPicrossScratchGrid]
	srl a
	srl a
	add a
	add a				 ; 4 * (grid / 4)
	ld b, a
	ld a, c
	srl a
	srl a
	add a, b
	ld [wPicrossScratchY], a   ; global y
	; de = byte offset = 2y + x/8
	ld a, [wPicrossScratchY]
	add a
	ld e, a
	ld a, [wPicrossScratchX]
	srl a
	srl a
	srl a
	add a, e
	ld e, a
	ld d, 0
	; b = bit mask
	ld a, [wPicrossScratchX]
	and 7
	jr z, .maskZero
	ld b, a
	ld a, %10000000
.maskShift
	rrca
	dec b
	jr nz, .maskShift
	jr .maskDone
.maskZero
	ld a, %10000000
.maskDone
	ld b, a
	; colored?
	ld hl, wPicrossColored
	add hl, de
	ld a, [hl]
	and b
	jr nz, .colored
	; marked?
	ld hl, wPicrossMarked
	add hl, de
	ld a, [hl]
	and b
	jr z, .cursorOnly
	ld a, LOW(Picross_MarkedCellGFX)
	ld [wPicrossPatternPtr], a
	ld a, HIGH(Picross_MarkedCellGFX)
	ld [wPicrossPatternPtr + 1], a
	jr .drawCell
.cursorOnly
	; empty cell: nothing to draw here, the cursor frame is drawn
	; once the cell loop is over
	jr .nextCell
.colored
	ld a, LOW(Picross_ColoredCellGFX)
	ld [wPicrossPatternPtr], a
	ld a, HIGH(Picross_ColoredCellGFX)
	ld [wPicrossPatternPtr + 1], a
.drawCell
	; d = x0 = 6 * (cell & 3), e = y0 = 6 * (cell / 4)
	ld a, c
	and 3
	ld e, a
	add a
	add a, e
	add a
	ld d, a
	ld a, c
	srl a
	srl a
	ld e, a
	add a
	add a, e
	add a
	ld e, a
	ld hl, wPicrossGridBuffer
	ld b, 3
	push bc               ; ReplacePattern clobbers c (the cell index)
	call Picross_ReplacePattern
	pop bc
.nextCell
	inc c
	ld a, c
	cp 16
	jp c, .cellLoop
	; cursor frame: the frame lines sit on the cell borders, unlike the
	; Spaceworld OAM sprite it is drawn into the grid tiles themselves.
	; The blink hides the frame entirely, spill lines included
	ld a, [wPicrossCursorVisible]
	and a
	jp z, .noSpillLeft
	ld hl, wPicrossGridBuffer
	ld a, l
	ld [wPicrossScratchBase], a
	ld a, h
	ld [wPicrossScratchBase + 1], a
	ld a, 3
	ld [wPicrossScratchW], a
	ld a, [wPicrossScratchCursorCell]
	inc a
	jr z, .frameSpills		; cursor outside this grid
	dec a
	ld c, a				; c = local cursor cell index
	ld a, c
	and 3
	ld e, a
	add a
	add a, e
	add a
	ld [wPicrossScratchX0], a	; x0 = 6 * (cell & 3)
	ld a, c
	srl a
	srl a
	ld e, a
	add a
	add a, e
	add a
	ld [wPicrossScratchY0], a	; y0 = 6 * (cell / 4)
	; bottom line at y0 + 5, skipping the bottom left corner pixel
	; when the left line belongs to the grid to the left
	ld a, c
	and 3
	jr z, .frameBottomClip
	ld a, [wPicrossScratchX0]
	dec a
	ld d, a
	ld b, 7
	jr .frameBottom
.frameBottomClip
	ld a, [wPicrossScratchX0]
	ld d, a
	ld b, 6
.frameBottom
	ld a, [wPicrossScratchY0]
	add a, 5
	ld e, a
	call Picross_DrawHLine
	; right line at x0 + 5
	ld a, [wPicrossScratchX0]
	add a, 5
	ld d, a
	ld a, [wPicrossScratchY0]
	ld e, a
	ld b, 5
	call Picross_DrawVLine
	; top line at y0 - 1, not on this grid's top row: that line is
	; drawn by the grid above
	ld a, c
	srl a
	srl a
	and a
	jr z, .frameLeft
	ld a, c
	and 3
	jr z, .frameTopClip
	ld a, [wPicrossScratchX0]
	dec a
	ld d, a
	ld b, 7
	jr .frameTop
.frameTopClip
	ld a, [wPicrossScratchX0]
	ld d, a
	ld b, 6
.frameTop
	ld a, [wPicrossScratchY0]
	dec a
	ld e, a
	call Picross_DrawHLine
.frameLeft
	; left line at x0 - 1, not on this grid's left column: that line
	; is drawn by the grid to the left
	ld a, c
	and 3
	jr z, .frameSpills
	ld a, [wPicrossScratchX0]
	dec a
	ld d, a
	ld a, [wPicrossScratchY0]
	ld e, a
	ld b, 5
	call Picross_DrawVLine
.frameSpills
	; frame lines of a cursor sitting in a neighbouring grid: the top
	; line of a cursor on the top row of the grid below is drawn in
	; this grid's bottom edge row
	call Picross_GridNumber		; a = cursor's grid
	ld e, a
	ld a, [wPicrossScratchGrid]
	add a, 4
	cp e
	jr nz, .noSpillAbove
	ld a, [wPicrossCursorCellY]
	and 3
	jr nz, .noSpillAbove
	ld a, [wPicrossCursorCellX]
	and 3
	jr z, .spillAboveClip
	ld e, a
	add a
	add a, e
	add a				; 6 * cursor local x
	dec a
	ld d, a
	ld b, 7
	jr .spillAbove
.spillAboveClip
	xor a
	ld d, a
	ld b, 6
.spillAbove
	ld e, 23
	call Picross_DrawHLine
.noSpillAbove
	; the left line of a cursor on the left column of the grid to the
	; right is drawn in this grid's right edge column
	ld a, [wPicrossScratchGrid]
	and 3
	cp 3
	jr z, .noSpillLeft		; no grid to the right
	call Picross_GridNumber
	ld e, a
	ld a, [wPicrossScratchGrid]
	inc a
	cp e
	jr nz, .noSpillLeft
	ld a, [wPicrossCursorCellX]
	and 3
	jr nz, .noSpillLeft
	ld d, 23
	ld b, 6
	ld a, [wPicrossCursorCellY]
	and 3
	ld e, a
	add a
	add a, e
	add a				; 6 * cursor local y
	ld e, a
	ld a, [wPicrossCursorCellY]
	and 3
	jr z, .spillLeft
	dec e
	ld b, 7
.spillLeft
	call Picross_DrawVLine
.noSpillLeft
	; dust poof over the last colored cell, drawn on top of everything
	ld a, [wPicrossDustTimer]
	and a
	jr z, .dustDone
	; is the dust cell inside this grid?
	ld a, [wPicrossScratchGrid]
	and 3
	add a
	add a
	ld b, a
	ld a, [wPicrossDustCellX]
	sub b
	jr c, .dustDone
	cp 4
	jr nc, .dustDone
	ld e, a
	ld a, [wPicrossScratchGrid]
	srl a
	srl a
	add a
	add a
	ld b, a
	ld a, [wPicrossDustCellY]
	sub b
	jr c, .dustDone
	cp 4
	jr nc, .dustDone
	add a
	add a
	add a, e			; 4 * local y + local x
	ld c, a
	ld a, [wPicrossDustTimer]
	cp 5
	jr c, .dustFrame2
	ld a, LOW(Picross_Dust1GFX)
	ld [wPicrossPatternPtr], a
	ld a, HIGH(Picross_Dust1GFX)
	ld [wPicrossPatternPtr + 1], a
	jr .dustPlace
.dustFrame2
	ld a, LOW(Picross_Dust2GFX)
	ld [wPicrossPatternPtr], a
	ld a, HIGH(Picross_Dust2GFX)
	ld [wPicrossPatternPtr + 1], a
.dustPlace
	ld a, c
	and 3
	ld e, a
	add a
	add a, e
	add a
	ld d, a			; x0 = 6 * local x
	ld a, c
	srl a
	srl a
	ld e, a
	add a
	add a, e
	add a
	ld e, a			; y0 = 6 * local y
	ld hl, wPicrossGridBuffer
	ld b, 3
	call Picross_ReplacePattern
.dustDone
	; upload the 9 tiles to VRAM
	pop hl
	ld de, wPicrossGridBuffer
	call Picross_UploadGrid
	ret

Picross_UploadGrid:
; hl = VRAM destination, de = WRAM source, 9 tiles
; CopyVideoData: copy c 2bpp tiles from b:de to hl, 8 tiles per VBlank
	ld c, 9
	ld b, 1			   ; any valid ROM bank, the source is in WRAM
	call CopyVideoData
	ret

Picross_RedrawCursorSpills:
; redraw the grids that hold the cursor frame lines falling outside the
; cursor's own grid: the top line sits in the grid above when the cursor
; is on its grid's top row, the left line in the grid to the left when
; it is on its grid's left column
	ld a, [wPicrossCursorCellY]
	and 3
	jr nz, .noAbove
	call Picross_GridNumber
	and $0c				; grid row * 4
	jr z, .noAbove			; top playfield row: no grid above
	call Picross_GridNumber
	sub 4
	call Picross_RedrawGrid
.noAbove
	ld a, [wPicrossCursorCellX]
	and 3
	jr nz, .noLeft
	call Picross_GridNumber
	and 3
	jr z, .noLeft			; left playfield column: no grid left
	call Picross_GridNumber
	dec a
	call Picross_RedrawGrid
.noLeft
	call Picross_BorderSpills
	ret

Picross_BorderSpills:
; draw or erase the cursor frame lines that fall onto the outer border
; when the cursor sits on the playfield's top row or left column. The
; border positions point at private background copies in VRAM bank 1
; (see Picross_LoadTilemap), so the lines overlay the P logos like the
; Spaceworld OAM sprite instead of stopping at the board edge. GBC
; only: the DMG fallback keeps the frame's three visible sides
	ld a, [wPicrossGBC]
	and a
	ret z
	; erase the previously drawn top line, if any
	ld a, [wPicrossBorderTopSlot]
	cp $ff
	jr z, .topErased
	call Picross_EraseBorderPair
	ld a, $ff
	ld [wPicrossBorderTopSlot], a
.topErased
	; erase the previously drawn left line, if any
	ld a, [wPicrossBorderLeftSlot]
	cp $ff
	jr z, .leftErased
	call Picross_EraseBorderPair
	ld a, $ff
	ld [wPicrossBorderLeftSlot], a
.leftErased
	; draw the new lines if the frame is visible and on the border
	ld a, [wPicrossCursorVisible]
	and a
	ret z
	ld a, [wPicrossCursorCellY]
	and a
	call z, Picross_DrawBorderTop
	ld a, [wPicrossCursorCellX]
	and a
	call z, Picross_DrawBorderLeft
	ret

Picross_DrawBorderTop:
; the top frame line of a cursor on the playfield's top row, drawn at
; global y 47 over the border. Slot ids follow the border columns
; (col 6..18 -> $00..$0c); the 7px line spans at most two of them.
; Unlike a cursor inside the board, the full 7px run is drawn here: on
; the border row no neighbouring grid draws the corner pixels
	ld a, [wPicrossCursorCellX]
	ld e, a
	add a
	add a, e
	add a             ; 6 * cellX
	add a, 55        ; global x of the line's left end
	srl a
	srl a
	srl a            ; a = screen column of the left tile
	sub 6            ; a = bank 1 slot id of the tile pair
	ld [wPicrossBorderTopSlot], a
	push af
	; stage the pristine pair in the grid buffer
	ld hl, PicrossBackgroundGFX
	ld de, wPicrossGridBuffer
	ld bc, 2 * 16
	call CopyData
	ld a, LOW(wPicrossGridBuffer)
	ld [wPicrossScratchBase], a
	ld a, HIGH(wPicrossGridBuffer)
	ld [wPicrossScratchBase + 1], a
	ld a, 2
	ld [wPicrossScratchW], a
	; CopyData advanced de, so recompute the pixel x from the cell
	ld a, [wPicrossCursorCellX]
	ld e, a
	add a
	add a, e
	add a             ; 6 * cellX
	add a, 55        ; global x of the line's left end
	and 7            ; x within the left tile
	ld d, a
	ld e, 7          ; global y 47 = bottom row of the border tiles
	ld b, 7
	call Picross_DrawHLine
	pop af
	call Picross_BorderSlotAddr
	ld a, 1
	ldh [rVBK], a
	ld b, 1          ; any valid ROM bank, the source is in WRAM
	ld c, 2
	ld de, wPicrossGridBuffer
	call CopyVideoData
	xor a
	ldh [rVBK], a
	ret

Picross_DrawBorderLeft:
; the left frame line of a cursor on the playfield's left column,
; drawn at global x 55 over the border. Rows 6..17 map to slots
; $10..$1b. On the top row the line skips the corner pixel at
; (55, 47): the top border line, which always runs then, draws it
	ld a, [wPicrossCursorCellY]
	ld e, a
	and a
	jr nz, .notTopRow
	ld d, 48         ; global y of the line's top end, below the corner
	jr .haveY
.notTopRow
	add a
	add a, e
	add a             ; 6 * cellY
	add a, 47        ; global y of the line's top end
	ld d, a
.haveY
	ld a, d
	srl a
	srl a
	srl a            ; a = screen row of the top tile
	add a, $10 - 6   ; a = bank 1 slot id of the tile pair
	ld [wPicrossBorderLeftSlot], a
	push af
	; stage the pristine pair in the grid buffer
	ld hl, PicrossBackgroundGFX
	ld de, wPicrossGridBuffer
	ld bc, 2 * 16
	call CopyData
	ld a, LOW(wPicrossGridBuffer)
	ld [wPicrossScratchBase], a
	ld a, HIGH(wPicrossGridBuffer)
	ld [wPicrossScratchBase + 1], a
	ld a, 1          ; rows below y 7 use the next tile of the pair
	ld [wPicrossScratchW], a
	; CopyData advanced de, so recompute the pixel y from the cell
	ld a, [wPicrossCursorCellY]
	ld e, a
	and a
	jr nz, .remNotTop
	ld a, 48
	jr .remHave
.remNotTop
	add a
	add a, e
	add a
	add a, 47
.remHave
	and 7            ; y within the top tile
	ld e, a
	ld d, 7          ; global x 55 = right column of the border tiles
	ld a, [wPicrossCursorCellY]
	and a
	ld b, 6
	jr z, .lenReady
	ld b, 7
.lenReady
	call Picross_DrawVLine
	pop af
	call Picross_BorderSlotAddr
	ld a, 1
	ldh [rVBK], a
	ld b, 1          ; any valid ROM bank, the source is in WRAM
	ld c, 2
	ld de, wPicrossGridBuffer
	call CopyVideoData
	xor a
	ldh [rVBK], a
	ret

Picross_EraseBorderPair:
; in: a = bank 1 tile slot id; restore its two tiles to the pristine
; background tile with a VBlank queued copy
	call Picross_BorderSlotAddr
	ld a, 1
	ldh [rVBK], a
	ld a, BANK(PicrossBackgroundGFX)
	ld b, a
	ld c, 2
	ld de, PicrossBackgroundGFX
	call CopyVideoData
	xor a
	ldh [rVBK], a
	ret

Picross_BorderSlotAddr:
; in: a = bank 1 tile slot id; out: hl = $8000 + 16 * a
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, $8000
	add hl, de
	ret

Picross_ClearBorder:
; on leaving the minigame, restore the border tile pair copies so no
; frame line outlives the picross in VRAM bank 1
	ld a, [wPicrossGBC]
	and a
	ret z
	ld a, [wPicrossBorderTopSlot]
	cp $ff
	call nz, Picross_EraseBorderPair
	ld a, $ff
	ld [wPicrossBorderTopSlot], a
	ld a, [wPicrossBorderLeftSlot]
	cp $ff
	call nz, Picross_EraseBorderPair
	ld a, $ff
	ld [wPicrossBorderLeftSlot], a
	ret

Picross_CheckSolved:
	ld hl, wPicrossSolution
	ld de, wPicrossColored
	ld c, 32
	ld b, 0
.loop
	ld a, [de]
	inc de
	xor [hl]
	inc hl
	or b
	ld b, a
	dec c
	jr nz, .loop
	ld a, b
	and a
	ret nz
	ld a, 1
	ld [wPicrossSolved], a
	; hide the cursor: the Spaceworld version deallocates its cursor
	; sprite once the puzzle is solved
	xor a
	ld [wPicrossCursorVisible], a
	call Picross_RedrawCurrentGrid
	call Picross_RedrawCursorSpills
	ret

; cell overlay patterns, 5x5: each row is a (plane 0, plane 1) byte
; pair, as read by Picross_ReplacePattern. The patterns cover the whole
; cell interior so the base texture never bleeds through.
Picross_ColoredCellGFX:
; checked cell: black border on the left and top, uniform dark fill,
; matching the Spaceworld look
	db %11111000, %11111000
	db %10000000, %11111000
	db %10000000, %11111000
	db %10000000, %11111000
	db %10000000, %11111000

Picross_MarkedCellGFX:
; X mark over the base cell texture, ported from the Spaceworld .marked
; pattern
	db %00000000, %00000000
	db %01101000, %01010000
	db %01001000, %00100000
	db %00001000, %01010000
	db %01111000, %00000000

Picross_Dust1GFX:
; dust poof, first frame: solid cloud with a light center pixel, in the
; same 5x5 format as the cell overlays. The Spaceworld version animates
; two 1x1 OAM tiles; without free OBJ tiles in this VRAM layout the
; poof is drawn into the grid tiles instead
	db %01110000, %01110000
	db %11111000, %11111000
	db %11111000, %11011000
	db %11111000, %11111000
	db %01110000, %01110000

Picross_Dust2GFX:
; dust poof, second frame: a smaller hollow ring as the dust settles
	db %00000000, %00000000
	db %01110000, %01110000
	db %01010000, %01010000
	db %01110000, %01110000
	db %00000000, %00000000

Picross_ColStripAddrs:
	dw $8040, $8100, $81c0, $8280

Picross_RowStripAddrs:
	dw $8340, $8430, $8520, $8610

; puzzle pool: party icon ids, see constants/sprite_constants.asm
Picross_IconIds:
	; Tuto
	db ICON_GENGAR
	; Easy
	db ICON_SNEASEL
	db ICON_VENONAT
	db ICON_ALAKAZAM
	db ICON_PERSIAN
	db ICON_SNORLAX
	; Medium
;	db ICON_CHARIZARD
;	db ICON_AERODACTYL
;	db ICON_ARTICUNO
;	db ICON_BUTTERFREE
;	db ICON_MEWTWO
	; Hard
;	db ICON_MAGNETON
;	db ICON_NINETALES
;	db ICON_ONIX
;	db ICON_PIKACHU
;	db ICON_SCYTHER
Picross_IconIdsEnd:

PicrossNumbersGFX:    INCBIN "gfx/picross/picross_numbers.2bpp"
PicrossBackgroundGFX: INCBIN "gfx/picross/picross_background.2bpp"
PicrossHighlightsGFX: INCBIN "gfx/picross/picross_highlights.2bpp"
PicrossGridGFX:       INCBIN "gfx/picross/picross_grid.2bpp"

PicrossPalettes:
; PAL_MEWMON from the Spaceworld super palettes
; (pokegold-spaceworld/data/sgb/super_palettes.asm): off-white, peach,
; violet brown, black. Shared by the GBC BG palettes and OBJ palette 0;
; the DMG fallback maps them onto the four gray shades.
	dw $739C, $46DE, $4DD0, $1084
