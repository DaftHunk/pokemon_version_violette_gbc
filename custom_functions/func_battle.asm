;joenote - custom functions to handle move priority. Sets zero flag if priority lowered/raised.
CheckLowerPlayerPriority:	
	ld a, [wPlayerSelectedMove]
	ld hl, wPlayerBattleStatus3
	jr LowPriorityMoves
CheckLowerEnemyPriority:
	ld a, [wEnemySelectedMove]
	ld hl, wEnemyBattleStatus3
;	jp LowPriorityMoves
;fall through
LowPriorityMoves:
;joenote - handle trapping spam counter and implement the trapping clause
	call CheckIfTrappingMove
	jr nz, .next1	;reset the number of consecutive trapping moves and continue if this is not a trapping move

	bit TRAPPING_NEGATIVE, [hl]
	jr nz, .CheckTrappingClause	;if the bit indicating two consecutive uses is set, ret immediately with z flag for negative priority
	jr .next2
	
.next1
	res TRAPPING_COUNT, [hl]
	res TRAPPING_NEGATIVE, [hl]
.next2
	cp COUNTER
	ret z
	cp ROAR
	ret z
	cp WHIRLWIND
	ret
.CheckTrappingClause
	res TRAPPING_COUNT, [hl]
	ret z
.next3
	;invert the z flag bit at this point
	jr nz, .retz
.retnz
	ld a, 1
	and a
	ret
.retz
	xor a
	ret

CheckHigherPlayerPriority:	
	ld a, [wPlayerSelectedMove]
	jr HighPriorityMoves
CheckHigherEnemyPriority:
	ld a, [wEnemySelectedMove]
;	jr HighPriorityMoves
; fall through
HighPriorityMoves:
	cp QUICK_ATTACK
;	ret z
;	cp DUMMY_MOVE1
;	ret z
;	cp DUMMY_MOVE2
;	ret z
;	cp DUMMY_MOVE3
;	ret z
;	cp DUMMY_MOVE4
	ret
	
CheckIfTrappingMove:
	cp BIND
	ret z
	cp WRAP
	ret z
	cp FIRE_SPIN
	ret z
	cp CLAMP
	ret

	

SwapTurn:	;a simple custom function for swapping whose turn it is in the battle engine
	ld a, [H_WHOSETURN]
	and a
	jr z, .make_one
	xor a
	jr .leave
.make_one
	inc a
.leave
	ld [H_WHOSETURN], a
	ret

	
;custom function to determin the DVs of wild pokemon with an option for forcing shiny DVs
DetermineWildMonDVs:
	ld a, [wFontLoaded]
	bit BIT_FORCE_SHINY, a
	jr z, .do_random
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;exclude tower ghosts and old man tutorial
	ld a, [wBattleType]
	dec a
	jr z, .do_random
	ld a, [wStatusFlags7]
	bit 6, a
	jr nz, .do_random 
	CheckEvent EVENT_ACTIVATE_GHOST_MAROWAK
	jr nz, .do_random	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld b, $AA
	call Random	;get random number into a
	or $20	;set only bit 5
	and $F0 ; clear the lower nybble
	or $0A	;set the lower nyble to $A
	jr .load
.do_random
	CheckEvent EVENT_SPECIAL_SAFARI_ZONE	;special safari zone active?
	jr z, .notsafari	
	call IsInSafariZone
	jr nz, .do_random_safari
.notsafari
	call Random_DV
	jr .load
.do_random_safari	;special safari zone pokemon have better DVs
	call Random_BiasDV
.load
	push hl
	ld hl, wEnemyMonDVs
	ld [hli], a
	ld [hl], b
	pop hl
	ld a, [wFontLoaded]
	res BIT_FORCE_SHINY, a 
	ld [wFontLoaded], a
	ret


;returns z flag if on the first attack
;returns z flag cleared if not on the first or not applicable
TestMultiAttackMoveUse_firstAttack:
	call TestMultiAttackMoveUse
	ret nz
	ld a, l
	and a
	ret
;returns z flag set if on the last attack
;returns z flag cleared if not on the last attack or not applicable
TestMultiAttackMoveUse_lastAttack:
	call TestMultiAttackMoveUse
	ret nz
	ld a, l
	cp 1
	ret
