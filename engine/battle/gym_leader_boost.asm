; gives an enemy gym leader the stat boost granted by their own badge
; mirrors ApplyBadgeStatBoosts; bankF is full so this lives in bank 9
ApplyGymLeaderStatBoost:
	ld a, [wCurOpponent]
	cp OPP_ERIKA
	jr z, .erika
	cp OPP_KOGA
	jr z, .koga
	cp OPP_SABRINA
	jr z, .sabrina
	cp OPP_BLAINE
	jr z, .blaine
	cp OPP_GIOVANNI
	jr nz, .done
	ld hl, wEnemyMonAttack
	jr .boost
.erika
	ld hl, wEnemyMonDefense
	jr .boost
.koga
	ld hl, wEnemyMonSpeed
	jr .boost
.sabrina
	ld hl, wEnemyMonSpecialDefense
	jr .boost
.blaine
	ld hl, wEnemyMonSpecial
	jr .boost

; multiply the stat at hl by 1.125, cap at 999
; same math as ApplyBadgeStatBoosts.applyBoostToStat
.boost
	ld a, [hli]
	ld d, a
	ld e, [hl]
	srl d
	rr e
	srl d
	rr e
	srl d
	rr e
	ld a, [hl]
	add e
	ld [hld], a
	ld a, [hl]
	adc d
	ld [hli], a
	ld a, [hld]
	sub 999 % $100
	ld a, [hl]
	sbc 999 / $100
	ret c
	ld a, 999 / $100
	ld [hli], a
	ld a, 999 % $100
	ld [hld], a
.done
	ret
