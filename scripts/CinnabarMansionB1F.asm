CinnabarMansionB1FScript:
	call CinnabarMansionB1FScript_523cf
	call EnableAutoTextBoxDrawing
	ld hl, CinnabarMansionB1FTrainerHeader0
	ld de, CinnabarMansionB1FScriptPointers
	ld a, [wCinnabarMansionB1FCurScript]
	call ExecuteCurMapScriptInTable
	ld [wCinnabarMansionB1FCurScript], a
	ret

CinnabarMansionB1FScript_523cf:
	ld hl, wCurrentMapScriptFlags
	bit BIT_CUR_MAP_LOADED_1, [hl]
	res BIT_CUR_MAP_LOADED_1, [hl]
	ret z
	CheckEvent EVENT_MANSION_SWITCH_ON
	jr nz, .asm_523ff
	ld a, $e
	ld bc, $80d
	call Mansion2FScript_5202f
	ld a, $e
	ld bc, $b06
	call Mansion2FScript_5202f
	ld a, $5f
	ld bc, $304
	call Mansion2FScript_5202f
	ld a, $54
	ld bc, $808
	call Mansion2FScript_5202f
	ret
.asm_523ff
	ld a, $2d
	ld bc, $80d
	call Mansion2FScript_5202f
	ld a, $5f
	ld bc, $b06
	call Mansion2FScript_5202f
	ld a, $e
	ld bc, $304
	call Mansion2FScript_5202f
	ld a, $e
	ld bc, $808
	call Mansion2FScript_5202f
	ret

CinnabarMansionB1FScript_Switches:
	ld a, [wSpriteStateData1 + 9]
	cp SPRITE_FACING_UP
	ret nz
	xor a
	ld [hJoyHeld], a
	ld a, $d
	ld [hSpriteIndexOrTextID], a
	jp DisplayTextID

CinnabarMansionB1FScriptPointers:
	dw CheckFightingMapTrainers
	dw DisplayEnemyTrainerTextAndStartBattle
	dw EndTrainerBattle

CinnabarMansionB1FTextPointers:
	dw CinnabarMansionB1FText1
	dw CinnabarMansionB1FText2
	dw PickUpItemText
	dw PickUpItemText
	dw PickUpItemText
	dw PickUpItemText
	dw CinnabarMansionB1FText_Diary1
	dw PickUpItemText
	dw PickUpItemText
	dw CinnabarMansionB1FText_Diary2
	dw CinnabarMansionB1FText_Diary3
	dw CinnabarMansionB1FSign_PC
	dw CinnabarMansionText_Switch

CinnabarMansionB1FTrainerHeader0:
	dbEventFlagBit EVENT_BEAT_CINNABAR_MANSION_B1F_TRAINER_0
	db ($0 << 4) ; trainer's view range
	dwEventFlagAddress EVENT_BEAT_CINNABAR_MANSION_B1F_TRAINER_0
	dw CinnabarMansionB1FBattleText1 ; TextBeforeBattle
	dw CinnabarMansionB1FAfterBattleText1 ; TextAfterBattle
	dw CinnabarMansionB1FEndBattleText1 ; TextEndBattle
	dw CinnabarMansionB1FEndBattleText1 ; TextEndBattle

CinnabarMansionB1FTrainerHeader1:
	dbEventFlagBit EVENT_BEAT_CINNABAR_MANSION_B1F_TRAINER_1
	db ($3 << 4) ; trainer's view range
	dwEventFlagAddress EVENT_BEAT_CINNABAR_MANSION_B1F_TRAINER_1
	dw CinnabarMansionB1FBattleText2 ; TextBeforeBattle
	dw CinnabarMansionB1FAfterBattleText2 ; TextAfterBattle
	dw CinnabarMansionB1FEndBattleText2 ; TextEndBattle
	dw CinnabarMansionB1FEndBattleText2 ; TextEndBattle

	db $ff

CinnabarMansionB1FText1:
	TX_ASM
	ld hl, CinnabarMansionB1FTrainerHeader0
	call TalkToTrainer
	jp TextScriptEnd

CinnabarMansionB1FText2:
	TX_ASM
	ld hl, CinnabarMansionB1FTrainerHeader1
	call TalkToTrainer
	jp TextScriptEnd

CinnabarMansionB1FBattleText1:
	TX_FAR _CinnabarMansionB1FBattleText1
	db "@"

CinnabarMansionB1FEndBattleText1:
	TX_FAR _CinnabarMansionB1FEndBattleText1
	db "@"

CinnabarMansionB1FAfterBattleText1:
	TX_FAR _CinnabarMansionB1FAfterBattleText1
	db "@"

CinnabarMansionB1FBattleText2:
	TX_FAR _CinnabarMansionB1FBattleText2
	db "@"

CinnabarMansionB1FEndBattleText2:
	TX_FAR _CinnabarMansionB1FEndBattleText2
	db "@"

CinnabarMansionB1FAfterBattleText2:
	TX_FAR _CinnabarMansionB1FAfterBattleText2
	db "@"

CinnabarMansionB1FText_Diary1:
	TX_FAR _CinnabarMansionB1FText_Diary1
	db "@"

CinnabarMansionB1FText_Diary2:
	TX_FAR _CinnabarMansionB1FText_Diary2
	db "@"

CinnabarMansionB1FText_Diary3:
	TX_FAR _CinnabarMansionB1FText_Diary3
	db "@"

CinnabarMansionB1FSign_PC:
	TX_FAR _CinnabarMansionB1FSign_PC
	db "@"
