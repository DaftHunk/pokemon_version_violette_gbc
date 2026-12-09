ViridianForestExitScript:
	jp EnableAutoTextBoxDrawing

ViridianForestExitTextPointers:
	dw ViridianForestExitText1
	dw ViridianForestExitText2
	dw ViridianForestExitSign_Place

ViridianForestExitText1:
	TX_FAR _ViridianForestExitText1
	db "@"

ViridianForestExitText2:
	TX_FAR _ViridianForestExitText2
	db "@"

ViridianForestExitSign_Place:
	TX_ASM
	ld d, PLACE_VIRIDIANFOREST
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Forêt de Jade"
	prompt
	db "@"