;returns with z flag set if using a multi-attack move 
;returns with L = attacks left
TestMultiAttackMoveUse:
	ld a, [H_WHOSETURN]
	and a
	push bc
	ld a, [wPlayerMoveNum]
	ld b, a
	ld a, [wPlayerMoveEffect]
	ld h, a
	ld a, [wPlayerNumAttacksLeft]
	ld l, a
	jr z, .next1
	ld a, [wEnemyMoveNum]
	ld b, a
	ld a, [wEnemyMoveEffect]
	ld h, a
	ld a, [wEnemyNumAttacksLeft]
	ld l, a
.next1
	ld a, b
	pop bc
	cp TWINEEDLE
	jr z, .multi_attack
	ld a, h
	cp ATTACK_TWICE_EFFECT
	jr z, .multi_attack
	cp TWO_TO_FIVE_ATTACKS_EFFECT
	jr nz, .done_multi
.multi_attack
	;at this line, we are dealing with a multi-attack or two-attack move
	xor a
	ret
.done_multi
	ld a, 1
	and a
	ret



EnemyBideAccum:
	ld hl, wEnemyBattleStatus1
	bit STORING_ENERGY, [hl] ; is mon using bide?
	ret z
	xor a
	ld [wEnemyMoveNum], a
	ld hl, wDamage
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wEnemyBideAccumulatedDamage + 1
	ld a, [hl]
	add c ; accumulate damage taken
	ld [hld], a
	ld a, [hl]
	adc b
	ld [hl], a
	ret

PlayerBideAccum:
	ld hl, wPlayerBattleStatus1
	bit STORING_ENERGY, [hl] ; is mon using bide?
	ret z
	xor a
	ld [wPlayerMoveNum], a
	ld hl, wDamage
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wPlayerBideAccumulatedDamage + 1
	ld a, [hl]
	add c ; accumulate damage taken
	ld [hld], a
	ld a, [hl]
	adc b
	ld [hl], a
	ret


ForfeitTrainerMatch:
	ld a, [wLinkState]
	cp LINK_STATE_BATTLING
	ret z	;return if in a link battle
	ld a, [wIsInBattle]
	cp 0	
	ret z	;return if not in battle
	cp 1	
	ret z	;return if in wild battle
;	ld a, [hJoyHeld]
;	and SELECT
;	ret z	;return if select is not being held
	ld hl, ForfeitTrainerMatchText
	call PrintText 
	call NoYesChoice
	ld a, [wCurrentMenuItem]
	and a
	push af
	call nz, ForfeitConfirmed
	pop af
	ret
ForfeitTrainerMatchText:
	TX_FAR _ForfeitTrainerMatchText
	db "@"
_ForfeitTrainerMatchText::
	text "Déclarer forfait?"
	done

ForfeitConfirmed:
	;set the flag for forfeiting
	ld a, [wGameplayOptions]
	set BIT_GAMEPLAY_FORFAIT, a
	ld [wGameplayOptions], a
	call ForfeitConfirmed_NuzlockeHandler	;joenote - mark already KO'ed pokemon as dead for nuzlocke mode
	;fall through
FaintAllMons:
	;now KO the whole party
	ld a, $00
	ld [wBattleMonHP], a
	ld [wBattleMonHP + 1], a
	ld [wPartyMon1HP], a
	ld [wPartyMon1HP + 1], a
	ld [wPartyMon2HP], a
	ld [wPartyMon2HP + 1], a
	ld [wPartyMon3HP], a
	ld [wPartyMon3HP + 1], a
	ld [wPartyMon4HP], a
	ld [wPartyMon4HP + 1], a
	ld [wPartyMon5HP], a
	ld [wPartyMon5HP + 1], a
	ld [wPartyMon6HP], a
	ld [wPartyMon6HP + 1], a
	ret


	
;These functions try to handle and correct situations where 
;the disable effect, with a counter of 1, applied to a slower 'mon
;will cause the effect to immediately wear off.
PlayerDisableHandler:
	call GetPredefRegisters
	;hl points to wPlayerDisabledMove at this line
	
	;continue if the counter nybble is not valid: either it is 0 or between 9 and F
	;else return because a valid counter of 1-8 exists
	ld a, [hl]
	and $0F
	cp 9
	jr nc, .continue
	and a
	ret nz
	
.continue
	;now restore the counter values to a valid 1-8 distribution
	sub 8 
	jr nc, .valid_count
	;if there was an underflow because of subtracting from 0, then make the value 8
	ld a, 8
