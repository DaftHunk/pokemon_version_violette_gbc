; TCG card table, 16-byte entries:
; +0 bank, +1 gfx (2bpp), +3 attrmap, +5 gbcpal, +7 w (tiles), +8 h (tiles), +9 npal
TCG_CARD_SURFING_PIKACHU EQU 0
TCG_CARD_COUNT EQU 1

TCGCardTable:
	db BANK(TCGCardGFX_SurfingPikachu)
	dw TCGCardGFX_SurfingPikachu
	dw TCGCardAttrMap_SurfingPikachu
	dw TCGCardPal_SurfingPikachu
	db 16, 12, 3
	ds 6
