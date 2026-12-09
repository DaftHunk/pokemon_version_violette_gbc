Route18GateUpstairsScript:
	jp DisableAutoTextBoxDrawing

Route18GateUpstairsTextPointers:
	dw Route18GateUpstairsText1
	dw Route18GateUpstairsText_Place

Route18GateUpstairsText1:
	TX_ASM
	ld a, $5
	ld [wWhichTrade], a
	predef DoInGameTradeDialogue
	jp TextScriptEnd

Route18GateUpstairsText_Place:
	TX_ASM
	ld hl, Route18GateUpstairsText_Binoculars
	ld b, SPRITE_FACING_UP

	call PrintTextIfFacing
	jp c, TextScriptEnd ; wrong direction: no interaction

	ld d, PLACE_PALLETTOWN
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Bourg Palette est"
	line "visible d'ici,"
	cont "vous voyez même"
	cont "votre maison!"
	prompt
	db "@"

Route18GateUpstairsText_Binoculars:
	TX_FAR _Route18GateUpstairsText_Binoculars
	db "@"

	