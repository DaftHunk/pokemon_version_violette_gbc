HiddenVillageMelanieHouseScript:
	jp EnableAutoTextBoxDrawing

HiddenVillageMelanieHouseTextPointers:
	dw HiddenVillageMelanieHouseText_Melanie
	dw HiddenVillageMelanieHouseText_Staryu
	dw HiddenVillageMelanieHouseText_Oddish
	dw HiddenVillageMelanieHouseText_Paras
	dw HiddenVillageMelanieHouseSign_Photo

HiddenVillageMelanieHouseText_Melanie:
	TX_FAR _HiddenVillageMelanieHouseText_Melanie
	db "@"

HiddenVillageMelanieHouseText_Staryu:
	TX_FAR _HiddenVillageMelanieHouseText_Staryu
	TX_ASM
	ld a, STARYU
	call DisplayPokedex
	jp TextScriptEnd

HiddenVillageMelanieHouseText_Oddish:
	TX_FAR _HiddenVillageMelanieHouseText_Oddish
	TX_ASM
	ld a, ODDISH
	call DisplayPokedex
	jp TextScriptEnd

HiddenVillageMelanieHouseText_Paras:
	TX_FAR _HiddenVillageMelanieHouseText_Paras
	TX_ASM
	ld a, PARAS
	call DisplayPokedex
	jp TextScriptEnd

HiddenVillageMelanieHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_BULBASAUR
	ld d, PHOTO_BULBASAUR
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Le bon Bulbi à"
	line "sa mémère!"
	prompt
	db "@"
