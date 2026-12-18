HiddenVillageScript:
	jp EnableAutoTextBoxDrawing

HiddenVillageTextPointers:
	dw HiddenVillageText_Bulbasaur
	dw PickUpItemText
	dw PickUpItemText
	dw HiddenVillageSign


HiddenVillageText_Bulbasaur:
	TX_ASM
	ld hl, .bulbasaurText
	call PrintText
	ld a, BULBASAUR
	call DisplayPokedex
	jp TextScriptEnd

.bulbasaurText
	text "Bulbizarre: BUL!"
	line "BIZZZAAARRR!"

	para "Il n'a pas l'air"
	line "sauvage et semble"
	cont "protéger son"
	cont "territoire."
	prompt
	db "@"

HiddenVillageSign:
	TX_ASM
	ld hl, .signText
	call PrintText
	jp TextScriptEnd
.signText
	text "Village caché"
	line "NE PAS CAPTURER"
	cont "LES POKEMON"
	cont "BLESSES"
	done
	db "@"
