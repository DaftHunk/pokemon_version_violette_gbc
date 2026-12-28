FuchsiaFisherHouseScript:
	jp EnableAutoTextBoxDrawing

FuchsiaFisherHouseTextPointers:
	dw FuchsiaFisherHouseText1

FuchsiaFisherHouseText1:
	TX_ASM
	ld a, [wStatusFlags1]
	bit 5, a
	jr nz, .after

	ld hl, FuchsiaFisherHouseText_Greeting
	call PrintText

	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .refused

	ld hl, FuchsiaFisherHouseText_Agreed
	call PrintText

	;joenote - swap super and good rod locations
	lb bc, SUPER_ROD, 1
	call GiveItem

	ld hl, wStatusFlags1
	set 5, [hl]

	ld hl, FuchsiaFisherHouseText_ReceivedRod
	call PrintText
	ld hl, FuchsiaFisherHouseText_RodHotkey
	jr .talk

.refused
	ld hl, FuchsiaFisherHouseText_Refused
	jr .talk

.after
	ld hl, FuchsiaFisherHouseText_AfterRod
; fallthrough
.talk
	call PrintText
	jp TextScriptEnd

FuchsiaFisherHouseText_Greeting:
	TX_FAR _FuchsiaFisherHouseText_Greeting
	db "@"

FuchsiaFisherHouseText_Agreed:
	TX_FAR _FuchsiaFisherHouseText_Agreed
	db "@"

FuchsiaFisherHouseText_ReceivedRod:
	TX_FAR _FuchsiaFisherHouseText_ReceivedRod
	TX_SFX_ITEM_1
	db "@"

FuchsiaFisherHouseText_RodHotkey:
	TX_FAR _FuchsiaFisherHouseText_RodHotkey
	db "@"

FuchsiaFisherHouseText_Refused:
	TX_FAR _FuchsiaFisherHouseText_Refused
	db "@"

FuchsiaFisherHouseText_AfterRod:
	TX_FAR _FuchsiaFisherHouseText_AfterRod
	db "@"
