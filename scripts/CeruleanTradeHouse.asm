CeruleanTradeHouseScript:
	jp EnableAutoTextBoxDrawing

CeruleanTradeHouseTextPointers:
	dw CeruleanTradeHouseText1
	dw CeruleanTradeHouseText2

CeruleanTradeHouseText1:
	TX_FAR _CeruleanTradeHouseText1
	db "@"

CeruleanTradeHouseText2:
	TX_ASM
	ld a, $6
	ld [wWhichTrade], a
	predef DoInGameTradeDialogue
	jp TextScriptEnd
