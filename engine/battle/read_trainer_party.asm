ReadTrainer:

; don't change any moves in a link battle
	ld a, [wLinkState]
	and a
	ret nz

; set [wEnemyPartyCount] to 0, [wEnemyPartyMons] to FF
; XXX first is total enemy pokemon?
; XXX second is species of first pokemon?
	ld hl, wEnemyPartyCount
	xor a
	ld [hli], a
	dec a
	ld [hl], a


; get the pointer to trainer data for this class
	;ld a, [wCurOpponent]
	;sub $C9 ; convert value from pokemon to trainer
	ld a,[wTrainerClass] ; joenote - just get trainer class directly
	dec a
	add a
	ld hl, TrainerDataPointers
	ld c, a
	ld b, 0
	add hl, bc ; hl points to trainer class
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wTrainerNo]
	ld b, a
; At this point b contains the trainer number,
; and hl points to the trainer class.
; Our next task is to iterate through the trainers,
; decrementing b each time, until we get to the right one.
.outer
	dec b
	jr z, .IterateTrainer
.inner
	ld a, [hli]
	and a
	jr nz, .inner
	jr .outer

; if the first byte of trainer data is FF,
; - each pokemon has a specific level
;      (as opposed to the whole team being of the same level)
; - if [wLoneAttackNo] != 0, one pokemon on the team has a special move ;joenote - not applicable to the Yellow method
; else the first byte is the level of every pokemon on the team
.IterateTrainer
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joedebug - get a random 6 pkmn roster based on 1st party mon's level
	CheckEvent EVENT_RANDOM_TRAINER
	jr z, .not_rand_roster
	callba GetRandRoster
	ResetEvent EVENT_RANDOM_TRAINER
	jp z, .FinishUp
.not_rand_roster
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joedebug - get a random 3 pkmn roster based on 1st party mon's level
	CheckEvent EVENT_3_MONS_RANDOM_TRAINER
	jr z, .not_rand_roster3
	callba GetRandRoster3
	jp z, .FinishUp
.not_rand_roster3
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, [hli]
	cp $FF ; is the trainer special?
	jr z, .SpecialTrainer ; if so, check for special moves
	ld [wCurEnemyLVL], a
	
	push hl
	callba ScaleTrainer_level	;joenote - scale the level of the non-special trainer party if active
	pop hl
	
.LoopTrainerData
	ld a, [hli]
	and a ; have we reached the end of the trainer data?
	;jr z, .FinishUp
	jr z, .AddAdditionalMoveData	;joenote - converting to Yellow version method
	ld [wcf91], a ; write species somewhere (gives flexibility in calling the species)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;adding a custom function here
	push hl
	callba RandomizeRegularTrainerMons
	callba ScaleTrainer_evolution	;joenote - scale the evolution of the non-special trainer party if active
	pop hl
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, ENEMY_PARTY_DATA
	ld [wMonDataLocation], a
	push hl
	call AddPartyMon
	pop hl
	jr .LoopTrainerData
.SpecialTrainer
; if this code is being run:
; - each pokemon has a specific level
;      (as opposed to the whole team being of the same level)
; - if [wLoneAttackNo] != 0, one pokemon on the team has a special move ;joenote - not applicable to the Yellow method
	ld a, [hli]
	and a ; have we reached the end of the trainer data?
	;jr z, .AddLoneMove
	jr z, .AddAdditionalMoveData ;joenote - converting to Yellow version method
	ld [wCurEnemyLVL], a
	ld a, [hli]
	ld [wcf91], a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;adding a custom function here
	push hl
	; check if special trainer only because specific level
	ld a, [wTrainerClass]
	ld hl, RandomSpecialTrainers
	ld de, 1
	call IsInArray
	jr c, .randomizeSpecialTrainer
	; else 
	jp .next
.randomizeSpecialTrainer
	callba RandomizeRegularTrainerMons
	; fallthrough
.next
	callba ScaleTrainer
	pop hl
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, ENEMY_PARTY_DATA
	ld [wMonDataLocation], a
	push hl
	call AddPartyMon
	pop hl
	jr .SpecialTrainer

.AddAdditionalMoveData
; does the trainer have additional move data?
	ld a, [wTrainerClass]
	ld b, a
	ld a, [wTrainerNo]
	ld c, a
	ld hl, SpecialTrainerMoves
.loopAdditionalMoveData
	ld a, [hli]
	cp $ff
	jr z, .FinishUp
	cp b
	jr nz, .skipBlock
	ld a, [hli]
	cp c
	jr nz, .skipTriplets
	ld d, h
	ld e, l
.writeAdditionalMoveDataLoop
	ld a, [de]
	inc de
	and a
	jp z, .FinishUp
	dec a
	ld hl, wEnemyMon1Moves
	ld bc, wEnemyMon2 - wEnemyMon1
	call AddNTimes
	ld a, [de]
	inc de
	dec a
	ld c, a
	ld b, 0
	add hl,bc
	ld a, [de]
	inc de
	ld [hl], a
; clear the leftover PP byte when emptying a move slot,
; so a ghost PP value can't defeat "all moves out of PP" checks
	and a ; was the slot emptied?
	jr nz, .slotNotEmpty
	ld bc, wEnemyMon1PP - wEnemyMon1Moves
	add hl, bc
	xor a
	ld [hl], a
.slotNotEmpty
	jr .writeAdditionalMoveDataLoop
; skip entries as whole triplets so 0 moveids (empty slots)
; cannot desync the header scan
.skipBlock
	inc hl
.skipTriplets
	ld a, [hli]
	and a
	jr z, .loopAdditionalMoveData
	inc hl
	inc hl
	jr .skipTriplets
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	

.FinishUp

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - check for and load a mirror-match
	CheckAndResetEvent EVENT_LOAD_MIRROR_MATCH
	jr z, .end_mirror_match
	ld bc, wPartyDataEnd - wPartyDataStart
	ld hl, wPartyDataStart
	ld de, wEnemyPartyCount
	call CopyData
.end_mirror_match
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;joenote - prevent prize money from being capped at 9999
; clear wAmountMoneyWon addresses
	xor a
	ld [wTrainerBaseMoney - 1], a
	ld de, wAmountMoneyWon
	ld [de], a
	inc de
	ld [de], a
	inc de
	ld [de], a
	ld a, [wCurEnemyLVL]
	ld b, a
.LastLoop
; update wAmountMoneyWon addresses (money to win) based on enemy's level
	ld hl, wTrainerBaseMoney + 1
	ld c, 3 ; wAmountMoneyWon is a 3-byte number
	push bc
	predef AddBCDPredef
	pop bc
	inc de
	inc de
	inc de
	dec b
	jr nz, .LastLoop ; repeat wCurEnemyLVL times
	ret

RandomSpecialTrainers:
	db YOUNGSTER
	db BUG_CATCHER
	db HIKER
	db BIKER
	db FISHER
	db GAMBLER
	db COOLTRAINER_F
	db $ff ; terminator
