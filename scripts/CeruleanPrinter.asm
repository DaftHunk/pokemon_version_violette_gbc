CeruleanPrinterScript:
	jp EnableAutoTextBoxDrawing

CeruleanPrinterTextPointers:
	dw CeruleanPrinterText
	dw CeruleanPrinterText_Printer
	dw CeruleanPrinterSign_Poster
	dw CeruleanPrinterSign_TCG
	dw CeruleanPrinterSign_TCG2
	dw CeruleanPrinterSign_TCG3
	dw CeruleanPrinterSign_Sheves

CeruleanPrinterText:
	TX_FAR _CeruleanPrinterText
	db "@"

CeruleanPrinterText_Printer:
	TX_ASM
	;display the PC-style power-on text, then open the printer menu
	ld hl, .turnedOnPrinterText
	call PrintText
	; open the GB Printer menu, then redraw the map view
	xor a
	ld [wUpdateSpritesEnabled], a
	callba OpenPrinterMenu
	callba ReloadMapAfterPrinter
	ld a, $1
	ld [wUpdateSpritesEnabled], a
	;the menu is the whole interaction: close the dialogue box right
	;away instead of waiting for one more button press (mirrors the
	;NON branch above)
	ld a, 1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	jp TextScriptEnd

;shown above the printer menu, like the "allume le PC" texts
.turnedOnPrinterText
	text "<PLAYER> allume"
	line "l'imprimante."
	prompt
	db "@"

CeruleanPrinterSign_Poster:
	TX_FAR _CeruleanPrinterSign_Poster
	db "@"

CeruleanPrinterSign_Sheves:
	TX_FAR _CeruleanPrinterSign_Sheves
	db "@"

CeruleanPrinterSign_TCG:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + TCG_CARD_SURFING_PIKACHU_LV13
	ld d, TCG_CARD_SURFING_PIKACHU_LV13
	callba DisplayTCGCard
	ld hl, .caption
	call PrintText
	callba RestoreAfterTCGCard
	jp TextScriptEnd
.caption
	text "Pikachu Surf!"
	line "Carte TCG no 1"
	prompt
	db "@"

CeruleanPrinterSign_TCG2:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + TCG_CARD_HITMONLEE_LV30
	ld d, TCG_CARD_HITMONLEE_LV30
	callba DisplayTCGCard
	ld hl, .caption
	call PrintText
	callba RestoreAfterTCGCard
	jp TextScriptEnd
.caption
	text "Pikachu Surf!"
	line "Carte TCG no 1"

	para "Test1"
	line "Test2"
	cont "Test3"
	prompt
	db "@"

CeruleanPrinterSign_TCG3:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + TCG_CARD_ARTICUNO_LV34
	ld d, TCG_CARD_ARTICUNO_LV34
	callba DisplayTCGCard
	ld hl, .caption
	call PrintText
	callba RestoreAfterTCGCard
	jp TextScriptEnd
.caption
	text "Pikachu Surf!"
	line "Carte TCG no 1"

	para "Test1"
	line "Test2"
	cont "Test3"
	prompt
	db "@"
