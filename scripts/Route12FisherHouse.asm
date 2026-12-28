Route12FisherHouseScript:
	jp EnableAutoTextBoxDrawing

Route12FisherHouseTextPointers:
	dw Route12FisherHouseText1

Route12FisherHouseText1:
	TX_ASM
	ld a, [wStatusFlags1]
	bit 5, a
	jr nz, .after

	ld hl, Route12FisherHouseText_Greeting
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .refused

	ld hl, Route12FisherHouseText_Agreed
	call PrintText

	;joenote - swap super and good rod locations
	lb bc, SUPER_ROD, 1
	call GiveItem

	ld hl, wStatusFlags1
	set 5, [hl]

	ld hl, Route12FisherHouseText_ReceivedRod
	call PrintText
	ld hl, Route12FisherHouseText_Received
	jr .endScript

.refused
	ld hl, Route12FisherHouseText_Refused
	jr .endScript
.after
	ld hl, Route12FisherHouseText_After
; fallthrough
.endScript
	call PrintText
	jp TextScriptEnd

Route12FisherHouseText_Greeting:
	TX_FAR _Route12FisherHouseText_Greeting
	db "@"

Route12FisherHouseText_Agreed:
	TX_FAR _Route12FisherHouseText_Agreed
	db "@"

Route12FisherHouseText_ReceivedRod:
	TX_FAR _Route12FisherHouseText_ReceivedRod
	TX_SFX_ITEM_1
	db "@"

Route12FisherHouseText_Received:
	TX_FAR _Route12FisherHouseText_Received
	db "@"

Route12FisherHouseText_Refused:
	TX_FAR _Route12FisherHouseText_Refused
	db "@"

Route12FisherHouseText_After:
	TX_FAR _Route12FisherHouseText_After
	db "@"