.valid_count
	push bc
	ld b, a
	ld a, [hl]
	and $F0
	or b
	pop bc
	ld [hl], a
	;counter is now 1 to 8
	
	;now test to see if going second in the round
	ld a, [H_WHOFIRST]
	and a
	ret z	;return if player going first
	
	;The player is going second at this line.
	;So the counter will have one of the following outcomes at the start of the next round: [0,1,2,3,4,5,6,7].
	;This is because it's assumed the counter will decrement after returning from this function.
	;But said distribution is really supposed to be [1,2,3,4,5,6,7,8] like it is if going first.
	;If the counter is 1 right now, it will decrement to zero. A value of 8 is also unattainable. Both are undesireable. 

	;See if the counter is = 1 and return if not
	ld a, [hl]
	and $0F
	cp $01
	ret nz
	
	;now confirmed that: 
	;--> the counter is initialized to 1 this round. 
	;--> going second this round.
	;so covert the 1 into an 9 so it can be decremented to 8 after returning
	ld a, [hl]
	add 8
	ld [hl], a
.return
	ret

EnemyDisableHandler:
	call GetPredefRegisters
	;hl points to wEnemyDisabledMove at this line
	
	;continue if the counter nybble is not valid: either it is 0 or between 9 and F
	;else return because a valid counter of 1-8 exists
	ld a, [hl]
	and $0F
	cp 9
	jr nc, .continue
	and a
	ret nz
	
.continue
	;now restore the counter values to a valid 1-8 distribution
	sub 8 
	jr nc, .valid_count
	;if there was an underflow because of subtracting from 0, then make the value 8
	ld a, 8
.valid_count
	push bc
	ld b, a
	ld a, [hl]
	and $F0
	or b
	pop bc
	ld [hl], a
	;counter is now 1 to 8
	
	;now test to see if going second in the round
	ld a, [H_WHOFIRST]
	and a
	ret nz	;return if enemy going first
	
	;The enemy is going second at this line.
	;So the counter will have one of the following outcomes at the start of the next round: [0,1,2,3,4,5,6,7].
	;This is because it's assumed the counter will decrement after returning from this function.
	;But said distribution is really supposed to be [1,2,3,4,5,6,7,8] like it is if going first.
	;If the counter is 1 right now, it will decrement to zero. A value of 8 is also unattainable. Both are undesireable. 

	;See if the counter is = 1 and return if not
	ld a, [hl]
	and $0F
	cp $01
	ret nz
	
	;now confirmed that: 
	;--> the counter is initialized to 1 this round. 
	;--> going second this round.
	;so covert the 1 into an 9 so it can be decremented to 8 after returning
	ld a, [hl]
	add 8
	ld [hl], a
.return
	ret


;return z and nc if nothing detected
;return nz for sleep clause triggered
;return c for  freeze clause triggered
;link battles kinda supported
;the current move effect decides which clause text to print
_HandleSlpFrzClause:
;link battles now sync clause flag
;	ld a, [wLinkState]
;	cp LINK_STATE_BATTLING
;	jp z, .returnclear ;do not enforce for link battles

	ld a, [wIsInBattle]
	cp 2
	jp nz, .returnclear ;continue for trainer battles only
	
	ld a, [H_WHOSETURN]
	and a
	jr nz, .playerdata
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
.enemydata
	;now set up to start looping through the party
	ld a, [wEnemyPartyCount]	;1 to 6
	ld d, a
	ld bc, wEnemyMon2 - wEnemyMon1
	ld hl, wEnemyMon1Status
	jr .initialize
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
.playerdata
	;now set up to start looping through the party
	ld a, [wPartyCount]	;1 to 6
	ld d, a
	ld bc, wPartyMon2 - wPartyMon1
	ld hl, wPartyMon1Status
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.initialize
	xor a	;start with A having a value of 0
.loop
	call .CheckPartyZeroHP
	jr c, .skipOR	;do not do the OR if pointed-to 'mon has zero HP
	or [hl]
.skipOR
	dec d
	jr z, .doneloop
	add hl, bc
	jr .loop
