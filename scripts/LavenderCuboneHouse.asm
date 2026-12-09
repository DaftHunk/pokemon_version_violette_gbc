LavenderCuboneHouseScript:
	call EnableAutoTextBoxDrawing
	ret

LavenderCuboneHouseTextPointers:
	dw LavenderCuboneHouseText1
	dw LavenderCuboneHouseText2
	dw LavenderCuboneHouseSign_Photo

LavenderCuboneHouseText1:
	TX_FAR _LavenderCuboneHouseText1
	TX_ASM
	ld a, CUBONE
	call DisplayPokedex
	jp TextScriptEnd

LavenderCuboneHouseText2:
	TX_ASM
	CheckEvent EVENT_RESCUED_MR_FUJI
	jr nz, .asm_65711
	ld hl, LavenderCuboneHouseText_1d9dc
	call PrintText
	jr .asm_64be1
.asm_65711
	ld hl, LavenderCuboneHouseText_1d9e1
	call PrintText
.asm_64be1
	jp TextScriptEnd

LavenderCuboneHouseText_1d9dc:
	TX_FAR _LavenderCuboneHouseText_1d9dc
	db "@"

LavenderCuboneHouseText_1d9e1:
	TX_FAR _LavenderCuboneHouseText_1d9e1
	db "@"

LavenderCuboneHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_CUBONE
	ld d, PHOTO_CUBONE
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Osselait"
	line "mélancolique?"
	prompt
	db "@"
