CeladonMansionRoofHouseScript:
	jp EnableAutoTextBoxDrawing

CeladonMansionRoofHouseTextPointers:
	dw CeladonMansionRoofHouseText1
	dw CeladonMansionRoofHouseText2
	dw CeladonMansionRoofHouseSign_Photo

CeladonMansionRoofHouseText1:
	TX_FAR _CeladonMansionRoofHouseText1
	db "@"

CeladonMansionRoofHouseText2:
	TX_ASM
	lb bc, EEVEE, 25
	call GivePokemon
	jr nc, .asm_24365
	ld a, HS_CELADON_MANSION_ROOF_HOUSE_GIFT
	ld [wMissableObjectIndex], a
	predef HideObject
.asm_24365
	jp TextScriptEnd

CeladonMansionRoofHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_EEVEE
	ld d, PHOTO_EEVEE
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Evoli et sa"
	line "Mimi-Queue"
	prompt
	db "@"