.doneloop
	;Rotate A so that the bits look like 4,3,2,1,0,7,6,5
	rlca
	rlca
	rlca	
	;frz bit is now the carry bit and z flag is cleared by the rlca opcode
	;Sleep counter is 2,1,0
	;use res opcodes to effectively do "and %00111000" so as to not affect the carry flag
	res 7, a
	res 6, a
	res 2, a
	res 1, a
	res 0, a
	;assign z or nz based on value of the sleep counter using inc and dec to not affect carry flag
	inc a
	dec a	
	
	push af	;save flags and the OR'ed status bits
	pop bc	;b = OR'ed sleep bits, c = flags byte
	ld a, [wPlayerMoveEffect]
	cp SLEEP_EFFECT
	jr z, .sleepText
;not a sleep move: freeze text
	ld a, c
	and $01	;isolate the freeze flag
	jr z, .exit	;nobody frozen
	ld hl, FrzClauseText
	jr .printText
.sleepText
	ld a, b
	and a
	jr z, .exit	;nobody asleep
	ld hl, SlpClauseText
.printText
	ld a, [H_WHOSETURN]
	and a
	jr nz, .exit	;enemy move: block silently
	push bc	;save result flags across PrintText
	call PrintText
	pop af	;restore result flags
	ret
.exit
	push bc
	pop af	;restore result flags
	ret

.returnclear
	xor a
	ret

;Used by _HandleSlpFrzClause to check if a party mon has zero HP
;set the carry bit if true
.CheckPartyZeroHP
	scf		;set the carry flag
	push af
	push hl
	;assume hl points to wEnemy/PartyMonXStatus
	dec hl	;point to level
	dec hl	;point to lo byte of hp
	ld a, [hld]	;lo HP byte into A then point to hi HP byte
	or [hl]; OR the lo and hi HP bytes together
	pop hl
	jr z, .ZeroHP
.SomeHP
	pop af
	ccf		;complement the carry flag (change from 1 to 0)
	ret
.ZeroHP
	pop af
	ret

;clause texts (TX_FAR wrappers)
SlpClauseText:
	TX_FAR _SlpClauseText
	db "@"
FrzClauseText:
	TX_FAR _FrzClauseText
	db "@"

SetAttackAnimPal:
	call GetPredefRegisters

	;set wAnimPalette based on if in grayscale or color
	ld a, $e4
	ld [wAnimPalette], a
	ld a, [wOnSGB]
	and a
	ret z
	ld a, $f0
	ld [wAnimPalette], a
	
	;return if not on a GBC
	ld a, [hGBC]
	and a
	ret z 
	
	ld a, [wIsInBattle]
	and a
	ret z

	;only continue for valid move animations
	ld a, [wAnimationID]
	and a
	ret z
	cp STRUGGLE		;check for non-move battle animations
	call nc, CheckIfBall
	jp z, SetAttackAnimPal_otheranim	;reset battle pals for any other battle animations
	
	ld a, $e4
	ld [wAnimPalette], a
	
	push hl
	push bc
	push de
	ld a, [wcf91]
	push af
	
	call CheckIfBall
	jr nz, .do_ball_color
	
;doing a move animation, so find its type and apply color
	ld a, [H_WHOSETURN]
	and a
	ld hl, wPlayerMoveType
	jr z, .playermove
	ld hl, wEnemyMoveType
.playermove
	ld a, [hl]
	ld bc, $0000
	ld c, a
	ld hl, TypePalColorList
	add hl, bc
	ld a, [hl]
	ld b, a

	;check if this animation is being played when hurting self from confusion
	ld a, [wMiscsFlags2]
	inc a
	ld a, [wBattleAISettingFlags]
	jr nz, .noselfdamage
	;if hurting self, load default palette
	ld b, PAL_BW
	jr .starttransfer
.noselfdamage

	bit 6, a	;check the bit that is set when absorbing HP due to leech seed
	jr z, .noleechseed
	;if absorbing, load default palette
	ld b, PAL_GREENMON
	jr .starttransfer
.noleechseed

	nop		;debugging placeholder
.starttransfer
	;make sure to reset palette/shade data into OBP0
	;have to do this so colors transfer to the proper positions
;	ld a, %11100100
;	ld [rOBP0], a
;NOTE: rOBP0 value is now set before entering this function, and colors will transfer based on its value
;		;Typically this will be $E4 or a complemented version of it
	
	ld c, 4
.transfer
	ld d, CONVERT_OBP0
	ld e, c
	dec e
	ld a, b	
	add VICTREEBEL+1
	ld [wcf91], a
	push bc
	callba TransferMonPal
	pop bc
	dec c
	jr nz, .transfer
	
	pop af
	ld [wcf91], a
	pop de
	pop bc
	pop hl
	ret	
