ViridianNicknameHouseScript:
	jp EnableAutoTextBoxDrawing

ViridianNicknameHouseTextPointers:
	dw ViridianNicknameHouseText1
	dw ViridianNicknameHouseText2
	dw ViridianNicknameHouseText3
	dw ViridianNicknameHouseText4
	dw ViridianNicknameHouseSign_Photo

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

ViridianNicknameHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_SPEAROW
	ld d, PHOTO_SPEAROW
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Piafabec fondant"
	line "sur sa proie"
	prompt
	db "@"
