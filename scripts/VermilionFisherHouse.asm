VermilionFisherHouseScript:
	jp EnableAutoTextBoxDrawing

VermilionFisherHouseTextPointers:
	dw VermilionFisherHouseText1

VermilionFisherHouseText1:
	TX_ASM
	ld a, [wStatusFlags1]
	bit 4, a
	jr nz, .after
	ld hl, VermilionFisherHouseText_Greeting
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .refused

	ld hl, VermilionFisherHouseText_Agreed
	call PrintText

	lb bc, GOOD_ROD, 1
	call GiveItem

	ld hl, wStatusFlags1
	set 4, [hl]

	ld hl, VermilionFisherHouseText_ReceivedRod
	call PrintText
	ld hl, VermilionFisherHouseText_Received
	jr .endScript

.refused
	ld hl, VermilionFisherHouseText_Refused
	jr .endScript
.after
	ld hl, VermilionFisherHouseText_After
; fallthrough
.endScript
	call PrintText
	jp TextScriptEnd

VermilionFisherHouseText_Greeting:
	TX_FAR _VermilionFisherHouseText_Greeting
	db "@"

VermilionFisherHouseText_Agreed:
	TX_FAR _VermilionFisherHouseText_Agreed
	db "@"

VermilionFisherHouseText_ReceivedRod:
	TX_FAR _VermilionFisherHouseText_ReceivedRod
	TX_SFX_ITEM_1
	db "@"

VermilionFisherHouseText_Received:
	TX_FAR _VermilionFisherHouseText_Received
	db "@"

VermilionFisherHouseText_Refused:
	TX_FAR _VermilionFisherHouseText_Refused
	db "@"

VermilionFisherHouseText_After:
	TX_FAR _VermilionFisherHouseText_After
	db "@"