.do_ball_color
	ld a, [wcf91]
	ld hl, ItemPalList
	ld b, 0
	ld c, a
	add hl, bc
	ld a, [hl]
	ld b, a
	jr .starttransfer
;this functions sets z flag if not using a ball item, otherwise clears z flag if using a ball item
CheckIfBall:
	ld a, [wAnimationID]
	cp TOSS_ANIM
	jr z, .is_ball
	cp ULTRATOSS_ANIM
	jr nz, .not_ball
.is_ball
	ld a, 1
	and a
	ret
.not_ball
	xor a
	ret
;This function copies BGP colors 0-3 into OBP colors 0-3
;It is meant to reset the object palettes on the fly
SetAttackAnimPal_otheranim:
	push hl
	push bc
	push de
	
	ld c, 4
.loop
	ld a, 4
	sub c
	;multiply index by 8 since each index represents 8 bytes worth of data
	add a
	add a
	add a
	ld [rBGPI], a
	or $80 ; set auto-increment bit for writing
	ld [rOBPI], a
	ld hl, rBGPD
	ld de, rOBPD
	
	ld b, 4
.loop2
	ld a, [rLCDC]
	and rLCDC_ENABLE_MASK
	jr z, .lcd_dis
	;lcd in enabled otherwise
.wait1
	;wait for current blank period to end
	ld a, [rSTAT]
	and %10 ; mask for non-V-blank/non-H-blank STAT mode
	jr z, .wait1
	;out of blank period now
.wait2
	ld a, [rSTAT]
	and %10 ; mask for non-V-blank/non-H-blank STAT mode
	jr nz, .wait2
	;back in blank period now
.lcd_dis	
	;LCD is disabled, so safe to read/write colors directly
	ld a, [hl]
	ld [de], a
	ld a, [rBGPI]
	inc a
	ld [rBGPI], a
	ld a, [hl]
	ld [de], a
	ld a, [rBGPI]
	inc a
	ld [rBGPI], a
	dec b
	jr nz, .loop2
	
	dec c
	jr nz, .loop
	
	pop de
	pop bc
	pop hl
	ret
TypePalColorList:
	db PAL_BW			;normal
	db PAL_ORANGEMON	;fighting
	db PAL_MEWMON		;flying
	db PAL_PURPLEMON	;poison
	db PAL_BROWNMON		;ground
	db PAL_GREYMON		;rock
	db PAL_BW			;untyped/bird
	db PAL_GREENMON		;bug
	db PAL_REDBLUEMON	;dragon
	db PAL_GREYBLUEMON	;steel
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_BW			;unused
	db PAL_ORANGEMON	;fire
	db PAL_BLUEMON		;water
	db PAL_GREENMON		;grass
	db PAL_YELLOWMON	;electric
	db PAL_PINKMON		;psychic
	db PAL_CYANMON		;ice
	db PAL_PURPLEMON	;ghost
	db PAL_LIGHTDARK	;dark
ItemPalList:
	db PAL_BW			;null item
	db PAL_PURPLEMON	;master ball
	db PAL_UBALL		;ultra ball
	db PAL_BLUEMON		;great ball
	db PAL_ORANGEMON	;pokeball
	db PAL_BW			;town map
	db PAL_BW			;bike
	db PAL_BW			;surfboard
	db PAL_GREENMON		;safari ball

;Note: calls GetLevelCap and preserves D so that this too returns the levelcap based on badges back into D
DoDisobeyLevelCheck:
	xor a
	ld [wMonIsDisobedient], a
	ld a, [wLinkState]
	cp LINK_STATE_BATTLING
	jr z, .return_usemove	;never apply obedience in link battles

	CheckEvent EVENT_TRAINER_LVL_SCALING
	jr nz, .return_usemove	;do not apply obedience if level scaling is active
	
; compare the mon's original trainer ID with the player's ID to see if it was traded

	ld hl, wPartyMon1OTID
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wPlayerMonNumber]
	call AddNTimes

	; is level cap enabled ?
	ld a, [wGameplayOptions]
	bit BIT_GAMEPLAY_LEVEL_CAP, a
	jr nz, .monIsTradedOrLevelCap
	; else
	ld a, [wPlayerID]
	cp [hl]
	jr nz, .monIsTradedOrLevelCap
	inc hl
	ld a, [wPlayerID + 1]
	cp [hl]
	jr z, .return_usemove
