VermilionPidgeyHouseScript:
	call EnableAutoTextBoxDrawing
	ret

VermilionPidgeyHouseTextPointers:
	dw VermilionPidgeyHouseText1
	dw VermilionPidgeyHouseText2
	dw VermilionPidgeyHouseText3
	dw VermilionPidgeyHouseSign_Photo

VermilionPidgeyHouseText1:
	TX_FAR _VermilionPidgeyHouseText1
	db "@"

VermilionPidgeyHouseText2:
	TX_FAR _VermilionPidgeyHouseText2
	TX_ASM
	ld a, PIDGEY
	call DisplayPokedex
	jp TextScriptEnd

VermilionPidgeyHouseText3:
	TX_FAR _VermilionPidgeyHouseText3
	db "@"

VermilionPidgeyHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_PIDGEY
	ld d, PHOTO_PIDGEY
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Roucoul délivrant"
	line "une lettre"
	prompt
	db "@"
