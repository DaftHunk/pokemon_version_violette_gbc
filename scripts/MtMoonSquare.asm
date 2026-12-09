MtMoonSquareScript:
	jp EnableAutoTextBoxDrawing

MtMoonSquareTextPointers:
	dw MtMoonSquareText_Clefairy
	dw MtMoonSquareText_Clefairy
	dw PickUpItemText
	dw MtMoonSquareSign_Panel
	dw MtMoonSquareSign_Photo

MtMoonSquareText_Clefairy:
	TX_FAR _MtMoonSquareText_Clefairy
	TX_ASM
	ld a, CLEFAIRY
	call DisplayPokedex
	jp TextScriptEnd

MtMoonSquareSign_Panel:
	TX_FAR _MtMoonSquareSign_Panel
	db "@"

MtMoonSquareSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_MOON_STONE
	ld d, PHOTO_MOON_STONE
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Météorite pro-"
	line "venant de la Lune"
	prompt
	db "@"
