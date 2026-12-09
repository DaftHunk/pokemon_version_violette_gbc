PewterNidoranHouseScript:
	jp EnableAutoTextBoxDrawing

PewterNidoranHouseTextPointers:
	dw PewterNidoranHouseText1
	dw PewterNidoranHouseText2
	dw PewterNidoranHouseText3
	dw PewterNidoranHouseSign_Photo

PewterNidoranHouseText1:
	TX_FAR _PewterNidoranHouseText1
	TX_ASM
	ld a, NIDORAN_F
	call DisplayPokedex
	jp TextScriptEnd

PewterNidoranHouseText2:
	TX_FAR _PewterNidoranHouseText2
	db "@"

PewterNidoranHouseText3:
	TX_FAR _PewterNidoranHouseText3
	db "@"

PewterNidoranHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_NIDORANF
	ld d, PHOTO_NIDORANF
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Nidoran♀ enterrant"
	line "une #ball"
	prompt
	db "@"
