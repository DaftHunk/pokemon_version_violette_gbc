SleepEffect_:
	ld de, wEnemyMonStatus
	ld bc, wEnemyBattleStatus2
	ld a, [H_WHOSETURN]
	and a
	jr z, .sleepEffect
	ld de, wBattleMonStatus
	ld bc, wPlayerBattleStatus2
.sleepEffect
	; can't sleep an opponent with substitute up
	push bc
	callab CheckTargetSubstitute
	pop bc
	jr nz, .didntAffect
	ld a, [de]
	and $7
	jr z, .notAlreadySleeping ; can't affect a mon that is already asleep
	ld hl, AlreadyAsleepText
	jp PrintText
.notAlreadySleeping
	ld a, [de]
	and a
	jr nz, .didntAffect ; can't affect a mon that is already statused
	push de
	push bc
	callab MoveHitTest ; apply accuracy tests
	pop bc
	pop de
	ld a, [wMoveMissed]
	and a
	jr nz, .didntAffect
	; check for sleep clause
	call HandleSlpFrzClause
	jr z, .clauseOK
	ld a, [H_WHOSETURN]
	and a
	ret z	;the clause helper already printed the message
	jr .didntAffect	;enemy move: keep the generic text
.clauseOK
	; recharge hyper beam if fallen asleep
	ld a, [bc]
	res NEEDS_TO_RECHARGE, a ; target no longer needs to recharge
	ld [bc], a
.setSleepCounter
; set target's sleep counter to a random number between 1 and 7
	callab BattleRandomInL
	ld a, l
	and $7
	cp $2
	jr c, .setSleepCounter
	ld [de], a
	callab PlayCurrentMoveAnimation2
	ld hl, FellAsleepText
	jp PrintText
.didntAffect
	jpab PrintDidntAffectText

FellAsleepText:
	TX_FAR _FellAsleepText
	db "@"

AlreadyAsleepText:
	TX_FAR _AlreadyAsleepText
	db "@"
