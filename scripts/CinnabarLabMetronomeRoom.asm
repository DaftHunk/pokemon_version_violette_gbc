CinnabarLabMetronomeRoomScript:
	jp EnableAutoTextBoxDrawing

CinnabarLabMetronomeRoomTextPointers:
	dw CinnabarLabMetronomeRoomText1
	dw CinnabarLabMetronomeRoomText2
	dw CinnabarLabMetronomeRoomText3
	dw CinnabarLabMetronomeRoomText4
	dw CinnabarLabMetronomeRoomText5

CinnabarLabMetronomeRoomText1:
	TX_ASM
	CheckEvent EVENT_GOT_TM35
	jr nz, .asm_e551a
	ld hl, TM35PreReceiveText
	call PrintText
	lb bc, TM35_METRONOME, 1
	call GiveItem
	jr nc, .BagFull
	ld hl, ReceivedTM35Text
	call PrintText
	SetEvent EVENT_GOT_TM35
	jr .asm_eb896
.BagFull
	ld hl, TM35NoRoomText
	call PrintText
	jr .asm_eb896
.asm_e551a
	ld hl, TM35ExplanationText
	call PrintText
.asm_eb896
	jp TextScriptEnd

TM35PreReceiveText:
	TX_FAR _TM35PreReceiveText
	db "@"

ReceivedTM35Text:
	TX_FAR _ReceivedTM35Text
	TX_SFX_ITEM_1
	db "@"

TM35ExplanationText:
	TX_FAR _TM35ExplanationText
	db "@"

TM35NoRoomText:
	TX_FAR _TM35NoRoomText
	db "@"

CinnabarLabMetronomeRoomText2:
	TX_FAR _CinnabarLabMetronomeRoomText2
	db "@"

CinnabarLabMetronomeRoomText4:
CinnabarLabMetronomeRoomText3:
	TX_FAR _CinnabarLabMetronomeRoomText3
	db "@"

CinnabarLabMetronomeRoomText5:
	TX_FAR _CinnabarLabMetronomeRoomText5
	db "@"