; it was traded

.monIsTradedOrLevelCap
; what level might disobey?
	callab GetLevelCap
	ld a, [wMaxLevel]
	ld d, a

	ld a, [wBattleMonLevel]
	ld e, a
		
.return_back
	ld a, 1
	and a
	ret
	
.return_usemove
	xor a
	ret
	
PsywaveEnhanced:
	;E = user's level
	;D = [0, user's level]
	push de
	ld e, d
	
	ld hl, $0000
	ld d, 0
	add hl, de
	srl e
	add hl, de
	ld a, h
	or l
	jr nz, .next
	inc l
.next
	ld d, h
	ld e, l
	;DE = [1, 1.5*user's level]
	
	ld hl, wDamage
	ld a, [hl]
	cp d
	jr c, .update
	inc hl
	ld a, [hld]
	cp e
	jr nc, .cycle
.update
	ld a, d
	ld [hli], a
	ld a, e
	ld [hl], a
	
.cycle
	ld hl, wcf4b
	ld a, [hli]
	ld d, a
	ld a, [hld]
	ld e, a
	srl d
	rr e
	srl d
	rr e
	ld a, d
	ld [hli], a
	ld a, e
	ld [hld], a
	or d
	jr nz, .return_reroll
	
.return_good
	xor a
	jr .return
.return_reroll
	scf
.return
	pop de
	ret

;----------------------------------------------------------------
; PureRGB-style Disable: pick the last move the target actually used.
; self-contained: the callba macro loads this routine's address into
;   hl, so it never receives the move list from the caller. Both the
;   list and the last used move are derived from H_WHOSETURN instead.
; output: carry set = nothing valid was selected (caller falls back
;   to a random pick)
;   carry clear = d: move id, e: slot index (0-3)
; clobbers: a, b, c, hl (callba return wipes a/b/c, so d/e carry out)
DisablePickPrevSelectedMove:
	ld a, [H_WHOSETURN]
	and a
	ld a, [wEnemyUsedMove]
	ld hl, wEnemyMonMoves
	jr z, .gotMoveList
	ld a, [wPlayerUsedMove]
	ld hl, wBattleMonMoves
.gotMoveList
	and a
	jr z, .nothingSelected ; no move was used yet
	ld d, a
	lb bc, $0, $0 ; b = 0, c = slot index
.scanMoveSlots
	ld a, [hli]
	and a
	jr z, .nothingSelected ; ran off the move list: stale selection
	cp d
	jr z, .foundMove
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .scanMoveSlots
.nothingSelected
	scf
	jr .done
.foundMove
	ld e, c ; e = slot index, carry is clear from the comparison
.done
	ret

;----------------------------------------------------------------
; Disable rework companion: DisablePickPrevSelectedMove locks onto the
; target's last used move. If the target is in the middle of a forced
; multi-turn move (wrap/thrash/bide/rage), that move IS the last used
; one, so Entrave disables the very move the target is locked into.
; The disabled-move check runs before the multi-turn continuation, so
; the lock must be cancelled here or the target would lose every turn
; with the lock never expiring.
; self-contained: derives the target side from H_WHOSETURN.
; clears: STORING_ENERGY, THRASHING_ABOUT, USING_TRAPPING_MOVE (status1)
;         USING_RAGE (status2)
; the trapping spam counter is left alone: a cancelled trap still
; counts toward the anti-spam clause.
DisableCancelTargetLocks:
	ld a, [H_WHOSETURN]
	and a
	ld hl, wEnemyBattleStatus1
	jr z, .clear
	ld hl, wPlayerBattleStatus1
.clear
	ld a, [hl]
	and $ff ^ ((1 << STORING_ENERGY) | (1 << THRASHING_ABOUT) | (1 << USING_TRAPPING_MOVE))
	ld [hl], a
	inc hl ; status2 follows status1 in RAM
	res USING_RAGE, [hl]
	ret

; returns z if the enemy trainer has no unfainted pokemon besides the active one
CheckCanForceEnemySwitch:
	ld a, [wEnemyPartyCount]
	ld hl, wEnemyMon1HP
	jr CheckCanForceSwitchCommon

; returns z if the player has no unfainted pokemon besides the active one
CheckCanForcePlayerSwitch:
	ld a, [wPartyCount]
	ld hl, wPartyMon1HP
; fall through
CheckCanForceSwitchCommon:
	ld d, a
	ld e, a
	ld bc, wEnemyMon2 - wEnemyMon1 - 1
.partyLoop
	xor a
	or [hl] ; high HP byte
	inc hl
	or [hl] ; low HP byte
	jr nz, .alive
	dec d
.alive
	add hl, bc ; next party entry (one byte was already consumed)
	dec e
	jr nz, .partyLoop
	ld a, d
	dec a ; the active pokemon itself must not count as a replacement
	ret

; Cyclone/Hurlement: force the enemy trainer to withdraw its active pokemon.
; called from SwitchAndTeleportEffect on the player's turn in trainer battles.
TrainerRoarForceEnemySwitch:
	ld a, [wLinkState]
	cp LINK_STATE_BATTLING
	jr z, .roarFailed ; keep the vanilla failure in link battles (desync guard)
	call CheckCanForceEnemySwitch
	jr z, .roarFailed ; no replacement left: the move fails
	callba PlayCurrentMoveAnimation ; type 0: no post-animation shake, same as the wild flee path
	ld c, 20
	call DelayFrames
	ld a, [wPlayerMoveNum]
	ld hl, RoarRanAwayScaredText
	cp ROAR
	jr z, .printText
	ld hl, RoarWasBlownAwayText
.printText
	call PrintText ; "Enemy MON was blown away!"
; refund the enemy's PP if its selected move never got to execute
	ld a, [H_WHOFIRST]
	and a
	jr nz, .noPPRefund
	callba UndoEnemySelectionPPDecrement
	ld hl, wBattleAISettingFlags
	set 1, [hl] ; already-acted bit: skip the enemy move this turn instead of poisoning the move slot
.noPPRefund
	ld a, [H_WHOSETURN]
	push af
	callba SwitchEnemyMon ; withdraw text + AI's replacement (not random)
	pop af
	ld [H_WHOSETURN], a ; the switch clobbers whose-turn: restore it
	ld hl, wEnemyBattleStatus1
	res USING_TRAPPING_MOVE, [hl] ; the roared-out mon could be mid-wrap
	xor a
	ld [wEnemyNumAttacksLeft], a
	ret
.roarFailed
	ld c, 50
	call DelayFrames
	callba PrintButItFailedText_
	ret

; Cyclone/Hurlement: force the player to withdraw their active pokemon.
; called from SwitchAndTeleportEffect on the enemy's turn in trainer battles.
TrainerRoarForcePlayerSwitch:
	ld a, [wLinkState]
	cp LINK_STATE_BATTLING
	jr z, .roarFailed ; keep the vanilla failure in link battles (desync guard)
	call CheckCanForcePlayerSwitch
	jr z, .roarFailed ; no replacement left: the move fails
	callba PlayCurrentMoveAnimation ; type 0: no post-animation shake, same as the wild flee path
	ld c, 20
	call DelayFrames
	ld a, [wEnemyMoveNum]
	ld hl, RoarRanAwayScaredText
	cp ROAR
	jr z, .printText
	ld hl, RoarWasBlownAwayText
.printText
	call PrintText ; "MON was blown away!"
; force the player to pick another pokemon through the party menu
	ld a, [wPlayerMonNumber]
	push af
.pickReplacement
	callba ChooseNextMon
	pop bc ; b = the roared-out mon number
	ld a, [wPlayerMonNumber]
	cp b
	jr nz, .gotReplacement
	ld a, b
	push af ; the roared-out mon must stay out: reopen the menu
	jr .pickReplacement
.gotReplacement
	ld hl, wPlayerBattleStatus1
	res USING_TRAPPING_MOVE, [hl] ; the roared-out mon could be mid-wrap
	xor a
	ld [wPlayerNumAttacksLeft], a
	ld a, $ff
	ld [wPlayerSelectedMove], a ; cancel the pending player move
	ret
.roarFailed
	ld c, 50
	call DelayFrames
	callba PrintButItFailedText_
	ret

; local text wrappers: TX_FAR embeds the target bank, so these can be
; printed from bank 31 while the strings stay in their own text bank
RoarRanAwayScaredText:
	TX_FAR _RanAwayScaredText
	db "@"

RoarWasBlownAwayText:
	TX_FAR _WasBlownAwayText
	db "@"
