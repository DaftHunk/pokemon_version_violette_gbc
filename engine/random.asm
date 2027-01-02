Random_::
; Generate a random 16-bit value.
;	ld a, [rDIV]
;	ld b, a
;	ld a, [hRandomAdd]
;	adc b
;	ld [hRandomAdd], a
;	ld a, [rDIV]
;	ld b, a
;	ld a, [hRandomSub]
;	sbc b
;	ld [hRandomSub], a
;	ret

;joenote - implementing Patrik Rak's Xor-Shift random number generator
;Found at https://gist.github.com/raxoft/2275716fea577b48f7f0
;Patrik Rak released this code into public domain.

; 8-bit Xor-Shift random number generator.
; Created by Patrik Rak in 2008 and revised in 2011/2012.
; See http://www.worldofspectrum.org/forums/showthread.php?t=23070

;Note about the hram locations and how they hold random values:
;hRandomAdd = x[n]
;hRandomLast = x[n-1]
;hRandomSub = x[n-2]
;hRandomLast+1 = x[n-3]
;This gives up to 4 random values to pick from so long as this function as been called at least 4 times.

	;load Seed[n] into bc
	ld hl, hRandomAdd + 1
	ld a, [hld]
	ld b, a
	ld a, [hl]
	ld c, a
	;load Seed[n-1] into de
	ld hl, hRandomLast + 1
	ld a, [hld]
	ld d, a
	ld a, [hli]
	ld e, a
	;Seed[n-1] = Seed[n] 
	ld a, b
	ld [hld], a
	ld a, c
	ld [hl], a
	
	ld  a,c         
    add a,a
    add a,a
    add a,a
    xor c
    ld  c,a
    ld  a,d         
    add a,a
    xor d
    ld  b,a
    rra             
    xor b
    xor c
    ld  b,e         
    ld  c,a    
	
	ld hl, hRandomAdd + 1
	ld a, b
	ld [hld], a
	ld a, c
	ld [hl], a
 	ret


;joenote - rolls 1d16-1	twice and keeps the higher result for each of the four DV values
;if boss music is playing, the minimum DVs are 8
_Random_BiasDV::
	
	call Random
	ld b, a
	and $F0
	ld h, a
	ld a, b
	and $0F
	ld l, a
	
	call Random
	ld b, a
	and $F0
	ld d, a
	ld a, b
	and $0F
	ld e, a
	
	call Random
	ld b, a
	and $F0
	cp h
	jr c, .next1
	ld h, a
.next1
	ld a, b
	and $0F
	cp l
	jr c, .next2
	ld l, a
.next2
	
	call Random
	ld b, a
	and $F0
	cp d
	jr c, .next3
	ld d, a
.next3
	ld a, b
	and $0F
	cp e
	jr c, .next4
	ld e, a
.next4
	
	ld a, h
	or l
	ld b, a
	
	ld a, d
	or e
	ld d, a
	ld e, b
	
;minimum DV floor for boss trainers, based on a whitelist of wCurOpponent values
;edit BossDVTrainerTable below to change which battles get the floor
	ld a, [wCurOpponent]
	ld b, a
	ld hl, BossDVTrainerTable
.tableLoop
	ld a, [hli]
	and a ; 0 terminates the table
	ret z
	cp b
	jr nz, .tableLoop
.isboss
	ld a, d
	or $98
	ld d, a
	ld a, e
	or $88
	ld e, a
	ret

;holds wCurOpponent values, any constant works (e.g. MISSINGNO for the Route20 battle)
BossDVTrainerTable:
;gym leaders
	db OPP_BROCK
	db OPP_MISTY
	db OPP_LT_SURGE
	db OPP_ERIKA
	db OPP_KOGA
	db OPP_BLAINE
	db OPP_SABRINA
	db OPP_GIOVANNI
;elite four + champion
	db OPP_LORELEI
	db OPP_BRUNO
	db OPP_AGATHA
	db OPP_LANCE
	db OPP_RIVAL3
;other bosses, previously detected via battle music
	db OPP_RIVAL2
	db OPP_PROF_OAK
	db OPP_MFUJI
	db OPP_SACHA
	db OPP_KOICHI
	db OPP_CHIEF
	db MISSINGNO
	db 0 ; terminator

_Random_DV::	;generates four 0 to 15 DVs in DE, and rerolls 1 time for each DV below the value placed in L
	ld l, 0
	
	ld a, [wGameplayOptions]	;load game options
	bit BIT_GAMEPLAY_HARDMODE, a			;check for hard mode
	jr z, .begin	;if in hard mode, bias the DV upwards a little bit
	ld l, 4
	
.begin
	call Random
	ld d, a
	call Random
	ld e, a
	
	ld a, l
	and a
	ret z
	
	ld bc, $FFFF
	
	;check atk dv
	ld a, d
	swap a
	and $F
	cp l
	jr nc, .atkdone
	ld a, $0F
	and b
	ld b, a
.atkdone
	
	;check def dv
	ld a, d
	and $F
	cp l
	jr nc, .defdone
	ld a, $F0
	and b
	ld b, a
.defdone

	;check spd dv
	ld a, e
	swap a
	and $F
	cp l
	jr nc, .spddone
	ld a, $0F
	and c
	ld c, a
.spddone
	
	;check spe dv
	ld a, e
	and $F
	cp l
	jr nc, .spedone
	ld a, $F0
	and c
	ld c, a
.spedone

	;mask out DVs less than L
	ld a, d
	and b
	ld d, a
	ld a, e
	and c
	ld e, a
	
	;invert the mask
	ld a, b
	xor $FF
	ld b, a
	ld a, c
	xor $FF
	ld c, a
	
	;Get replacement DVs
	call Random
	and b
	or d
	ld d, a
	call Random
	and c
	or e
	ld e, a
	
	ret

	
RNG_Correction::
	ld hl, wSavedRngSeed
	ld d, 4
.seedloop
	ld a, [hli]
	ld b, a
	push bc
	dec d
	jr nz, .seedloop
	ld d, 4
	xor a
.seedloop2
	pop bc
	or b
	dec d
	jr nz, .seedloop2
	cp $01
	ret nz
	
	ld hl, wSavedRngSeed
	
	ld a, [rDIV]
	ld b, a
	ld a, [hl]
	adc b
	call z, .inc_a
	ld [hRandomAdd], a
	ld [hli], a
	
	ld a, [rDIV]
	ld b, a
	ld a, [hl]
	sbc b
	call z, .inc_a
	ld [hRandomSub], a
	ld [hli], a

	ld a, [rDIV]
	ld b, a
	ld a, [hRandomAdd]
	adc b
	call z, .inc_a
	ld [hRandomLast], a
	ld [hli], a

	ld a, [rDIV]
	ld b, a
	ld a, [hRandomSub]
	sbc b
	call z, .inc_a
	ld [hRandomLast+1], a
	ld [hli], a
	ret	
.inc_a
	inc a
	ret
	
	
	
	
	
	