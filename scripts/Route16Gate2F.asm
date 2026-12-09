Route16GateUpstairsScript:
	jp DisableAutoTextBoxDrawing

Route16GateUpstairsTextPointers:
	dw Route16GateUpstairsText1
	dw Route16GateUpstairsText2
	dw Route16GateUpstairsText_Place

Route16GateUpstairsText1:
	TX_ASM
	ld hl, Route16GateUpstairsText_49820
	call PrintText
	jp TextScriptEnd

Route16GateUpstairsText_49820:
	TX_FAR _Route16GateUpstairsText_49820
	db "@"

Route16GateUpstairsText2:
	TX_ASM
	ld hl, Route16GateUpstairsText_4982f
	call PrintText
	jp TextScriptEnd

Route16GateUpstairsText_4982f:
	TX_FAR _Route16GateUpstairsText_4982f
	db "@"

Route16GateUpstairsText_Place:
	TX_ASM
	ld hl, Route16GateUpstairsText_Binoculars
	ld b, SPRITE_FACING_UP

	call PrintTextIfFacing
	jp c, TextScriptEnd ; wrong direction: no interaction

	ld d, PLACE_CELADONCITY
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "On voit le Centre"
	line "Commercial!"
	prompt
	db "@"

Route16GateUpstairsText_Binoculars:
	TX_FAR _Route16GateUpstairsText_Binoculars
	db "@"
