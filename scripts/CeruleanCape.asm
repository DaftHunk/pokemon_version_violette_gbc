CeruleanCapeScript:
	call CeruleanCapeScriptLoad
	call EnableAutoTextBoxDrawing
	ld hl, CeruleanCapeTrainerHeader0
	ld de, CeruleanCapeScriptPointers
	ld a, [wCeruleanCapeCurScript]
	call ExecuteCurMapScriptInTable
	ld [wCeruleanCapeCurScript], a
	ret

; moved from Route 25: Bill's house is on the cape now
CeruleanCapeScriptLoad:
	ld hl, wCurrentMapScriptFlags
	bit BIT_CUR_MAP_LOADED_2, [hl]
	res BIT_CUR_MAP_LOADED_2, [hl]
	ret z
	CheckEventHL EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING
	ret nz
	CheckEventReuseHL EVENT_MET_BILL_2
	jr nz, .asm_515ff
	ResetEventReuseHL EVENT_BILL_SAID_USE_CELL_SEPARATOR
	ld a, HS_BILL_POKEMON
	ld [wMissableObjectIndex], a
	predef_jump ShowObject
.asm_515ff
	CheckEventAfterBranchReuseHL EVENT_GOT_SS_TICKET, EVENT_MET_BILL_2
	ret z
	SetEventReuseHL EVENT_LEFT_BILLS_HOUSE_AFTER_HELPING
	ld a, HS_NUGGET_BRIDGE_GUY
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_BILL_1
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_BILL_2
	ld [wMissableObjectIndex], a
	predef_jump ShowObject

CeruleanCapeScriptPointers:
	dw CheckFightingMapTrainers
	dw DisplayEnemyTrainerTextAndStartBattle
	dw EndTrainerBattle

CeruleanCapeTextPointers:
	dw CeruleanCapeText_Trainer0
	dw CeruleanCapeText_Misty
	dw CeruleanCapeText_Alone
	dw PickUpItemText
	dw CeruleanCapeSign_Bill
	dw CeruleanCapeSign_Cape

CeruleanCapeTrainerHeader0:
	dbEventFlagBit EVENT_BEAT_CERULEAN_CAPE_TRAINER_0
	db ($4 << 4) ; trainer's view range
	dwEventFlagAddress EVENT_BEAT_CERULEAN_CAPE_TRAINER_0
	dw CeruleanCapeBattleText1 ; TextBeforeBattle
	dw CeruleanCapeAfterBattleText1 ; TextAfterBattle
	dw CeruleanCapeEndBattleText1 ; TextEndBattle
	dw CeruleanCapeEndBattleText1 ; TextEndBattle

	db $ff

CeruleanCapeText_Trainer0:
	TX_ASM
	ld hl, CeruleanCapeTrainerHeader0
	call TalkToTrainer
	jp TextScriptEnd

CeruleanCapeBattleText1:
	TX_FAR _CeruleanCapeBattleText1
	db "@"

CeruleanCapeEndBattleText1:
	TX_FAR _CeruleanCapeEndBattleText1
	db "@"

; Lass 9 asks for a Clefairy and hands out a Moon Stone (moved from Route 25)
CeruleanCapeAfterBattleText1:
	TX_ASM
	ld hl,CeruleanCapeAskMonText
	; Check if already done
	CheckEvent EVENT_CERULEAN_CAPE_SHOWED_CLEFAIRY
	jr nz, .endScript
	; Check if not right mon in first position
	ld a, [wPartyMon1Species]
	cp CLEFAIRY
	jr nz, .endScript
	; Else show your mon
	ld hl, CeruleanCapeShowedMonText
	call PrintText
	; Give reward
	lb bc, MOON_STONE, 1
	call GiveItem
	jr nc, .noSpace
	; If reward given
	SetEvent EVENT_CERULEAN_CAPE_SHOWED_CLEFAIRY
	ld hl, CeruleanCapeFoundItemText
	; fallthrough
.endScript
	call PrintText
	jp TextScriptEnd
.noSpace
	callba BagPrintFullText ; names the full compartment
	jp TextScriptEnd

CeruleanCapeAskMonText:
	TX_FAR _CeruleanCapeAfterBattleText1
	db "@"

CeruleanCapeShowedMonText:
	TX_FAR _CeruleanCapeShowedMonText
	db "@"

CeruleanCapeFoundItemText:
	TX_FAR _FoundItemText
	TX_SFX_ITEM_1
	db "@"

CeruleanCapeText_Misty:
	TX_FAR _CeruleanCapeText_Misty
	db "@"

CeruleanCapeText_Alone:
	TX_FAR _CeruleanCapeText_Alone
	db "@"

CeruleanCapeSign_Bill:
	TX_FAR _CeruleanCapeSign_Bill
	db "@"

CeruleanCapeSign_Cape:
	TX_FAR _CeruleanCapeSign_Cape
	db "@"
