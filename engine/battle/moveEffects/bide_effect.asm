BideEffect_:
	ld hl, wPlayerBattleStatus1
	ld de, wPlayerBideAccumulatedDamage
	ld bc, wPlayerNumAttacksLeft
	ld a, [H_WHOSETURN]
	and a
	jr z, .bideEffect
	ld hl, wEnemyBattleStatus1
	ld de, wEnemyBideAccumulatedDamage
	ld bc, wEnemyNumAttacksLeft
.bideEffect
	set STORING_ENERGY, [hl] ; mon is now using bide

	xor a
	ld [de], a
	inc de
	ld [de], a
	ld [wPlayerMoveEffect], a
	ld [wEnemyMoveEffect], a
	xor a
	inc a
	inc a
	ld [bc], a ; set Bide counter to 2

	; Bankswitch clobbers a, so pass the animation ID via memory
	ld a, [H_WHOSETURN]
	add XSTATITEM_ANIM
	ld [wAnimationID], a
	ld a, [H_WHOSETURN]
	and a
	ld a, $6
	jr z, .playAnim
	ld a, $3
.playAnim
	ld [wAnimationType], a
	jpab PlayBattleAnimationGotID
