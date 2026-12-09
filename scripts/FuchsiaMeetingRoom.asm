FuchsiaMeetingRoomScript:
	call EnableAutoTextBoxDrawing
	ret

FuchsiaMeetingRoomTextPointers:
	dw FuchsiaMeetingRoomText1
	dw FuchsiaMeetingRoomText2
	dw FuchsiaMeetingRoomText3
	dw FuchsiaMeetingRoomSign_Photo
	dw FuchsiaMeetingRoomSign_Aquarium

FuchsiaMeetingRoomText1:
	TX_FAR _FuchsiaMeetingRoomText1
	db "@"

FuchsiaMeetingRoomText2:
	TX_FAR _FuchsiaMeetingRoomText2
	db "@"

FuchsiaMeetingRoomText3:
	TX_FAR _FuchsiaMeetingRoomText3
	db "@"

FuchsiaMeetingRoomSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_TAUROS
	ld d, PHOTO_TAUROS
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Le grand Tauros"
	line "fierté du Safari"
	prompt
	db "@"

FuchsiaMeetingRoomSign_Aquarium:
	TX_FAR _FuchsiaMeetingRoomSign_Aquarium
	db "@"
