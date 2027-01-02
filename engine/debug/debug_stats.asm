; Debug enemy stats display (debug ROM only).
; With EVENT_DEBUG_STATS set, shows the enemy mon's current stats and
; stat mods in a dialog at the end of each battle turn.

IF DEF(_DEBUG)

DebugShowEnemyStats:
; called by TurnEndTrampoline (home bank) at the end of each battle turn
	ld a, [wLinkState]
	cp LINK_STATE_BATTLING
	ret z ; never delay a link battle
	ld hl, DebugEnemyStatsText
	call PrintText
	ret

PrintModStage:
; a = stat mod (1-13, 7 = normal), bc = text cursor
; prints "-6".."+6" and advances the cursor by 2
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, ModStageChars
	add hl, de
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a
	inc bc
	ret

ModStageChars:
	db "-6-5-4-3-2-1 0+1+2+3+4+5+6"

; line 1: A999+2D999-1V999+0
; line 2: AS999+2DS999-1
DebugEnemyStatsText:
	text "A@"
	TX_NUM wEnemyMonAttack, 2, 3
	TX_ASM
	ld a, [wEnemyMonAttackMod]
	call PrintModStage
	ld hl, .contAtk
	ret
.contAtk
	text "D@"
	TX_NUM wEnemyMonDefense, 2, 3
	TX_ASM
	ld a, [wEnemyMonDefenseMod]
	call PrintModStage
	ld hl, .contDef
	ret
.contDef
	text "V@"
	TX_NUM wEnemyMonSpeed, 2, 3
	TX_ASM
	ld a, [wEnemyMonSpeedMod]
	call PrintModStage
	coord bc, 1, 16 ; line feed to the second text line
	ld hl, .contSpd
	ret
.contSpd
	text "AS@"
	TX_NUM wEnemyMonSpecial, 2, 3
	TX_ASM
	ld a, [wEnemyMonSpecialMod]
	call PrintModStage
	ld hl, .contSpc
	ret
.contSpc
	text "DS@"
	TX_NUM wEnemyMonSpecialDefense, 2, 3
	TX_ASM
	ld a, [wEnemyMonSpecialDefMod]
	call PrintModStage
	ld hl, .contSdf
	ret
.contSdf
	text_start
	prompt

ENDC
