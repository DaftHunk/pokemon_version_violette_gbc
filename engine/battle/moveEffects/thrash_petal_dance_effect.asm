ThrashPetalDanceEffect_:
	ld hl, wPlayerBattleStatus1
	ld de, wPlayerNumAttacksLeft
	ld a, [H_WHOSETURN]
	and a
	jr z, .thrashPetalDanceEffect
	ld hl, wEnemyBattleStatus1
	ld de, wEnemyNumAttacksLeft
.thrashPetalDanceEffect
	set THRASHING_ABOUT, [hl] ; mon is now using thrash/petal dance
	callab BattleRandomInL
	ld a, l
	and $1
	inc a
	inc a
	ld [de], a ; set thrash/petal dance counter to 2 or 3 at random

	; Bankswitch clobbers a, so pass the animation ID via memory
	ld a, [H_WHOSETURN]
	add ANIM_B0
	ld [wAnimationID], a
	ld a, [H_WHOSETURN]
	and a
	ld a, $6
	jr z, .playAnim
	ld a, $3
.playAnim
	ld [wAnimationType], a
	jpab PlayBattleAnimationGotID
