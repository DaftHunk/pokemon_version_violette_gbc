PewterNidoranHouseScript:
	jp EnableAutoTextBoxDrawing

PewterNidoranHouseTextPointers:
	dw PewterNidoranHouseText1
	dw PewterNidoranHouseText2
	dw PewterNidoranHouseText3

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

PewterHouse1Text3:
	TX_FAR _PewterHouse1Text3
	db "@"
