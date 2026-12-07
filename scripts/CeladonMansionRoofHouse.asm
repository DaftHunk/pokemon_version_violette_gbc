CeladonMansionRoofHouseScript:
	jp EnableAutoTextBoxDrawing

CeladonMansionRoofHouseTextPointers:
	dw CeladonMansionRoofHouseText1
	dw CeladonMansionRoofHouseText2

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
