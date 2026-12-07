ViridianNicknameHouseScript:
	jp EnableAutoTextBoxDrawing

ViridianNicknameHouseTextPointers:
	dw ViridianNicknameHouseText1
	dw ViridianNicknameHouseText2
	dw ViridianNicknameHouseText3
	dw ViridianNicknameHouseText4

ViridianNicknameHouseText1:
	TX_FAR _ViridianNicknameHouseText1
	db "@"

ViridianNicknameHouseText2:
	TX_FAR _ViridianNicknameHouseText2
	db "@"

ViridianNicknameHouseText3:
	TX_ASM
	ld hl, ViridianNicknameHouseText_1d5b1
	call PrintText
	ld a, SPEAROW
	call DisplayPokedex
	jp TextScriptEnd

ViridianNicknameHouseText_1d5b1:
	TX_FAR _ViridianNicknameHouseText_1d5b1
	db "@"

ViridianNicknameHouseText4:
	TX_FAR _ViridianNicknameHouseText4
	db "@"

ViridianHouseText4:
	TX_FAR _ViridianHouseText4
	db "@"
