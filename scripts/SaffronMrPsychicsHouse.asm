SaffronMrPsyHouseScript:
	jp EnableAutoTextBoxDrawing

SaffronMrPsyHouseTextPointers:
	dw SaffronMrPsyHouseText1

SaffronMrPsyHouseText1:
	TX_ASM
	CheckEvent EVENT_GOT_HM07
	jr nz, .hmRecieved

	ld hl, HM07PreReceiveText
	call PrintText
	lb bc, HM07_TELEPORT, 1
	call GiveItem

	ld hl, ReceivedHM07Text
	call PrintText
	SetEvent EVENT_GOT_HM07
	jr .endScript

.hmRecieved
	ld hl, HM07ExplanationText
	call PrintText
.endScript
	jp TextScriptEnd

HM07PreReceiveText:
	TX_FAR _HM07PreReceiveText
	db "@"

ReceivedHM07Text:
	TX_FAR _ReceivedHM07Text
	TX_SFX_ITEM_1
	db "@"

HM07ExplanationText:
	TX_FAR _HM07ExplanationText
	db "@"

