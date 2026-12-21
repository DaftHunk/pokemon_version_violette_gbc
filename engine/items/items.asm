UseItem_:
	ld a, 1
	ld [wActionResultOrTookBattleTurn], a ; initialise to success value
	
;joenote - check for item clause
	ld a, [wIsInBattle]
	cp 2
	jr nz, .nottrainerbattle
	CheckEvent EVENT_ENABLE_ITEM_CLAUSE
	jp nz, UnusableItem	;done if item clause active
.nottrainerbattle

	ld a, [wcf91] ;contains item_ID
	cp HM01_CUT
	jp nc, ItemUseTMHM
	ld hl, ItemUsePtrTable
	dec a
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

ItemUsePtrTable:
	dw ItemUseBall       ; MASTER_BALL
	dw ItemUseBall       ; ULTRA_BALL
	dw ItemUseBall       ; GREAT_BALL
	dw ItemUseBall       ; POKE_BALL
	dw ItemUseTownMap    ; TOWN_MAP
	dw ItemUseBicycle    ; BICYCLE
	dw ItemUseSurfboard  ; out-of-battle Surf effect
	dw ItemUseBall       ; SAFARI_BALL
	dw ItemUsePokedex    ; POKEDEX
	dw ItemUseEvoStone   ; MOON_STONE
	dw ItemUseMedicine   ; ANTIDOTE
	dw ItemUseMedicine   ; BURN_HEAL
	dw ItemUseMedicine   ; ICE_HEAL
	dw ItemUseMedicine   ; AWAKENING
	dw ItemUseMedicine   ; PARLYZ_HEAL
	dw ItemUseMedicine   ; FULL_RESTORE
	dw ItemUseMedicine   ; MAX_POTION
	dw ItemUseMedicine   ; HYPER_POTION
	dw ItemUseMedicine   ; SUPER_POTION
	dw ItemUseMedicine   ; POTION
	dw ItemUseBait       ; BOULDERBADGE
	dw ItemUseRock       ; CASCADEBADGE
	dw UnusableItem      ; THUNDERBADGE
	dw UnusableItem      ; RAINBOWBADGE
	dw UnusableItem      ; SOULBADGE
	dw UnusableItem      ; MARSHBADGE
	dw UnusableItem      ; VOLCANOBADGE
	dw UnusableItem      ; EARTHBADGE
	dw ItemUseEscapeRope ; ESCAPE_ROPE
	dw ItemUseRepel      ; REPEL
	dw UnusableItem      ; OLD_AMBER
	dw ItemUseEvoStone   ; FIRE_STONE
	dw ItemUseEvoStone   ; THUNDER_STONE
	dw ItemUseEvoStone   ; WATER_STONE
	dw ItemUseVitamin    ; HP_UP
	dw ItemUseVitamin    ; PROTEIN
	dw ItemUseVitamin    ; IRON
	dw ItemUseVitamin    ; CARBOS
	dw ItemUseVitamin    ; CALCIUM
	dw ItemUseVitamin    ; ZINC
	dw ItemUseVitamin    ; RARE_CANDY
	dw UnusableItem      ; DOME_FOSSIL
	dw UnusableItem      ; HELIX_FOSSIL
	dw UnusableItem      ; SECRET_KEY
	dw ItemUseVitamin    ; BERSERK_ADN
	dw UnusableItem      ; BIKE_VOUCHER
	dw ItemUseXAccuracy  ; X_ACCURACY
	dw ItemUseEvoStone   ; LEAF_STONE
	dw ItemUseCardKey    ; CARD_KEY
	dw UnusableItem      ; NUGGET
	dw ItemUseVitamin    ; M_GENE ;joenote - custom item
	dw ItemUsePokedoll   ; POKE_DOLL
	dw ItemUseMedicine   ; FULL_HEAL
	dw ItemUseMedicine   ; REVIVE
	dw ItemUseMedicine   ; MAX_REVIVE
	dw ItemUseGuardSpec  ; GUARD_SPEC
	dw ItemUseSuperRepel ; SUPER_REPL
	dw ItemUseMaxRepel   ; MAX_REPEL
	dw ItemUseDireHit    ; DIRE_HIT
	dw UnusableItem      ; COIN
	dw ItemUseMedicine   ; FRESH_WATER
	dw ItemUseMedicine   ; SODA_POP
	dw ItemUseMedicine   ; LEMONADE
	dw UnusableItem      ; S_S_TICKET
	dw UnusableItem      ; GOLD_TEETH
	dw ItemUseXStat      ; X_ATTACK
	dw ItemUseXStat      ; X_DEFEND
	dw ItemUseXStat      ; X_SPEED
	dw ItemUseXStat      ; X_SP_ATK
	dw ItemUseXStat      ; X_SP_DEF
	dw ItemUseCoinCase   ; COIN_CASE
	dw ItemUseOaksParcel ; OAKS_PARCEL
	dw ItemUseItemfinder ; ITEMFINDER
	dw UnusableItem      ; SILPH_SCOPE
	dw ItemUsePokeflute  ; POKE_FLUTE
	dw UnusableItem      ; LIFT_KEY
	dw UnusableItem      ; EXP_ALL
	dw ItemUseOldRod     ; OLD_ROD
	dw ItemUseGoodRod    ; GOOD_ROD
	dw ItemUseSuperRod   ; SUPER_ROD
	dw ItemUsePPUp       ; PP_UP (real one)
	dw ItemUsePPRestore  ; ETHER
	dw ItemUsePPRestore  ; MAX_ETHER
	dw ItemUsePPRestore  ; ELIXER
	dw ItemUsePPRestore  ; MAX_ELIXER
	dw UnusableItem      ; FLOOR_B2F
	dw UnusableItem      ; FLOOR_B1F
	dw UnusableItem      ; FLOOR_1F
	dw UnusableItem      ; FLOOR_2F
	dw UnusableItem      ; FLOOR_3F
	dw UnusableItem      ; FLOOR_4F
	dw UnusableItem      ; FLOOR_5F
	dw UnusableItem      ; FLOOR_6F
	dw UnusableItem      ; FLOOR_7F
	dw UnusableItem      ; FLOOR_8F
	dw UnusableItem      ; FLOOR_9F
	dw UnusableItem      ; FLOOR_10F
	dw UnusableItem      ; FLOOR_11F
	dw UnusableItem      ; FLOOR_B4F
	dw ItemUseEvoStone   ; METAL_COAT ;dafthunk #19
	dw UnusableItem      ; EXP_CATCH_UP
	dw ItemUseEvoStone   ; SOUL_STONE
	dw ItemUseEvoStone   ; MIST_STONE
	dw ItemUsePhotoAlbum ; PHOTO_ALBUM
	dw ItemUseMusicPlayer; MUSIC_PLAYER

ItemUseBall:

; stash the ball ID: the removal at the end is by ID, and the safari
; pseudo-throw has no bag screen selection (wWhichPokemon is stale)
	ld a, [wcf91]
	ld [hItemToRemoveID], a

;joenote - restrict throwing a ball for nuzlocke mode
	push de
	callba NoCatch_NuzlockeHandler
	pop de
	jp nz, ItemUseNotAllowed

;joenote - Disallow balls against wild pokemon above the levelcap
	ld a, [wEnemyMonLevel]
	cp 129
	jp nc, ItemUseNotAllowed
	
; Balls can't be used out of battle.
	ld a, [wIsInBattle]
	and a
	jp z, ItemUseInBattle ; PureRGBnote: CHANGED: text that displays when using out of battle indicates it's for use in battle	
; Balls can't catch trainers' Pokémon.
	dec a
	jp nz, ThrowBallAtTrainerMon

; If this is for the old man battle, skip checking if the party & box are full.
	ld a, [wBattleType]
	dec a
	jr z, .canUseBall

	ld a, [wPartyCount] ; is party full?
	cp PARTY_LENGTH
	jr nz, .canUseBall
	ld a, [wNumInBox] ; is box full?
	cp MONS_PER_BOX
	jp z, BoxFullCannotThrowBall

.canUseBall
	xor a
	ld [wCapturedMonSpecies], a

	ld a, [wBattleType]
	cp BATTLE_TYPE_SAFARI
	jr nz, .skipSafariZoneCode

.safariZone
	ld hl, wNumSafariBalls
	dec [hl] ; remove a Safari Ball

.skipSafariZoneCode
	call RunDefaultPaletteCommand

	ld a, $43 ; successful capture value
	ld [wPokeBallAnimData], a

	call LoadScreenTilesFromBuffer1
	ld hl, ItemUseText00
	call PrintText

; If the player is fighting an unidentified ghost, set the value that indicates
; the Pokémon can't be caught and skip the capture calculations.
	callab IsGhostBattle
	ld b, $10 ; can't be caught value
	jp z, .setAnimData

	ld a, [wBattleType]
	dec a
	jr nz, .notOldManBattle

.oldManBattle
	ld hl, wGrassRate
	ld de, wPlayerName
	ld bc, NAME_LENGTH
	call CopyData ; save the player's name in the Wild Monster data (part of the Cinnabar Island Missingno. glitch)
	jp .captured

.notOldManBattle
; #######################################
; # Gen 3 Style Catching by ZetaPhoenix #
; #######################################
; The formula that this code will apply is the following:
; Catch Rate * HP Modifier * Ball Modifier * Status Modifier = Catch Threshold
.loop
; # HP Modifier:
; A formula approximates the value based on the percentage of HP the enemy Pokémon has left.
; 100% would be 1/3, 0% would be 1. The rest fall between those values.
	xor a
	ldh [H_MULTIPLICAND], a
	ld hl, wEnemyMonHP
	ld a, [hli]
	ldh [H_MULTIPLICAND + 1], a
	ld a, [hl]
	ldh [H_MULTIPLICAND + 2], a
	ld a, 85
	ldh [H_MULTIPLIER], a
	call Multiply
	ld a, [wEnemyMonMaxHP]
	ld b, a
	ld a, [wEnemyMonMaxHP + 1]
	ld c, 1
.divisionLoop
	srl b
	jr c, .lastRotate
	jr z, .foundEnd
.lastRotate
	rra
	sla c
	jr nc, .noOverflow
	ld c, $FF
.noOverflow
	jr .divisionLoop
.foundEnd
	and a
	jr nz, .notDividingBy0
	inc a
.notDividingBy0
	ldh [H_DIVISOR], a
	ld b, 4 ; number of bytes in dividend
	call Divide
	ld a, c
	ldh [H_DIVISOR], a
	call Divide
	ldh a, [H_QUOTIENT + 1]
	and a
	jr z, .curHPLowerOrEqualThanMaxHP1
	ld a, 85
	ldh [H_QUOTIENT + 3], a
.curHPLowerOrEqualThanMaxHP1
	ldh a, [H_QUOTIENT + 2]
	and a
	jr z, .curHPLowerOrEqualThanMaxHP2
	ld a, 85
	ldh [H_QUOTIENT + 3], a
.curHPLowerOrEqualThanMaxHP2
	ldh a, [H_QUOTIENT + 3]
	cp 86
	jr c, .curHPLowerOrEqualThanMaxHP3
	ld a, 85
.curHPLowerOrEqualThanMaxHP3
	ld b, a
	sla b
	ld a, 255
	sub b
	ld b, a		; multiplier
	ld c, 255	; divisor	
	xor a
	ldh [H_MULTIPLICAND], a
	ldh [H_MULTIPLICAND + 1], a
	ld a, [wEnemyMonActualCatchRate]
	ldh [H_MULTIPLICAND + 2], a
	ld a, b
	ldh [H_MULTIPLIER], a
	call Multiply
	ld a, c
	ldh [H_DIVISOR], a
	ld b, 4 ; number of bytes in dividend
	call Divide

; # Ball Modifier:
; Determined in BallMultipliers
; Poké Ball = 1
; Great Ball = 3/2
; Safari Ball = 3/2
; Ultra Ball = 2
; The Master Ball will always succeed and doesn't need to have a Ball Modifier.
	ld hl, wcf91
	ld a, [hl]
	cp MASTER_BALL
	jr nz, .notMasterBall
	; if Master Ball, check if Memtwo
	ld a, [wEnemyMon]
	cp MEWTWO
	jp nz, .captured ;works as normal if not mewtwo
	; else if it's Mewtwo
	call PlayCry
	jp ThrowBallAtMewtwo
.notMasterBall
	ld b, a
	ld hl, BallMultipliers
.checkLoop
	ld a, [hli]
	cp b
	jr z, .ballFound
	cp -1
	jr z, .failedToCapture
	inc hl
	inc hl
	jr .checkLoop
.ballFound
	ld b, [hl]
	inc hl
	ld c, [hl]
	ld a, b
	ldh [H_MULTIPLIER], a
	call Multiply
	ld a, c
	ldh [H_DIVISOR], a
	ld b, 4 ; number of bytes in dividend
	call Divide

	call .ballcheat

; # Status Modifier:
; SLP = 2
; FRZ = 2
; PAR = 3/2
; PSN = 3/2
; BRN = 3/2
; No status = 1
	ld b, 1
	ld c, 1
	ld a, [wEnemyMonStatus]
	and a
	jr z, .ailmentMultiplierFound
	ld b, 3
	ld c, 2
	and (1 << FRZ) | SLP
	jr z, .ailmentMultiplierFound
	ld b, 2
	ld c, 1
.ailmentMultiplierFound
	ld a, b
	ldh [H_MULTIPLIER], a
	call Multiply
	ld a, c
	ldh [H_DIVISOR], a
	ld b, 4 ; number of bytes in dividend
	call Divide

	callba ImproveCatchRate
	
; # Catch Threshold:
; If the result of the formula is 255 (dec) or greater the catch will succeed.
; If it's a number from 0 to 254 a random number will be generated and
; if this random number is lower than the catch threshold the catch will succeed,
; otherwise it will fail.
	ldh a, [H_QUOTIENT]
	and a
	jr nz, .captured
	ldh a, [H_QUOTIENT + 1]
	and a
	jr nz, .captured
	ldh a, [H_QUOTIENT + 2]
	and a
	jr nz, .captured

	call .ballcheat

	ldh a, [H_QUOTIENT + 3]
	cp 255
	jr z, .captured
	ld b, a
	call Random
	cp b
	jr nc, .failedToCapture

.captured
	predef BallCaught_NuzlockeHandler	;joenote - set map flags for nuzlocke mode

	; save the fact we ended the fight with a catch
	ld a, [wHowLatestBattleEnded]
	set 1, a
	ld [wHowLatestBattleEnded], a

	jr .skipShakeCalculations

.failedToCapture
	ld a, [H_QUOTIENT + 3]
	ld [wPokeBallCaptureCalcTemp], a ; Save X.

; Calculate CatchRate * 100.
	xor a
	ld [H_MULTIPLICAND], a
	ld [H_MULTIPLICAND + 1], a
	ld a, [wEnemyMonActualCatchRate]
	ld [H_MULTIPLICAND + 2], a
	ld a, 100
	ld [H_MULTIPLIER], a
	call Multiply

; # Determine BallFactor2.
; Poké Ball:         BallFactor2 = 255
; Great Ball:        BallFactor2 = 200
; Ultra/Safari Ball: BallFactor2 = 150
	ld a, [wcf91]
	ld b, 255
	cp POKE_BALL
	jr z, .skip4
	ld b, 200
	cp GREAT_BALL
	jr z, .skip4
	ld b, 150
	cp ULTRA_BALL
	jr z, .skip4

.skip4
; Let Y = (CatchRate * 100) / BallFactor2. Calculate Y.
	ld a, b
	ld [H_DIVISOR], a
	ld b, 4
	call Divide

; If Y > 255, there are 3 shakes.
; Note that this shouldn't be possible.
; The maximum value of Y is (255 * 100) / 150 = 170.
	ld a, [H_QUOTIENT + 2]
	and a
	ld b, $63 ; 3 shakes
	jr nz, .setAnimData

; Calculate X * Y.
	ld a, [wPokeBallCaptureCalcTemp]
	ld [H_MULTIPLIER], a
	call Multiply

; Calculate (X * Y) / 255.
	ld a, 255
	ld [H_DIVISOR], a
	ld b, 4
	call Divide

; Determine Status2.
; no status ailment:     Status2 = 0
; Burn/Paralysis/Poison: Status2 = 5
; Freeze/Sleep:          Status2 = 10
	ld a, [wEnemyMonStatus]
	and a
	jr z, .skip5
	and 1 << FRZ | SLP
	ld b, 5
	jr z, .addAilmentValue
	ld b, 10

.addAilmentValue
; If the Pokémon has a status ailment, add Status2.
	ld a, [H_QUOTIENT + 3]
	add b
	ld [H_QUOTIENT + 3], a

.skip5
; Finally determine the number of shakes.
; Let Z = ((X * Y) / 255) + Status2 = [H_QUOTIENT + 3].
; The number of shakes depend on the range Z is in.
; 0  ≤ Z < 10: 0 shakes (the ball misses)
; 10 ≤ Z < 30: 1 shake
; 30 ≤ Z < 70: 2 shakes
; 70 ≤ Z:      3 shakes
	ld a, [H_QUOTIENT + 3]
	cp 10
	ld b, $20
	jr c, .setAnimData
	cp 30
	ld b, $61
	jr c, .setAnimData
	cp 70
	ld b, $62
	jr c, .setAnimData
	ld b, $63

.setAnimData
	ld a, b
	ld [wPokeBallAnimData], a

.skipShakeCalculations
	ld c, 20
	call DelayFrames

; Do the animation.
	ld a, TOSS_ANIM
	ld [wAnimationID], a
	xor a
	ld [H_WHOSETURN], a
	ld [wAnimationType], a
	ld [wDamageMultipliers], a
	ld a, [wWhichPokemon]
	push af
	ld a, [wcf91]
	push af
	predef MoveAnimation
	pop af
	ld [wcf91], a
	pop af
	ld [wWhichPokemon], a

; Determine the message to display from the animation.
	ld a, [wPokeBallAnimData]
	cp $10
	ld hl, ItemUseBallText00
	jp z, .printMessage
	cp $20
	ld hl, ItemUseBallText01
	jp z, .printMessage
	cp $61
	ld hl, ItemUseBallText02
	jp z, .printMessage
	cp $62
	ld hl, ItemUseBallText03
	jp z, .printMessage
	cp $63
	ld hl, ItemUseBallText04
	jp z, .printMessage

; Save current HP.
	ld hl, wEnemyMonHP
	ld a, [hli]
	push af
	ld a, [hli]
	push af

; Save status ailment.
	inc hl
	ld a, [hl]
	push af

	push hl

; If the Pokémon is transformed, the Pokémon is assumed to be a Ditto.
; This is a bug because a wild Pokémon could have used Transform via
; Mirror Move even though the only wild Pokémon that knows Transform is Ditto.
	ld hl, wEnemyBattleStatus3
	bit TRANSFORMED, [hl]
	jr z, .notTransformed
;joenote - these two lines removed to fix the ditto bug
	;ld a, DITTO
	;ld [wEnemyMonSpecies2], a
	jr .skip6

.notTransformed
; If the Pokémon is not transformed, set the transformed bit and copy the
; DVs to wTransformedEnemyMonOriginalDVs so that LoadEnemyMonData won't generate
; new DVs.
	set TRANSFORMED, [hl]
	ld hl, wTransformedEnemyMonOriginalDVs
	ld a, [wEnemyMonDVs]
	ld [hli], a
	ld a, [wEnemyMonDVs + 1]
	ld [hl], a

.skip6
	ld a, [wcf91]
	push af
	
	;joenote - made a catch, so adjust the BG palette for the resting pokeball
	push de
	ld d, CONVERT_OBP0
	ld e, 3
	ld a, PAL_MEWMON
	add VICTREEBEL+1
	ld [wcf91], a
	callba TransferMonPal
	pop de
	
	ld a, [wEnemyMonSpecies2]
	ld [wcf91], a
	ld a, [wEnemyMonLevel]
	ld [wCurEnemyLVL], a
	callab LoadEnemyMonData
	pop af
	ld [wcf91], a
	pop hl
	pop af
	ld [hld], a
	dec hl
	pop af
	ld [hld], a
	pop af
	ld [hl], a
	ld a, [wEnemyMonSpecies]
	ld [wCapturedMonSpecies], a
	ld [wcf91], a
	ld [wPokedexNum], a
	ld a, [wBattleType]
	dec a ; is this the old man battle?
	jp z, .oldManCaughtMon ; if so, don't give the player the caught Pokémon

	ld hl, ItemUseBallText05
	call PrintText

; Clear a flag to indicate that the player has caught a pokemon with a ball throw at least once
	CheckEvent EVENT_AT_LEAST_ONE_CATCHED
	jr z, .madefirstcatchofgame
	ResetEvent EVENT_AT_LEAST_ONE_CATCHED
	;fallthrough
.madefirstcatchofgame
; Add the caught Pokémon to the Pokédex.
	predef IndexToPokedex
	ld a, [wPokedexNum]
	dec a
	ld c, a
	ld b, FLAG_TEST
	ld hl, wPokedexOwned
	predef FlagActionPredef
	ld a, c
	push af
	ld a, [wPokedexNum]
	dec a
	ld c, a
	ld b, FLAG_SET
	predef FlagActionPredef
	pop af

	and a ; was the Pokémon already in the Pokédex?
	jr nz, .skipShowingPokedexData ; if so, don't show the Pokédex data

	
	;joenote - BUG: some pokemon names are short (like Onix) which causes the page-added sfx to not play
	;Splitting ItemUseBallText06 up with some wait time to fix it
	ld hl, ItemUseBallText06_A
	call PrintText
	call WaitForSoundToFinish
	ld hl, ItemUseBallText06_B
	call TextCommandProcessor

	call ClearSprites
	ld a, [wEnemyMonSpecies]
	ld [wPokedexNum], a
	predef ShowPokedexData

.skipShowingPokedexData
	ld a, [wPartyCount]
	cp PARTY_LENGTH ; is party full?
	jr z, .sendToBox
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a
	call ClearSprites
	call AddPartyMon
	jr .done

.sendToBox
	call ClearSprites
	call SendNewMonToBox
	ld hl, ItemUseBallText07
	CheckEvent EVENT_MET_BILL
	jr nz, .printTransferredToPCText
	ld hl, ItemUseBallText08
.printTransferredToPCText
	call PrintText
;joenote - add reminder that box is now full
	ld a, [wNumInBox] ; is box full?
	cp MONS_PER_BOX
	jr nz, .done
	ld hl, BoxFullReminderTXT
	call PrintText
	jr .done

.oldManCaughtMon
	ld hl, ItemUseBallText05

.printMessage
	call PrintText
	call ClearSprites

.done
	ld a, [wBattleType]
	and a ; is this the old man battle?
	ret nz ; if so, don't remove a ball from the bag

; Remove a ball from the bag by ID (the smallest stack first): the
; safari pseudo-throw has no bag screen selection, and wWhichPokemon
; is stale there, which used to remove whatever entry it indexed.
	jpba RemoveBagItemByID

.ballcheat
;joenote - let's add in an old urban legend as a cheat code
	ld a, [hJoyHeld]
	and B_BUTTON + D_DOWN
	cp B_BUTTON + D_DOWN
	ret nz
	ld b, 2
	ld c, 1
	ld a, b
	ldh [H_MULTIPLIER], a
	call Multiply
	ld a, c
	ldh [H_DIVISOR], a
	ld b, 4 ; number of bytes in dividend
	call Divide
	ret


ItemUseBallText00:
;"It dodged the thrown ball!"
;"This pokemon can't be caught"
	TX_FAR _ItemUseBallText00
	db "@"
ItemUseBallText01:
;"You missed the pokemon!"
	TX_FAR _ItemUseBallText01
	db "@"
ItemUseBallText02:
;"Darn! The pokemon broke free!"
	TX_FAR _ItemUseBallText02
	db "@"
ItemUseBallText03:
;"Aww! It appeared to be caught!"
	TX_FAR _ItemUseBallText03
	db "@"
ItemUseBallText04:
;"Shoot! It was so close too!"
	TX_FAR _ItemUseBallText04
	db "@"
ItemUseBallText05:
;"All right! {MonName} was caught!"
;play sound
	TX_FAR _ItemUseBallText05
	TX_SFX_CAUGHT_MON
	TX_BLINK
	db "@"
ItemUseBallText07:
;"X was transferred to Bill's PC"
	TX_FAR _ItemUseBallText07
	db "@"
ItemUseBallText08:
;"X was transferred to someone's PC"
	TX_FAR _ItemUseBallText08
	db "@"

;joenote - splitting ItemUseBallText06 into two so the sound plays properly
ItemUseBallText06_A:
;"New DEX data will be added..."
	TX_FAR _ItemUseBallText06
	db "@"
ItemUseBallText06_B:
;play sound
	TX_SFX_DEX_PAGE_ADDED
	TX_BLINK
	db "@"

ItemUseTownMap:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	callba HideFollowerForMenu ; the map screen covers the map view
	callba DisplayTownMap
	jpba ShowFollowerAfterMenu

ItemUsePhotoAlbum:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	jpba PhotoAlbumMenu

ItemUseMusicPlayer:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
; open the sound test screen like the START menu Lecteur entry, then
; return to the bag (the Photo Album flow)
	ld a, $ff ; freeze the empty OAM: the bag screen hid the sprites and
	ld [wUpdateSpritesEnabled], a ; the world must not flash through
	callba HideFollowerForMenu ; the screen covers the map view
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	call ClearScreen
	ld a, $01
	ld [H_AUTOBGTRANSFERENABLED], a ; the sound test menu expects auto transfer enabled
	ld de, KeysLogoGraphics
	ld hl, vChars1 + $400
	lb bc, BANK(KeysLogoGraphics), (KeysLogoGraphicsEnd - KeysLogoGraphics) / $10
	call CopyVideoData ; load the button icon tiles used by the music player prompts
	callfar DisplaySoundTestMenu
	callba ShowFollowerAfterMenu
	call LoadTextBoxTilePatterns ; the KeysLogo copy overwrote font tiles:
	; the bag redraw needs the font back (the screen itself is redrawn
	; from scratch by the bag flow, so no buffer restore here)
	ret

ItemUseBicycle:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	ld a, [wWalkBikeSurfState]
	ld [wWalkBikeSurfStateCopy], a
	cp 2 ; is the player surfing?
	jp z, ItemUseNotTime
	dec a ; is player already bicycling?
	jr nz, .tryToGetOnBike
.getOffBike
	call ItemUseReloadOverworldData
	xor a
	ld [wWalkBikeSurfState], a ; change player state to walking
	call PlayDefaultMusic ; play walking music
	ld hl, GotOffBicycleText
	jr .printText
.tryToGetOnBike
	call IsBikeRidingAllowed
	jp nc, NoCyclingAllowedHere
	call ItemUseReloadOverworldData
	xor a ; no keys pressed
	ld [hJoyHeld], a ; current joypad state
	inc a
	ld [wWalkBikeSurfState], a ; change player state to bicycling
	ld hl, GotOnBicycleText
	call PlayDefaultMusic ; play bike riding music
.printText
	jp PrintText

; used for Surf out-of-battle effect
ItemUseSurfboard:
	ld a, [wWalkBikeSurfState]
	ld [wWalkBikeSurfStateCopy], a
	cp 2 ; is the player already surfing?
	jr z, .alreadySurfing ; don't do anything if so 
	; PureRGBnote: CHANGED: can't use surf to "get back on land", this feature is bugged anyway
	;jr z, .tryToStopSurfing
.tryToSurf
	call IsNextTileShoreOrWater
	jp c, SurfingAttemptFailed
	ld hl, TilePairCollisionsWater
	call CheckForTilePairCollisions2 ; refresh wTilePlayerStandingOn first (it can be stale)
	jp c, SurfingAttemptFailed
	call .checkSpriteCollision	;joenote - now checks for sprites hidden by menus
	jp nz, SurfingAttemptFailed
.surf
	call .makePlayerMoveForward
	ld hl, wStatusFlags5
	set 7, [hl]
	ld a, 2
	ld [wWalkBikeSurfState], a ; change player state to surfing
	call PlayDefaultMusic ; play surfing music
	ld hl, SurfingGotOnText
	jp PrintText
.alreadySurfing
	ld hl, AlreadySurfingText
	jp PrintText
; uses a simulated button press to make the player move forward
.makePlayerMoveForward
	ld a, [wPlayerDirection] ; direction the player is going
	bit PLAYER_DIR_BIT_UP, a
	ld b, D_UP
	jr nz, .storeSimulatedButtonPress
	bit PLAYER_DIR_BIT_DOWN, a
	ld b, D_DOWN
	jr nz, .storeSimulatedButtonPress
	bit PLAYER_DIR_BIT_LEFT, a
	ld b, D_LEFT
	jr nz, .storeSimulatedButtonPress
	ld b, D_RIGHT
.storeSimulatedButtonPress
	ld a, b
	ld [wSimulatedJoypadStatesEnd], a
	ld a, 1
	ld [wSimulatedJoypadStatesIndex], a
	ret
.checkSpriteCollision	;joenote - return nz if sprite is in the way
	xor a
	ld [hSpriteIndexOrTextID], a
	call IsSpriteInFrontOfPlayer	; check with talking range in pixels (normal range of $10)
	res 7, [hl]
	ld a, [hSpriteIndexOrTextID]
	and a ; is there a sprite in the way?
	ret nz
	;joenote - this checks for sprites that cannot be seen due to the menu covering them
	xor a
	ld [hSpriteIndexOrTextID], a
	callba IsOffScreenSpriteInFrontOfPlayer	; check with talking range in pixels (normal range of $10)
	ld a, [hSpriteIndexOrTextID]
	and a ; is there a sprite in the way?
	ret

SurfingGotOnText:
	TX_FAR _SurfingGotOnText
	db "@"

AlreadySurfingText:
	TX_FAR _AlreadySurfingText
	db "@"

ItemUsePokedex:
	predef_jump ShowPokedexMenu

ItemUseEvoStone:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	ld a, [wWhichPokemon]
	push af
	ld a, [wcf91]
	ld [wEvoStoneItemID], a
	push af
	ld a, EVO_STONE_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	ld a, $ff
	ld [wUpdateSpritesEnabled], a
	call DisplayPartyMenu
	pop bc
	jr c, .canceledItemUse
	ld a, b
	ld [wcf91], a
	ld a, $01
	ld [wForceEvolution], a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - in nuzlocke mode, cannot use stones on dead pokemon
	ld a, [wWhichPokemon]
	ld [wUsedItemOnWhichPokemon], a
	callba IsPartyMonDead
	jr z, .noEffect
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, SFX_HEAL_AILMENT
	call PlaySoundWaitForCurrent
	call WaitForSoundToFinish
	callab TryEvolvingMon	; try to evolve pokemon
	ld a, [wEvolutionOccurred]
	and a
	jr z, .noEffect
	pop af
	ld [wWhichPokemon], a
	; restore from the WRAM copy: $FFDB is a shared scratch byte and
	; the long evolution cutscene is not guaranteed to preserve it
	ld a, [wEvoStoneItemID]
	ld [wcf91], a
	jp RemoveUsedItem
.noEffect
	call ItemUseNoEffect
.canceledItemUse
	xor a
	ld [wActionResultOrTookBattleTurn], a ; item not used
	pop af
	ret

ItemUseVitamin:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime

ItemUseMedicine:
	ld a, [wPartyCount]
	and a
	jp z, .emptyParty
	ld a, [wWhichPokemon]
	push af
	ld a, [wcf91]
	push af
	ld a, USE_ITEM_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	ld a, $ff
	ld [wUpdateSpritesEnabled], a
	ld a, [wPseudoItemID]
	and a ; using Softboiled?
	jr z, .notUsingSoftboiled
; if using softboiled
	call GoBackToPartyMenu
	jr .getPartyMonDataAddress
.emptyParty
	ld hl, .emptyPartyText
	xor a
	ld [wActionResultOrTookBattleTurn], a ; item use failed
	jp PrintText
.emptyPartyText
	text "Tu n'as aucun"
	line "#mon!"
	prompt
.notUsingSoftboiled
	call DisplayPartyMenu
.getPartyMonDataAddress
	jp c, .canceledItemUse
	ld hl, wPartyMons
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wWhichPokemon]
	call AddNTimes
	ld a, [wWhichPokemon]
	ld [wUsedItemOnWhichPokemon], a
	ld d, a
	ld a, [wcf91]
	ld e, a
	ld [wd0b5], a
	pop af
	ld [wcf91], a
	pop af
	ld [wWhichPokemon], a
	ld a, [wPseudoItemID]
	and a ; using Softboiled?
	jr z, .checkItemType
; if using softboiled
	ld a, [wWhichPokemon]
	cp d ; is the pokemon trying to use softboiled on itself?
	jr z, ItemUseMedicine ; if so, force another choice
.checkItemType
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - in nuzlocke mode, cannot use medicine on dead pokemon
	push hl
	callba IsPartyMonDead
	pop hl
	jp z, .healingItemNoEffect
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, [wcf91]
	cp REVIVE
	jr nc, .healHP ; if it's a Revive or Max Revive
	cp FULL_HEAL
	jr z, .cureStatusAilment ; if it's a Full Heal
	cp HP_UP
	jp nc, .useVitamin ; if it's a vitamin or Rare Candy
	cp FULL_RESTORE
	jr nc, .healHP ; if it's a Full Restore or one of the potions
; fall through if it's one of the status-specific healing items
.cureStatusAilment
	ld bc, wPartyMon1Status - wPartyMon1
	add hl, bc ; hl now points to status
	ld a, [wcf91]
	lb bc, ANTIDOTE_MSG, 1 << PSN
	cp ANTIDOTE
	jr z, .checkMonStatus
	lb bc, BURN_HEAL_MSG, 1 << BRN
	cp BURN_HEAL
	jr z, .checkMonStatus
	lb bc, ICE_HEAL_MSG, 1 << FRZ
	cp ICE_HEAL
	jr z, .checkMonStatus
	lb bc, AWAKENING_MSG, SLP
	cp AWAKENING
	jr z, .checkMonStatus
	lb bc, PARALYZ_HEAL_MSG, 1 << PAR
	cp PARLYZ_HEAL
	jr z, .checkMonStatus
	lb bc, FULL_HEAL_MSG, $ff ; Full Heal
.checkMonStatus
	ld a, [hl] ; pokemon's status
	and c ; does the pokemon have a status ailment the item can cure?
	jp z, .healingItemNoEffect
; if the pokemon has a status the item can heal
	xor a
	ld [hl], a ; remove the status ailment in the party data
	ld a, b
	ld [wPartyMenuTypeOrMessageID], a ; the message to display for the item used
	ld a, [wPlayerMonNumber]
	cp d ; is pokemon the item was used on active in battle?
	jp nz, .doneHealing
; if it is active in battle
	;joenote - this part is getting a bit of a rewrite to prevent resetting all stats when using a status healing item
	push hl
	ld hl, wPlayerBattleStatus3
	res BADLY_POISONED, [hl] ; heal Toxic status
	ld a, [H_WHOSETURN]
	push af
	xor a	;forcibly set it to the player's turn
	ld [H_WHOSETURN], a
	callab UndoBurnParStats	;undo brn/par stat changes
	pop af
	ld [H_WHOSETURN], a
	pop hl
	xor a
	ld [wBattleMonStatus], a ; remove the status ailment in the in-battle pokemon data
	ld [wPlayerToxicCounter], a	;clear toxic counter
	ld bc, wPartyMon1Stats - wPartyMon1Status
	add hl, bc ; hl now points to party stats
	ld de, wBattleMonStats
	ld bc, NUM_STATS * 2
	;call CopyData ; copy party stats to in-battle stat data
	;predef DoubleOrHalveSelectedStats
	jp .doneHealing
.healHP
	inc hl ; hl = address of current HP
	ld a, [hli]
	ld b, a
	ld [wHPBarOldHP+1], a
	ld a, [hl]
	ld c, a
	ld [wHPBarOldHP], a ; current HP stored at wHPBarOldHP (2 bytes, big-endian)
	or b
	jr nz, .notFainted
.fainted
	ld a, [wcf91]
	cp REVIVE
	jr z, .updateInBattleFaintedData
	cp MAX_REVIVE
	jr z, .updateInBattleFaintedData
	jp .healingItemNoEffect
.updateInBattleFaintedData
	ld a, [wIsInBattle]
	and a
	jr z, .compareCurrentHPToMaxHP
;joenote - at this point, trying to revive a fainted 'mon in battle
;disallow this in hard mode or in nuzlock mode
	ld a, [wGameplayOptions]
	bit BIT_GAMEPLAY_HARDMODE, a
	jr nz, .cannot_revive

	bit BIT_GAMEPLAY_NUZLOCKE, a
	jr nz, .cannot_revive

	CheckEvent EVENT_3_MONS_RANDOM_TRAINER
	jr nz, .cannot_revive
.can_revive	
	push hl
	push de
	push bc
	ld a, [wUsedItemOnWhichPokemon]
	ld c, a
	ld hl, wPartyFoughtCurrentEnemyFlags
	ld b, FLAG_TEST
	predef FlagActionPredef
	ld a, c
	and a
	jr z, .next
	ld a, [wUsedItemOnWhichPokemon]
	ld c, a
	ld hl, wPartyGainExpFlags
	ld b, FLAG_SET
	predef FlagActionPredef
.next
	pop bc
	pop de
	pop hl
	jr .compareCurrentHPToMaxHP
.cannot_revive
	call ItemUseNotAllowed
	jp .done
.notFainted
	ld a, [wcf91]
	cp REVIVE
	jp z, .healingItemNoEffect
	cp MAX_REVIVE
	jp z, .healingItemNoEffect
.compareCurrentHPToMaxHP
	push hl
	push bc
	ld bc, wPartyMon1MaxHP - (wPartyMon1HP + 1)
	add hl, bc ; hl now points to max HP
	pop bc
	ld a, [hli]
	cp b
	jr nz, .skipComparingLSB ; no need to compare the LSB's if the MSB's don't match
	ld a, [hl]
	cp c
.skipComparingLSB
	pop hl
	jr nz, .notFullHP
.fullHP ; if the pokemon's current HP equals its max HP
	ld a, [wcf91]
	cp FULL_RESTORE
	jp nz, .healingItemNoEffect
	inc hl
	inc hl
	ld a, [hld] ; status ailment
	and a ; does the pokemon have a status ailment?
	jp z, .healingItemNoEffect
	ld a, FULL_HEAL
	ld [wcf91], a
	dec hl
	dec hl
	dec hl
	jp .cureStatusAilment
.notFullHP ; if the pokemon's current HP doesn't equal its max HP
	xor a
	ld [wLowHealthAlarm], a ;disable low health alarm
;	ld [wChannelSoundIDs + Ch4], a
	push hl
	push de
	ld bc, wPartyMon1MaxHP - (wPartyMon1HP + 1)
	add hl, bc ; hl now points to max HP
	ld a, [hli]
	ld [wHPBarMaxHP+1], a
	ld a, [hl]
	ld [wHPBarMaxHP], a ; max HP stored at wHPBarMaxHP (2 bytes, big-endian)
	ld a, [wPseudoItemID]
	and a ; using Softboiled?
	jp z, .notUsingSoftboiled2
; if using softboiled
	ld hl, wHPBarMaxHP
	ld a, [hli]
	push af
	ld a, [hli]
	push af
	ld a, [hli]
	push af
	ld a, [hl]
	push af
	ld hl, wPartyMon1MaxHP
	ld a, [wWhichPokemon]
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld a, [hli]
	ld [wHPBarMaxHP + 1], a
	ld [H_DIVIDEND], a
	ld a, [hl]
	ld [wHPBarMaxHP], a
	ld [H_DIVIDEND + 1], a
	ld a, 5
	ld [H_DIVISOR], a
	ld b, 2 ; number of bytes
	call Divide ; get 1/5 of max HP of pokemon that used Softboiled
	ld bc, (wPartyMon1HP + 1) - (wPartyMon1MaxHP + 1)
	add hl, bc ; hl now points to LSB of current HP of pokemon that used Softboiled
; subtract 1/5 of max HP from current HP of pokemon that used Softboiled
	ld a, [H_QUOTIENT + 3]
	push af
	ld b, a
	ld a, [hl]
	ld [wHPBarOldHP], a
	sub b
	ld [hld], a
	ld [wHPBarNewHP], a
	ld a, [H_QUOTIENT + 2]
	ld b, a
	ld a, [hl]
	ld [wHPBarOldHP+1], a
	sbc b
	ld [hl], a
	ld [wHPBarNewHP+1], a
	coord hl, 4, 1
	ld a, [wWhichPokemon]
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes ; calculate coordinates of HP bar of pokemon that used Softboiled
	ld a, SFX_HEAL_HP
	call PlaySoundWaitForCurrent
	ld a, [hFlags_0xFFF6]
	set 0, a
	ld [hFlags_0xFFF6], a
	ld a, $02
	ld [wHPBarType], a
	predef UpdateHPBar2 ; animate HP bar decrease of pokemon that used Softboiled
	ld a, [hFlags_0xFFF6]
	res 0, a
	ld [hFlags_0xFFF6], a
	pop af
	ld b, a ; store heal amount (1/5 of max HP)
	ld hl, wHPBarOldHP + 1
	pop af
	ld [hld], a
	pop af
	ld [hld], a
	pop af
	ld [hld], a
	pop af
	ld [hl], a
	jr .addHealAmount
.notUsingSoftboiled2
	ld a, [wcf91]
	cp SODA_POP
	ld b, 60 ; Soda Pop heal amount
	jr z, .addHealAmount
	ld b, 80 ; Lemonade heal amount
	jr nc, .addHealAmount
	cp FRESH_WATER
	ld b, 50 ; Fresh Water heal amount
	jr z, .addHealAmount
	cp SUPER_POTION
	ld b, 200 ; Hyper Potion heal amount
	jr c, .addHealAmount
	ld b, 50 ; Super Potion heal amount
	jr z, .addHealAmount
	ld b, 20 ; Potion heal amount
.addHealAmount
	pop de
	pop hl
	ld a, [hl]
	add b
	ld [hld], a
	ld [wHPBarNewHP], a
	ld a, [hl]
	ld [wHPBarNewHP+1], a
	jr nc, .noCarry
	inc [hl]
	ld a, [hl]
	ld [wHPBarNewHP + 1], a
.noCarry
	push de
	inc hl
	ld d, h
	ld e, l ; de now points to current HP
	ld hl, (wPartyMon1MaxHP + 1) - (wPartyMon1HP + 1)
	add hl, de ; hl now points to max HP
	ld a, [wcf91]
	cp REVIVE
	jr z, .setCurrentHPToHalfMaxHP
	ld a, [hld]
	ld b, a
	ld a, [de]
	sub b
	dec de
	ld b, [hl]
	ld a, [de]
	sbc b
	jr nc, .setCurrentHPToMaxHp ; if current HP exceeds max HP after healing
	ld a, [wcf91]
	cp HYPER_POTION
	jr c, .setCurrentHPToMaxHp ; if using a Full Restore or Max Potion
	cp MAX_REVIVE
	jr z, .setCurrentHPToMaxHp ; if using a Max Revive
	jr .updateInBattleData
.setCurrentHPToHalfMaxHP
	dec hl
	dec de
	ld a, [hli]
	srl a
	ld [de], a
	ld [wHPBarNewHP+1], a
	ld a, [hl]
	rr a
	inc de
	ld [de], a
	ld [wHPBarNewHP], a
	dec de
	jr .doneHealingPartyHP
.setCurrentHPToMaxHp
	ld a, [hli]
	ld [de], a
	ld [wHPBarNewHP+1], a
	inc de
	ld a, [hl]
	ld [de], a
	ld [wHPBarNewHP], a
	dec de
.doneHealingPartyHP ; done updating the pokemon's current HP in the party data structure
	ld a, [wcf91]
	cp FULL_RESTORE
	jr nz, .updateInBattleData
	ld bc, wPartyMon1Status - (wPartyMon1MaxHP + 1)
	add hl, bc
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - undo brn/par stat changes for Full Restore after restoring HP in battle
	ld a, [wUsedItemOnWhichPokemon]
	ld b, a
	ld a, [wPlayerMonNumber]
	cp b ; is pokemon the item was used on active in battle?
	jr nz, .clearParBrn	;do not adjust the stats if not healing the active pokemon in battle
	push hl
	push de
	ld a, [H_WHOSETURN]
	push af
	xor a	;forcibly set it to the player's turn
	ld [H_WHOSETURN], a
	callab UndoBurnParStats	;undo brn/par stat changes
	pop af
	ld [H_WHOSETURN], a
	pop de
	pop hl
.clearParBrn
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	xor a
	ld [hl], a ; remove the status ailment in the party data
	ld [wPlayerToxicCounter], a	;clear toxic counter
.updateInBattleData
	ld h, d
	ld l, e
	pop de
	ld a, [wPlayerMonNumber]
	cp d ; is pokemon the item was used on active in battle?
	jr nz, .calculateHPBarCoords
; copy party HP to in-battle HP
	ld a, [hli]
	ld [wBattleMonHP], a
	ld a, [hld]
	ld [wBattleMonHP + 1], a
	ld a, [wcf91]
	cp FULL_RESTORE
	jr nz, .calculateHPBarCoords
	xor a
	ld [wBattleMonStatus], a ; remove the status ailment in the in-battle pokemon data
.calculateHPBarCoords
	ld hl, wOAMBuffer + $90
	ld bc, 2 * SCREEN_WIDTH
	inc d
.calculateHPBarCoordsLoop
	add hl, bc
	dec d
	jr nz, .calculateHPBarCoordsLoop
	jr .doneHealing
.healingItemNoEffect
	call ItemUseNoEffect
	jp .done
.doneHealing
	ld a, [wPseudoItemID]
	and a ; using Softboiled?
	jr nz, .skipRemovingItem ; no item to remove if using Softboiled
	push hl
	call RemoveUsedItem
	pop hl
.skipRemovingItem
	ld a, [wcf91]
	cp FULL_RESTORE
	jr c, .playStatusAilmentCuringSound
	cp FULL_HEAL
	jr z, .playStatusAilmentCuringSound
	ld a, SFX_HEAL_HP
	call PlaySoundWaitForCurrent
	ld a, [hFlags_0xFFF6]
	set 0, a
	ld [hFlags_0xFFF6], a
	ld a, $02
	ld [wHPBarType], a
	predef UpdateHPBar2 ; animate the HP bar lengthening
	ld a, [hFlags_0xFFF6]
	res 0, a
	ld [hFlags_0xFFF6], a
	ld a, REVIVE_MSG
	ld [wPartyMenuTypeOrMessageID], a
	ld a, [wcf91]
	cp REVIVE
	jr z, .showHealingItemMessage
	cp MAX_REVIVE
	jr z, .showHealingItemMessage
	ld a, POTION_MSG
	ld [wPartyMenuTypeOrMessageID], a
	jr .showHealingItemMessage
.playStatusAilmentCuringSound
	ld a, SFX_HEAL_AILMENT
	call PlaySoundWaitForCurrent
.showHealingItemMessage
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	call ClearScreen
	dec a
	ld [wUpdateSpritesEnabled], a
	call RedrawPartyMenu ; redraws the party menu and displays the message
	ld a, 1
	ld [H_AUTOBGTRANSFERENABLED], a
	ld c, 50
	call DelayFrames
	call WaitForTextScrollButtonPress
	jr .done
.canceledItemUse
	xor a
	ld [wActionResultOrTookBattleTurn], a ; item use failed
	pop af
	pop af
.done
	ld a, [wPseudoItemID]
	and a ; using Softboiled?
	ret nz ; if so, return
	call GBPalWhiteOut
	call z, RunDefaultPaletteCommand
	ld a, [wIsInBattle]
	and a
	ret nz
	jp ReloadMapData
.useVitamin
	push hl
	ld a, [hl]
	ld [wd0b5], a
	ld [wPokedexNum], a
	ld bc, wPartyMon1Level - wPartyMon1
	add hl, bc ; hl now points to level
	ld a, [hl] ; a = level
	ld [wCurEnemyLVL], a ; store level
	call GetMonHeader
	push de
	ld a, d
	ld hl, wPartyMonNicks
	call GetPartyMonName
	pop de
	pop hl
	ld a, [wcf91]
	cp RARE_CANDY
	jp z, .useRareCandy
	push hl		;push wPartyMonX
		
	jp UseCustomMedicine	;joenote - custom medicine items (m_gene and BERSERK_ADN)
.no_custom_medicine

	call VitaminLevelCheck
	push af
	
	ld a, [wcf91]	;joenote - 'A' might get clobbered by UseCustomMedicine, so reload wcf91
	sub HP_UP
	add a
	ld bc, wPartyMon1HPExp - wPartyMon1
	add hl, bc
	add l
	ld l, a
	jr nc, .noCarry2
	inc h
.noCarry2
	pop af
	jr c, .e4notbeaten		;apply vitamin limiter of less than the level threshold
	CheckEvent EVENT_ELITE_4_BEATEN	;joenote - has elite 4 been beaten?
	jr z, .e4notbeaten 	;if not, apply the vitamin limiter

	;else remove the vitamin limiter
	ld a, 10
	ld b, a
	call CheckMaxStatExp
	jr c, .vitaminNoEffect ; if stat exp was already at 65535, then can't add any more

	ld a, [hl] ; a = MSB of stat experience of the appropriate stat
	add b ; add 2560 (256 * 10) stat experience
	jr nc, .noCarry3	;if there is an overflow, load 65535 stat exp
	ld a, $ff
	inc hl
	ld [hld], a
	jr .noCarry3
	
.e4notbeaten
	ld a, 10
	ld b, a
	ld a, [hl] ; a = MSB of stat experience of the appropriate stat
	cp 100 ; is there already at least 25600 (256 * 100) stat experience?
	jr nc, .vitaminNoEffect ; if so, vitamins can't add any more
	add b ; add 2560 (256 * 10) stat experience
;	jr nc, .noCarry3 ; a carry should be impossible here, so this will always jump
;	ld a, 255
.noCarry3
	ld [hl], a
	pop hl		;pop wPartyMonX
	call .recalculateStats
	ld hl, VitaminText
	ld a, [wcf91]
	sub HP_UP - 1
	ld c, a
.statNameLoop ; loop to get the address of the name of the stat the vitamin increases
	dec c
	jr z, .gotStatName
.statNameInnerLoop
	ld a, [hli]
	ld b, a
	ld a, $50
	cp b
	jr nz, .statNameInnerLoop
	jr .statNameLoop
.gotStatName
	ld de, wcf4b
	ld bc, 10
	call CopyData ; copy the stat's name to wcf4b
	ld a, SFX_HEAL_AILMENT
	call PlaySound
	ld hl, VitaminStatRoseText
	call PrintText
	jp RemoveUsedItem

.vitaminNoEffect
	pop hl	;pop wPartyMonX
	ld hl, VitaminNoEffectText
	call PrintText
	jp GBPalWhiteOut

.levelMax
	pop hl	;pop wPartyMonX
	ld hl, LevelMaxText
	call PrintText
	jp GBPalWhiteOut

.recalculateStats
	push hl		;push wPartyMonX
	ld bc, wPartyMon1MaxHP - wPartyMon1
	add hl, bc ; hl now points to MSB of max HP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl		;pop wPartyMonX
	push bc
	push hl		;push wPartyMonX

	ld bc, wPartyMon1Stats - wPartyMon1
	add hl, bc
	ld d, h
	ld e, l ; de now points to stats
	ld bc, (wPartyMon1HPExp - 1) - wPartyMon1Stats
	add hl, bc ; hl = CalcStats base ptr, must be wPartyMon1HPExp - 1
	ld b, 1
	call CalcStats ; recalculate stats

	pop hl		;pop wPartyMonX
	ld bc, (wPartyMon1MaxHP + 1) - wPartyMon1
	add hl, bc ; hl now points to LSB of max HP
	pop bc
	ld a, [hld]
	sub c
	ld c, a
	ld a, [hl]
	sbc b
	ld b, a ; bc = the amount of max HP gained from leveling up
; add the amount gained to the current HP
	ld de, (wPartyMon1HP + 1) - wPartyMon1MaxHP
	add hl, de ; hl now points to LSB of current HP
	ld a, [hl]
	add c
	ld [hld], a
	ld a, [hl]
	adc b
	ld [hl], a
	ret

.useRareCandy
	push hl	;push wPartyMonX
	ld bc, wPartyMon1Level - wPartyMon1
	add hl, bc ; hl now points to level

	push hl ; store mon's level
	ld b, MAX_LEVEL
	ld a, [wGameplayOptions]
	bit BIT_GAMEPLAY_LEVEL_CAP, a
	jr z, .next1 ; no levelcaps
	; else
	callfar GetLevelCap
	ld a, [wMaxLevel]
	ld b, a
.next1
	pop hl ; retrieve mon's level
	ld a, [hl] ; a = level
	cp b ; MAX_LEVEL on normal mode else levelcap
	jr nc, .levelMax ; can't raise level above cap ; Carry is better than zero here.
	inc a
	ld [hl], a ; store incremented level
	ld [wCurEnemyLVL], a
	push hl
	push de
	ld d, a
	callab CalcExperience ; calculate experience for next level and store it at $ff96
;joenote - do not allow candy if CalcExperience capped the level
	ld a, [wCurEnemyLVL]
	cp d
	pop de
	pop hl
	jr z, .candy_continue
	dec a
	ld [hl], a
	ld [wCurEnemyLVL], a
	jr .levelMax
.candy_continue
	ld bc, wPartyMon1Exp - wPartyMon1Level
	add hl, bc ; hl now points to MSB of experience
; update experience to minimum for new level
	ld a, [hExperience]
	ld [hli], a
	ld a, [hExperience + 1]
	ld [hli], a
	ld a, [hExperience + 2]
	ld [hl], a

.returnDVMedicine

	pop hl	;pop wPartyMonX
	
	ld a, [wWhichPokemon]
	push af
	ld a, [wcf91]
	push af
	push de

	call .recalculateStats

	ld a, RARE_CANDY_MSG
	ld [wPartyMenuTypeOrMessageID], a
	call RedrawPartyMenu
	pop de
	ld a, d
	ld [wWhichPokemon], a
	ld a, e
	ld [wPokedexNum], a
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a
	call LoadMonData
	ld d, $01
	callab PrintStatsBox ; display new stats text box
	call WaitForTextScrollButtonPress ; wait for button press
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a
	predef LearnMoveFromLevelUp ; learn level up move, if any
	xor a
	ld [wForceEvolution], a
	callab TryEvolvingMon ; evolve pokemon, if appropriate
	ld a, $01
	ld [wUpdateSpritesEnabled], a
	pop af
	ld [wcf91], a
	pop af
	ld [wWhichPokemon], a
	jp RemoveUsedItem

VitaminStatRoseText:
	TX_FAR _VitaminStatRoseText
	db "@"

VitaminNoEffectText:
	TX_FAR _VitaminNoEffectText
	db "@"

LevelMaxText:
	TX_FAR _LevelCappedText
	db "@"

VitaminText:
	db "PV@"
	db "Atq@"
	db "Déf@"
	db "Vit@"
	db "Atq.Sp@"
	db "Déf.Sp@"

ItemUseBait:
	ld hl, ThrewBaitText
	call PrintText
	ld hl, wEnemyMonActualCatchRate ; catch rate
	srl [hl] ; halve catch rate
	ld a, BAIT_ANIM
	ld hl, wSafariBaitFactor ; bait factor
	ld de, wSafariEscapeFactor ; escape factor
	jr BaitRockCommon

ItemUseRock:
	ld hl, ThrewRockText
	call PrintText
	ld hl, wEnemyMonActualCatchRate ; catch rate
	ld a, [hl]
	add a ; double catch rate
	jr nc, .noCarry
	ld a, $ff
.noCarry
	ld [hl], a
	ld a, ROCK_ANIM
	ld hl, wSafariEscapeFactor ; escape factor
	ld de, wSafariBaitFactor ; bait factor

BaitRockCommon:
	ld [wAnimationID], a
	xor a
	ld [wAnimationType], a
	ld [H_WHOSETURN], a
	ld [de], a ; zero escape factor (for bait), zero bait factor (for rock)
.randomLoop ; loop until a random number less than 5 is generated
	call Random
	and 7
	cp 5
	jr nc, .randomLoop
	inc a ; increment the random number, giving a range from 1 to 5 inclusive
	
;joenote - There is a bug here. 
;		- The 1-to-5 number is always decremented when PrintSafariZoneBattleText runs.
;		- So getting a number of 1 will decrement immediately to zero and do nothing to the eating/angry state.
;		- To get an effective 1-to-5 turns, increment once more to bump the range to 2-to-6
	inc a
	
	ld b, a
	ld a, [hl]
	add b ; increase bait factor (for bait), increase escape factor (for rock)
	jr nc, .noCarry
	ld a, $ff
.noCarry
	ld [hl], a
	predef MoveAnimation ; do animation
	ld c, 70
	jp DelayFrames

ThrewBaitText:
	TX_FAR _ThrewBaitText
	db "@"

ThrewRockText:
	TX_FAR _ThrewRockText
	db "@"

; also used for Dig out-of-battle effect
ItemUseEscapeRope:
	ld a, [wIsInBattle]
	and a
	jr nz, .notUsable
	ld a, [wCurMap]
	cp INDIGO_AGATHAS_ROOM
	jr z, .notUsable
;joenote - added from pokeyellow; do not allow in Bill's house or the Fan Club
	cp BILLS_HOUSE
	jr z, .notUsable
	cp VERMILION_FAN_CLUB
	jr z, .notUsable
	ld a, [wCurMapTileset]
	ld b, a
	ld hl, EscapeRopeTilesets
.loop
	ld a, [hli]
	cp $ff
	jr z, .notUsable
	cp b
	jr nz, .loop
	ld hl, wStatusFlags6
	set 3, [hl]
	set 6, [hl]
	ld hl, wStatusFlags4
	res 4, [hl]
	ResetEvent EVENT_IN_SAFARI_ZONE
	xor a
	ld [wNumSafariBalls], a
	ld [wSafariZoneEntranceCurScript], a
	inc a
	ld [wEscapedFromBattle], a
	ld [wActionResultOrTookBattleTurn], a ; item used
	ld a, [wPseudoItemID]
	and a ; using Dig?
	ret nz ; if so, return
	call ItemUseReloadOverworldData
	ld c, 30
	call DelayFrames
	jp RemoveUsedItem
.notUsable
	jp ItemUseNotTime

EscapeRopeTilesets:
	db FOREST, CEMETERY, CAVERN, FACILITY, INTERIOR, REACTOR, VOLCANO
	db $ff ; terminator

ItemUseRepel:
	ld b, 100

ItemUseRepelCommon:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	ld a, b
	ld [wRepelRemainingSteps], a
	jp PrintItemUseTextAndRemoveItem

; handles X Accuracy item
ItemUseXAccuracy:
	ld a, [wIsInBattle]
	and a
	jp z, ItemUseInBattle ; PureRGBnote: CHANGED: text that displays when using out of battle indicates it's for use in battle
	ld hl, wPlayerBattleStatus2
	set USING_X_ACCURACY, [hl] ; X Accuracy bit
	jp PrintItemUseTextAndRemoveItem

; This function is bugged and never works. It always jumps to ItemUseNotTime.
; The Card Key is handled in a different way.
;joenote - debugging this but it's still code that goes completely unused. Commenting it all out.
ItemUseCardKey:
	jp ItemUseNotTime
;	xor a
;	ld [wDamageIntention], a
;	call GetTileAndCoordsInFrontOfPlayer
;	;ld a, [GetTileAndCoordsInFrontOfPlayer]
;	ld a, [wTileInFrontOfPlayer]	;load from the correct ram address
;	cp $18	;horizontal doors
;	jr nz, .next0
;	ld hl, CardKeyTable1
;	jr .next1
;.next0
;	cp $24	;vertical doors
;	jr nz, .next2
;	ld hl, CardKeyTable2
;	jr .next1
;.next2
;	cp $5e	;horizontal doors on silph co 11f
;	jp nz, ItemUseNotTime
;	ld hl, CardKeyTable3
;.next1
;	ld a, [wCurMap]
;	ld b, a
;.loop
;	ld a, [hli]
;	cp $ff
;	jp z, ItemUseNotTime
;	cp b
;	jr nz, .nextEntry1
;	ld a, [hli]
;	cp d
;	jr nz, .nextEntry2
;	ld a, [hli]
;	cp e
;	jr nz, .nextEntry3
;	ld a, [hl]
;	ld [wDamageIntention], a
;	jr .done
;.nextEntry1
;	inc hl
;.nextEntry2
;	inc hl
;.nextEntry3
;	inc hl
;	jr .loop
;.done
;	ld hl, ItemUseText00
;	call PrintText
;	ld hl, wStatusFlags1
;	set 7, [hl]
;	ret

; These tables are probably supposed to be door locations in Silph Co.,
; but they are unused.
; The reason there are 3 tables is unknown.

; Format:
; 00: Map ID
; 01: Y
; 02: X
; 03: ID?

;CardKeyTable1:
;	db  SAFFRON_SILPH_CO_2F,$04,$04,$00
;	db  SAFFRON_SILPH_CO_2F,$04,$05,$01
;	db  SAFFRON_SILPH_CO_4F,$0C,$04,$02
;	db  SAFFRON_SILPH_CO_4F,$0C,$05,$03
;	db  SAFFRON_SILPH_CO_7F,$06,$0A,$04
;	db  SAFFRON_SILPH_CO_7F,$06,$0B,$05
;	db  SAFFRON_SILPH_CO_9F,$04,$12,$06
;	db  SAFFRON_SILPH_CO_9F,$04,$13,$07
;	db SAFFRON_SILPH_CO_10F,$08,$0A,$08
;	db SAFFRON_SILPH_CO_10F,$08,$0B,$09
;	db $ff

;CardKeyTable2:
;	db SAFFRON_SILPH_CO_3F,$08,$09,$0A
;	db SAFFRON_SILPH_CO_3F,$09,$09,$0B
;	db SAFFRON_SILPH_CO_5F,$04,$07,$0C
;	db SAFFRON_SILPH_CO_5F,$05,$07,$0D
;	db SAFFRON_SILPH_CO_6F,$0C,$05,$0E
;	db SAFFRON_SILPH_CO_6F,$0D,$05,$0F
;	db SAFFRON_SILPH_CO_8F,$08,$07,$10
;	db SAFFRON_SILPH_CO_8F,$09,$07,$11
;	db SAFFRON_SILPH_CO_9F,$08,$03,$12
;	db SAFFRON_SILPH_CO_9F,$09,$03,$13
;	db $ff

;CardKeyTable3:
;	db SAFFRON_SILPH_CO_11F,$08,$09,$14
;	db SAFFRON_SILPH_CO_11F,$09,$09,$15
;	db $ff

ItemUsePokedoll:
	ld a, [wIsInBattle]
	dec a
	jp nz, ItemUseInBattle ; PureRGBnote: CHANGED: text that displays when using out of battle indicates it's for use in battle
	ld a, $01
	ld [wEscapedFromBattle], a
	jp PrintItemUseTextAndRemoveItem

ItemUseGuardSpec:
	ld a, [wIsInBattle]
	and a
	jp z, ItemUseInBattle ; PureRGBnote: CHANGED: text that displays when using out of battle indicates it's for use in battle
	ld hl, wPlayerBattleStatus2
	set PROTECTED_BY_MIST, [hl] ; Mist bit
	jp PrintItemUseTextAndRemoveItem

ItemUseSuperRepel:
	ld b, 200
	jp ItemUseRepelCommon

ItemUseMaxRepel:
	ld b, 250
	jp ItemUseRepelCommon

ItemUseDireHit:
	ld a, [wIsInBattle]
	and a
	jp z, ItemUseInBattle ; PureRGBnote: CHANGED: text that displays when using out of battle indicates it's for use in battle
	ld hl, wPlayerBattleStatus2
	set GETTING_PUMPED, [hl] ; Focus Energy bit
	jp PrintItemUseTextAndRemoveItem

ItemUseXStat:
	ld a, [wIsInBattle]
	and a
	jr nz, .inBattle
	call ItemUseInBattle ; PureRGBnote: CHANGED: text that displays when using out of battle indicates it's for use in battle
	ld a, 2
	ld [wActionResultOrTookBattleTurn], a ; item not used
	ret
.inBattle
	ld hl, wPlayerMoveNum
	ld a, [hli]
	push af ; save [wPlayerMoveNum]
	ld a, [hl]
	push af ; save [wPlayerMoveEffect]
	push hl
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, [wcf91]
	cp X_SP_DEF
	jr nz, .notXSpDef
	ld a, [wGameplayOptions]	;hard mode doubles the boost
	bit BIT_GAMEPLAY_HARDMODE, a
	ld a, SPECIAL_DEF_UP1_EFFECT
	jr z, .storeX_ItemEffect
	ld a, SPECIAL_DEF_UP2_EFFECT
	jr .storeX_ItemEffect
.notXSpDef
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - ;double the effect if using hard mode
	ld a, [wGameplayOptions]	;load game options
	bit BIT_GAMEPLAY_HARDMODE, a			;check battle style (bit set if hard mode)
	ld a, [wcf91]	;load item#
	jr nz, .double_effect
	
	sub X_ATTACK - ATTACK_UP1_EFFECT ;this is the normal 1x effect
	jr .storeX_ItemEffect
	
.double_effect
	sub X_ATTACK - ATTACK_UP2_EFFECT ;this is the 2x effect
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.storeX_ItemEffect
	ld [hl], a ; store player move effect
	call PrintItemUseTextAndRemoveItem
	ld a, XSTATITEM_ANIM ; X stat item animation ID
	ld [wPlayerMoveNum], a
	call LoadScreenTilesFromBuffer1 ; restore saved screen
	call Delay3
	xor a
	ld [H_WHOSETURN], a ; set turn to player's turn
	callba StatModifierUpEffect ; do stat increase move
	pop hl
	pop af
	ld [hld], a ; restore [wPlayerMoveEffect]
	pop af
	ld [hl], a ; restore [wPlayerMoveNum]
	ret

ItemUsePokeflute:
	ld a, [wIsInBattle]
	and a
	jr nz, .inBattle
; if not in battle
	call ItemUseReloadOverworldData
	ld a, [wCurMap]
	cp ROUTE_12
	jr nz, .notRoute12
	CheckEvent EVENT_BEAT_ROUTE12_SNORLAX
	jr nz, .noSnorlaxToWakeUp
; if the player hasn't beaten Route 12 Snorlax
	ld hl, Route12SnorlaxFluteCoords
	call ArePlayerCoordsInArray
	jr nc, .noSnorlaxToWakeUp
	ld hl, PlayedFluteHadEffectText
	call PrintText
	SetEvent EVENT_FIGHT_ROUTE12_SNORLAX
	ret
.notRoute12
	cp ROUTE_16
	jr nz, .noSnorlaxToWakeUp
	CheckEvent EVENT_BEAT_ROUTE16_SNORLAX
	jr nz, .noSnorlaxToWakeUp
; if the player hasn't beaten Route 16 Snorlax
	ld hl, Route16SnorlaxFluteCoords
	call ArePlayerCoordsInArray
	jr nc, .noSnorlaxToWakeUp
	ld hl, PlayedFluteHadEffectText
	call PrintText
	SetEvent EVENT_FIGHT_ROUTE16_SNORLAX
	ret
.noSnorlaxToWakeUp
; no snorlax nearby: wake up sleeping party pokemon instead
	xor a
	ld [wWereAnyMonsAsleep], a
	ld b, ~SLP & $ff
	ld hl, wPartyMon1Status
	call WakeUpEntireParty
	ld a, [wWereAnyMonsAsleep]
	and a ; was anything asleep?
	jr z, .noEffect
	ld hl, PlayedFluteHadEffectText
	call PrintText
	ld hl, FluteWokeUpText
	jp PrintText
.noEffect
	ld hl, PlayedFluteNoEffectText
	jp PrintText
.inBattle
	xor a
	ld [wWereAnyMonsAsleep], a
	ld b, ~SLP & $ff
	ld hl, wPartyMon1Status
	call WakeUpEntireParty
	ld a, [wIsInBattle]
	dec a ; is it a trainer battle?
	jr z, .skipWakingUpEnemyParty
; if it's a trainer battle
	ld hl, wEnemyMon1Status
	call WakeUpEntireParty
.skipWakingUpEnemyParty
	ld hl, wBattleMonStatus
	ld a, [hl]
	and b ; remove Sleep status
	ld [hl], a
	ld hl, wEnemyMonStatus
	ld a, [hl]

;joenote - There is an oversight here. 
;wWereAnyMonsAsleep can never get set off of a wild pokemon.
;As as result, the wrong message plays when only the wild pokemon is woken up.
;Need to check and set wWereAnyMonsAsleep here in order to fix it.
	push af
	and SLP ; is pokemon asleep?
	jr z, .notAsleep
	ld a, 1
	ld [wWereAnyMonsAsleep], a ; indicate that a pokemon had to be woken up
.notAsleep
	pop af

	and b ; remove Sleep status
	ld [hl], a
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	ld a, [wWereAnyMonsAsleep]
	and a ; were any pokemon asleep before playing the flute?
	ld hl, PlayedFluteNoEffectText
	jp z, PrintText ; if no pokemon were asleep
; if some pokemon were asleep
	ld hl, PlayedFluteHadEffectText
	call PrintText

;	ld a, [wLowHealthAlarm]
;	and $80
;joenote - more adjustments for the modified low HP alarm
	ld a, [wLowHealthTonePairs]
	bit 7, a

	jr nz, .skipMusic
	call WaitForSoundToFinish ; wait for sound to end

	ld a, SFX_POKEFLUTE_IN_BATTLE
	call PlaySound
	call WaitForSoundToFinish

.skipMusic
	ld hl, FluteWokeUpText
	jp PrintText

; wakes up all party pokemon
; INPUT:
; hl must point to status of first pokemon in party (player's or enemy's)
; b must equal ~SLP
; [wWereAnyMonsAsleep] should be initialized to 0
; OUTPUT:
; [wWereAnyMonsAsleep]: set to 1 if any pokemon were asleep
WakeUpEntireParty:
	ld de, wPartyMon2 - wPartyMon1 ; party struct is $30 bytes here, not $2C
	ld c, 6
.loop
	ld a, [hl]
	push af
	and SLP ; is pokemon asleep?
	jr z, .notAsleep
	ld a, 1
	ld [wWereAnyMonsAsleep], a ; indicate that a pokemon had to be woken up
.notAsleep
	pop af
	and b ; remove Sleep status
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	ret

; Format:
; 00: Y
; 01: X
Route12SnorlaxFluteCoords:
	db 62,9  ; one space West of Snorlax
	db 61,10 ; one space North of Snorlax
	db 63,10 ; one space South of Snorlax
	db 62,11 ; one space East of Snorlax
	db $ff ; terminator

; Format:
; 00: Y
; 01: X
Route16SnorlaxFluteCoords:
	db 12,27 ; one space East of Snorlax
	db 12,25 ; one space West of Snorlax
	db $ff ; terminator

PlayedFluteNoEffectText:
	TX_FAR _PlayedFluteNoEffectText
	db "@"

FluteWokeUpText:
	TX_FAR _FluteWokeUpText
	db "@"

PlayedFluteHadEffectText:
	TX_FAR _PlayedFluteHadEffectText
	TX_BLINK
	TX_ASM
	ld a, [wIsInBattle]
	and a
	jr nz, .done
; play out-of-battle pokeflute music
	ld a, $ff
	call PlaySound ; turn off music
	ld a, SFX_POKEFLUTE
	ld c, 0
	call PlaySound
	call PlayDefaultMusic ; start playing normal music again
.done
	jp TextScriptEnd ; end text

ItemUseCoinCase:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	ld hl, CoinCaseNumCoinsText
	jp PrintText

CoinCaseNumCoinsText:
	TX_FAR _CoinCaseNumCoinsText
	db "@"

ItemUseOldRod:
	;joenote - chooses 1 of the first 4 pokemon off the good rod list based on the current map constant
	;		-but 50% chance to hook a lvl 5 to 12 magikarp
	call FishingInit
	jp c, ItemUseNotTime
	ld a, [hJoyHeld]
	bit BIT_B_BUTTON, a
	jr nz, .magikarp
	call Random
	srl a
	jr c, .magikarp
	ld a, [wCurMap]
	and %11
	jr ItemUseGoodRod.goodRodList
.magikarp
	lb bc, 4, MAGIKARP
	ld a, $1 ; set bite
	jr RodResponse

ItemUseGoodRod:
	call FishingInit
	jp c, ItemUseNotTime
;.RandomLoop
	call Random
	cp $40 ; 25% chance of no bite
	jr c, .SetBite
	;and %11
	;cp 2
;	jr nc, .RandomLoop
;joenote - use the expanded list
	push af
	and %100
	ld b, a
	pop af
	and $1
	ld c, a
	ld a, [wCurMap]
	and %11
	or b
	add c
.goodRodList
	; choose which monster appears
	ld hl, GoodRodMons
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld b, [hl]
	inc hl
	ld c, [hl]
	and a
.SetBite
	ld a, 0
	rla
	xor 1
	jr RodResponse

INCLUDE "data/wildPokemons/good_rod.asm"

ItemUseSuperRod:
	call FishingInit
	jp c, ItemUseNotTime
	ld d, 0	;joenote - specify super rod function since ReadSuperRodData has been enhanced a bit
	predef ReadSuperRodData
	ld a, e
RodResponse:
	ld [wRodResponse], a

	dec a ; is there a bite?
	jr nz, .next
	; if yes, store level and species data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - check for shiny DV attract conditions
	push af
	push bc
	callba ShinyAttractFunction
	pop bc
	pop af
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
	ld a, 1
	ld [wMoveMissed], a
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - increase level by 0 to 7
	CheckEvent EVENT_BEAT_MISTY ; Don't increase level before Misty
	jr z, .skipIncrease

	call Random
	and %111
.skipIncrease
	add b
	ld [wCurEnemyLVL], a
	ld a, c ; species
;joenote - generate a random wild pokemon based on a seed value
	ld [wcf91], a
	predef ReplaceWildMon
	ld a, [wcf91]
	ld [wCurOpponent], a

.next
	ld hl, wWalkBikeSurfState
	ld a, [hl] ; store the value in a
	push af
	push hl
	ld [hl], 0
	callba FishingAnim
	pop hl
	pop af
	ld [hl], a
	ret

; checks if fishing is possible and if so, runs initialization code common to all rods
; unsets carry if fishing is possible, sets carry if not
FishingInit:
	ld a, [wIsInBattle]
	and a
	jr z, .notInBattle
	scf ; can't fish during battle
	ret
.notInBattle
	call IsNextTileShoreOrWater
	ret c
	ld a, [wWalkBikeSurfState]
	cp 2 ; Surfing?
	jr z, .surfing
	call ItemUseReloadOverworldData
	ld hl, ItemUseText00
	call PrintText
	ld a, SFX_HEAL_AILMENT
	call PlaySound
	ld c, 80
	call DelayFrames
	and a
	ret
.surfing
	scf ; can't fish when surfing
	ret

ItemUseOaksParcel:
	jp ItemUseNotYoursToUse

ItemUseItemfinder:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	call ItemUseReloadOverworldData
	ld a, [hJoyHeld]	;joenote - if SELECT is held while USE was chosen, then the original itemfinder is used
	bit BIT_SELECT, a
	jr nz, .original_finder
	callba HiddenItemNear_Improved	;joenote - wrote a better itemfinder with better functionality
	jr c, .print_found
	jr .print_nothing
.original_finder
	callba HiddenItemNear ; check for hidden items
.print_nothing
	ld hl, ItemfinderFoundNothingText
	jr nc, .printText ; if no hidden items
	ld c, 4
.loop
	ld a, SFX_HEALING_MACHINE
	call PlaySoundWaitForCurrent
	ld a, SFX_PURCHASE
	call PlaySoundWaitForCurrent
	dec c
	jr nz, .loop
.print_found
	ld hl, ItemfinderFoundItemText
.printText
	jp PrintText

ItemfinderFoundItemText:
	TX_FAR _ItemfinderFoundItemText
	db "@"

ItemfinderFoundNothingText:
	TX_FAR _ItemfinderFoundNothingText
	db "@"

ItemUsePPUp:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime

ItemUsePPRestore:
	ld a, [wWhichPokemon]
	push af
	ld a, [wcf91]
	ld [wPPRestoreItem], a
	push af ; keep the item ID: the party menu overwrites wcf91 with the species
.chooseMon
	xor a
	ld [wUpdateSpritesEnabled], a
	ld a, USE_ITEM_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	call DisplayPartyMenu
	jr nc, .chooseMove
	jp .itemNotUsed
.chooseMove
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - in nuzlocke mode, cannot use PP items on dead pokemon
	ld a, [wWhichPokemon]
	ld [wUsedItemOnWhichPokemon], a
	callba IsPartyMonDead
	jp z, .noEffect
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, [wPPRestoreItem]
	cp ELIXER
	jp nc, .useElixir ; if Elixir or Max Elixir
	ld a, $02
	ld [wMoveMenuType], a
	ld hl, RaisePPWhichTechniqueText
	ld a, [wPPRestoreItem]
	cp ETHER ; is it a PP Up?
	jr c, .printWhichTechniqueMessage ; if so, print the raise PP message
	ld hl, RestorePPWhichTechniqueText ; otherwise, print the restore PP message
.printWhichTechniqueMessage
	call PrintText
	xor a
	ld [wPlayerMoveListIndex], a
	callab MoveSelectionMenu ; move selection menu
	ld a, 0
	ld [wPlayerMoveListIndex], a
	jr nz, .chooseMon
	ld hl, wPartyMon1Moves
	ld bc, wPartyMon2 - wPartyMon1
	call GetSelectedMoveOffset
	push hl
	ld a, [hl]
	ld [wPokedexNum], a
	call GetMoveName
	call CopyStringToCF4B ; copy name to wcf4b
	pop hl
	ld a, [wPPRestoreItem]
	cp ETHER
	jr nc, .useEther ; if Ether or Max Ether
.usePPUp
	ld bc, wPartyMon1PP - wPartyMon1Moves
	add hl, bc
	ld a, [hl] ; move PP
	cp 3 << 6 ; have 3 PP Ups already been used?
	jr c, .PPNotMaxedOut
	ld hl, PPMaxedOutText
	call PrintText
	jr .chooseMove
.PPNotMaxedOut
	ld a, [hl]
	add 1 << 6 ; increase PP Up count by 1
	ld [hl], a
	ld a, 1 ; 1 PP Up used
	ld [wPokedexNum], a
	call RestoreBonusPP ; add the bonus PP to current PP
	ld hl, PPIncreasedText
	call PrintText
.done
	pop af
	ld [wcf91], a ; restore the item ID clobbered by the party menu
	pop af
	ld [wWhichPokemon], a
	call GBPalWhiteOut
	call RunDefaultPaletteCommand
	jp RemoveUsedItem
.afterRestoringPP ; after using a (Max) Ether/Elixir
	ld a, [wWhichPokemon]
	ld b, a
	ld a, [wPlayerMonNumber]
	cp b ; is the pokemon whose PP was restored active in battle?
	jr nz, .skipUpdatingInBattleData
	
	;joenote - do not update active mon if it is transformed
	;A = B at this line
	ld a, [wPlayerBattleStatus3]
	bit 3, a ; is the mon transformed?
	ld a, b	;restore the original value of A
	jp nz, .skipUpdatingInBattleData
	
	ld hl, wPartyMon1PP
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld de, wBattleMonPP
	ld bc, 4
	call CopyData ; copy party data to in-battle data
.skipUpdatingInBattleData
	ld a, SFX_HEAL_AILMENT
	call PlaySound
	ld hl, PPRestoredText
	call PrintText
	jr .done
.useEther
	call .restorePP
	jr nz, .afterRestoringPP
	jp .noEffect
; unsets zero flag if PP was restored, sets zero flag if not
; however, this is bugged for Max Ethers and Max Elixirs (see below)
.restorePP
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a
	call GetMaxPP
	ld hl, wPartyMon1Moves
	ld bc, wPartyMon2 - wPartyMon1
	call GetSelectedMoveOffset
	ld bc, wPartyMon1PP - wPartyMon1Moves
	add hl, bc ; hl now points to move's PP
	ld a, [wMaxPP]
	ld b, a
	ld a, [wPPRestoreItem]
	cp MAX_ETHER
	jr z, .fullyRestorePP
	ld a, [hl] ; move PP
	and %00111111 ; lower 6 bit bits store current PP
	cp b ; does current PP equal max PP?
	ret z ; if so, return
	add 10 ; increase current PP by 10
; b holds the max PP amount and b will hold the new PP amount.
; So, if the new amount meets or exceeds the max amount,
; cap the amount to the max amount by leaving b unchanged.
; Otherwise, store the new amount in b.
	cp b ; does the new amount meet or exceed the maximum?
	jr nc, .storeNewAmount
	ld b, a
.storeNewAmount
	ld a, [hl] ; move PP
	and %11000000 ; PP Up counter bits
	add b
	ld [hl], a
	ret
.fullyRestorePP
	ld a, [hl] ; move PP
; Note that this code has a bug. It doesn't mask out the upper two bits, which
; are used to count how many PP Ups have been used on the move. So, Max Ethers
; and Max Elixirs will not be detected as having no effect on a move with full
; PP if the move has had any PP Ups used on it.
;joenote - fixing this
	and %00111111 ; lower 6 bit bits store current PP
	cp b ; does current PP equal max PP?
	ret z
	jr .storeNewAmount
.useElixir
; decrement the item ID so that ELIXER becomes ETHER and MAX_ELIXER becomes MAX_ETHER
	ld hl, wPPRestoreItem
	dec [hl]
	dec [hl]
	xor a
	ld hl, wCurrentMenuItem
	ld [hli], a
	ld [hl], a ; zero the counter for number of moves that had their PP restored
	ld b, 4
; loop through each move and restore PP
.elixirLoop
	push bc
	ld hl, wPartyMon1Moves
	ld bc, wPartyMon2 - wPartyMon1
	call GetSelectedMoveOffset
	ld a, [hl]
	and a ; does the current slot have a move?
	jr z, .nextMove
	call .restorePP
	jr z, .nextMove
; if some PP was restored
	ld hl, wTileBehindCursor ; counter for number of moves that had their PP restored
	inc [hl]
.nextMove
	ld hl, wCurrentMenuItem
	inc [hl]
	pop bc
	dec b
	jr nz, .elixirLoop
	ld a, [wTileBehindCursor]
	and a ; did any moves have their PP restored?
	jp nz, .afterRestoringPP
.noEffect
	call ItemUseNoEffect
.itemNotUsed
	call GBPalWhiteOut
	call RunDefaultPaletteCommand
	pop af
	pop af
	xor a
	ld [wActionResultOrTookBattleTurn], a ; item use failed
	ret

RaisePPWhichTechniqueText:
	TX_FAR _RaisePPWhichTechniqueText
	db "@"

RestorePPWhichTechniqueText:
	TX_FAR _RestorePPWhichTechniqueText
	db "@"

PPMaxedOutText:
	TX_FAR _PPMaxedOutText
	db "@"

PPIncreasedText:
	TX_FAR _PPIncreasedText
	db "@"

PPRestoredText:
	TX_FAR _PPRestoredText
	db "@"

; for items that can't be used from the Item menu
UnusableItem:
	jp ItemUseNotTime

ItemUseTMHM:
	ld a, [wIsInBattle]
	and a
	jp nz, ItemUseNotTime
	ld a, [wcf91]
	sub TM01_MEGA_PUNCH
	push af
	jr nc, .skipAdding
	add 55 ; if item is an HM, add 55
.skipAdding
	inc a
	ld [wPokedexNum], a
	predef TMToMove ; get move ID from TM/HM ID
	ld a, [wPokedexNum]
	ld [wMoveNum], a
	call GetMoveName
	call CopyStringToCF4B ; copy name to wcf4b
	pop af
	ld hl, BootedUpTMText
	jr nc, .printBootedUpMachineText
	ld hl, BootedUpHMText
.printBootedUpMachineText
	call PrintText
	ld hl, TeachMachineMoveText
	call PrintText
	coord hl, 14, 7
	lb bc, 8, 15
	ld a, TWO_OPTION_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; yes/no menu
	ld a, [wCurrentMenuItem]
	and a
	jr z, .useMachine
	ld a, 2
	ld [wActionResultOrTookBattleTurn], a ; item not used
	ret
.useMachine
	ld a, [wWhichPokemon]
	push af
	ld a, [wcf91]
	push af
.chooseMon
	ld hl, wcf4b
	ld de, wTempMoveNameBuffer
	ld bc, 14
	call CopyData ; save the move name because DisplayPartyMenu will overwrite it
	ld a, $ff
	ld [wUpdateSpritesEnabled], a
	ld a, TMHM_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	call DisplayPartyMenu
	push af
	ld hl, wTempMoveNameBuffer
	ld de, wcf4b
	ld bc, 14
	call CopyData
	pop af
	jr nc, .checkIfAbleToLearnMove
; if the player canceled teaching the move
	pop af
	pop af
	call GBPalWhiteOutWithDelay3
	call ClearSprites
	call RunDefaultPaletteCommand
	jp LoadScreenTilesFromBuffer1 ; restore saved screen
.checkIfAbleToLearnMove
	predef CanLearnTM ; check if the pokemon can learn the move
	push bc
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	pop bc
	ld a, c
	and a ; can the pokemon learn the move?
	jr nz, .checkIfAlreadyLearnedMove
; if the pokemon can't learn the move
	ld a, SFX_DENIED
	call PlaySoundWaitForCurrent
	ld hl, MonCannotLearnMachineMoveText
	call PrintText
	jr .chooseMon
.checkIfAlreadyLearnedMove
	callab CheckIfMoveIsKnown ; check if the pokemon already knows the move
	jr c, .chooseMon
	predef LearnMove ; teach move
	pop af
	ld [wcf91], a
	pop af
	ld [wWhichPokemon], a
	ld a, b
	and a
	ret z
	xor a
	cp c
	ret c	;treat learning a field move from a TM the same as a HM
	ld a, [wcf91]
	call IsItemHM
	ret c
	jp RemoveUsedItem

BootedUpTMText:
	TX_FAR _BootedUpTMText
	db "@"

BootedUpHMText:
	TX_FAR _BootedUpHMText
	db "@"

TeachMachineMoveText:
	TX_FAR _TeachMachineMoveText
	db "@"

MonCannotLearnMachineMoveText:
	TX_FAR _MonCannotLearnMachineMoveText
	db "@"

PrintItemUseTextAndRemoveItem:
	ld hl, ItemUseText00
	call PrintText
	ld a, SFX_HEAL_AILMENT
	call PlaySound
	call WaitForTextScrollButtonPress ; wait for button press

RemoveUsedItem:
	ld a, [wcf91]
	ld [hItemToRemoveID], a
	jpba RemoveBagItemByID

ItemUseNoEffect:
	ld hl, ItemUseNoEffectText
	jr ItemUseFailed

ItemUseNotTime:
	ld hl, ItemUseNotTimeText
	jr ItemUseFailed

ItemUseNotAllowed:
	ld hl, ItemUseNotAllowedText
	jr ItemUseFailed

; PureRGBnote: ADDED: text for items that are meant for use in battle indicating that
ItemUseInBattle:
	ld hl, ItemUseInBattleText
	jr ItemUseFailed

ItemUseNotYoursToUse:
	ld hl, ItemUseNotYoursToUseText
	jr ItemUseFailed

ThrowBallAtTrainerMon:
	call RunDefaultPaletteCommand
	call LoadScreenTilesFromBuffer1 ; restore saved screen
	call Delay3
	ld a, TOSS_ANIM
	ld [wAnimationID], a
	predef MoveAnimation ; do animation
	ld hl, ThrowBallAtTrainerMonText1
	call PrintText
	ld hl, ThrowBallAtTrainerMonText2
	call PrintText
	jr RemoveUsedItem

ThrowBallAtMewtwo:
	ld hl, ThrowBallAtMewtwoText
	jr ItemUseFailed

NoCyclingAllowedHere:
	ld hl, NoCyclingAllowedHereText
	jr ItemUseFailed

BoxFullCannotThrowBall:
	ld hl, BoxFullCannotThrowBallText
	jr ItemUseFailed

SurfingAttemptFailed:
	ld hl, NoSurfingHereText

ItemUseFailed:
	xor a
	ld [wActionResultOrTookBattleTurn], a ; item use failed
	jp PrintText

ItemUseNotTimeText:
	TX_FAR _ItemUseNotTimeText
	db "@"

ItemUseNotAllowedText:
	TX_FAR _ItemUseNotAllowedText
	db "@"

ItemUseInBattleText:
	TX_FAR _ItemUseInBattleText
	db "@"

ItemUseNotYoursToUseText:
	TX_FAR _ItemUseNotYoursToUseText
	db "@"

ItemUseNoEffectText:
	TX_FAR _ItemUseNoEffectText
	db "@"

ThrowBallAtTrainerMonText1:
	TX_FAR _ThrowBallAtTrainerMonText1
	db "@"

ThrowBallAtTrainerMonText2:
	TX_FAR _ThrowBallAtTrainerMonText2
	db "@"

ThrowBallAtMewtwoText:
	TX_FAR _ThrowBallAtMewtwoText
	db "@"

NoCyclingAllowedHereText:
	TX_FAR _NoCyclingAllowedHereText
	db "@"

NoSurfingHereText:
	TX_FAR _NoSurfingHereText
	db "@"

BoxFullCannotThrowBallText:
	TX_FAR _BoxFullCannotThrowBallText
	db "@"

;joenote - add a reminder that the box is full
BoxFullReminderTXT:
	TX_FAR _BoxIsFullReminderText
	db "@"
	
ItemUseText00:
	TX_FAR _ItemUseText001
	TX_LINE
	TX_FAR _ItemUseText002
	db "@"

GotOnBicycleText:
	TX_FAR _GotOnBicycleText1
	TX_LINE
	TX_FAR _GotOnBicycleText2
	db "@"

GotOffBicycleText:
	TX_FAR _GotOffBicycleText1
	TX_LINE
	TX_FAR _GotOffBicycleText2
	db "@"

; restores bonus PP (from PP Ups) when healing at a pokemon center
; also, when a PP Up is used, it increases the current PP by one PP Up bonus
; INPUT:
; [wWhichPokemon] = index of pokemon in party
; [wCurrentMenuItem] = index of move (when using a PP Up)
RestoreBonusPP:
	ld hl, wPartyMon1Moves
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wWhichPokemon]
	call AddNTimes
	push hl
	ld de, wNormalMaxPPList - 1
	predef LoadMovePPs ; loads the normal max PP of each of the pokemon's moves to wNormalMaxPPList
	pop hl
	ld c, wPartyMon1PP - wPartyMon1Moves
	ld b, 0
	add hl, bc ; hl now points to move 1 PP
	ld de, wNormalMaxPPList
	ld b, 0 ; initialize move counter to zero
; loop through the pokemon's moves
.loop
	inc b
	ld a, b
	cp 5 ; reached the end of the pokemon's moves?
	ret z ; if so, return
	ld a, [wUsingPPUp]
	dec a ; using a PP Up?
	jr nz, .skipMenuItemIDCheck
; if using a PP Up, check if this is the move it's being used on
	ld a, [wCurrentMenuItem]
	inc a
	cp b
	jr nz, .nextMove
.skipMenuItemIDCheck
	ld a, [hl]
	and %11000000 ; have any PP Ups been used?
	call nz, AddBonusPP ; if so, add bonus PP
.nextMove
	inc hl
	inc de
	jr .loop

; adds bonus PP from PP Ups to current PP
; 1/5 of normal max PP (capped at 7) is added for each PP Up
; INPUT:
; [de] = normal max PP
; [hl] = move PP
AddBonusPP:
	push bc
	ld a, [de] ; normal max PP of move
	ld [H_DIVIDEND + 3], a
	xor a
	ld [H_DIVIDEND], a
	ld [H_DIVIDEND + 1], a
	ld [H_DIVIDEND + 2], a
	ld a, 5
	ld [H_DIVISOR], a
	ld b, 4
	call Divide
	ld a, [hl] ; move PP
	ld b, a
	swap a
	and %00001111
	srl a
	srl a
	ld c, a ; c = number of PP Ups used
.loop
	ld a, [H_QUOTIENT + 3]
	cp 8 ; is the amount greater than or equal to 8?
	jr c, .addAmount
	ld a, 7 ; cap the amount at 7
.addAmount
	add b
	ld b, a
	ld a, [wUsingPPUp]
	dec a ; is the player using a PP Up right now?
	jr z, .done ; if so, only add the bonus once
	dec c
	jr nz, .loop
.done
	ld [hl], b
	pop bc
	ret

; gets max PP of a pokemon's move (including PP from PP Ups)
; INPUT:
; [wWhichPokemon] = index of pokemon within party/box
; [wMonDataLocation] = pokemon source
; 00: player's party
; 01: enemy's party
; 02: current box
; 03: daycare
; 04: player's in-battle pokemon
; [wCurrentMenuItem] = move index
; OUTPUT:
; [wMaxPP] = max PP
GetMaxPP:
	ld a, [wMonDataLocation]
	and a
.readFromPartyData
	ld hl, wPartyMon1Moves
	ld bc, wPartyMon2 - wPartyMon1
	jr z, .sourceWithMultipleMon
	ld hl, wEnemyMon1Moves
	dec a
	jr z, .sourceWithMultipleMon
	ld hl, wBoxMon1Moves
	ld bc, wBoxMon2 - wBoxMon1
	dec a
	jr z, .sourceWithMultipleMon
	ld hl, wDayCareMonMoves
	dec a
	jr z, .sourceWithOneMon
;joenote - going to do some fixes to how the battle hud displays max PP for transformed and mimic'd moves
;If active mon is transformed, set the max PP to 5
	ld a, [wPlayerBattleStatus3]
	bit TRANSFORMED, a
	ld a, 5
	jr nz, .transformed	
;joenote - otherwise use party data for the battle 'mon to account for mimic's max pp
	xor a	;sets the z flag and zeros A
	jr .readFromPartyData
;	ld hl, wBattleMonMoves ; player's in-battle pokemon
.sourceWithOneMon
	call GetSelectedMoveOffset2
	jr .next
.sourceWithMultipleMon
	call GetSelectedMoveOffset
.next
	ld a, [hl]
	dec a
	push hl
	ld hl, Moves
	ld bc, MoveEnd - Moves
	call AddNTimes
	ld de, wcd6d
	ld a, BANK(Moves)
	call FarCopyData
	ld de, wcd6d + 5 ; PP is byte 5 of move data
	ld a, [de]
	ld b, a ; b = normal max PP
	pop hl
	push bc
	ld bc, wPartyMon1PP - wPartyMon1Moves ; PP offset if not player's in-battle pokemon data
;joenote - not needed since battle mon is pulling from its party data now
;	ld a, [wMonDataLocation]
;	cp 4 ; player's in-battle pokemon?
;	jr nz, .addPPOffset
;	ld bc, wBattleMonPP - wBattleMonMoves ; PP offset if player's in-battle pokemon data
.addPPOffset
	add hl, bc
	ld a, [hl] ; a = current PP
	and %11000000 ; get PP Up count
	pop bc
	or b ; place normal max PP in 6 lower bits of a
	ld h, d
	ld l, e
	inc hl ; hl = wcd73
	ld [hl], a
	xor a ; add the bonus for the existing PP Up count
	ld [wUsingPPUp], a
	call AddBonusPP ; add bonus PP from PP Ups
	ld a, [hl]
	and %00111111 ; mask out the PP Up count
.transformed
	ld [wMaxPP], a ; store max PP
	ret

GetSelectedMoveOffset:
	ld a, [wWhichPokemon]
	call AddNTimes

GetSelectedMoveOffset2:
	ld a, [wCurrentMenuItem]
	ld c, a
	ld b, 0
	add hl, bc
	ret

; confirms the item toss and then tosses the item
; INPUT:
; hl = address of inventory (either wNumBagItems or wNumBoxItems)
; [wcf91] = item ID
; [wWhichPokemon] = index of item within inventory
; [wItemQuantity] = quantity to toss
; OUTPUT:
; clears carry flag if the item is tossed, sets carry flag if not
TossItem_:
	push hl
	ld a, [wcf91]
	call IsItemHM
	pop hl
	jr c, .tooImportantToToss
	push hl
	call IsKeyItem_
	ld a, [wIsKeyItem]
	pop hl
	and a
	jr nz, .tooImportantToToss
	push hl
	ld a, [wcf91]
	ld [wPokedexNum], a
	call GetItemName
	call CopyStringToCF4B ; copy name to wcf4b
	ld hl, IsItOKToTossItemText
	call PrintText
	coord hl, 14, 7
	lb bc, 8, 15
	ld a, TWO_OPTION_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; yes/no menu
	ld a, [wMenuExitMethod]
	cp CHOSE_SECOND_ITEM
	pop hl
	scf
	ret z ; return if the player chose No
; if the player chose Yes
	push hl
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_PC
	jr z, .listRemoval ; PC box tosses are plain list removals: the bag TM table must not move
	ld a, [wcf91]
	cp TM50_SUBSTITUTE + 1
	jr nc, .listRemoval ; not a TM
	cp TM01_MEGA_PUNCH
	jr c, .listRemoval ; not a TM
	; TM toss: subtract the quantity from the TM table
	ld a, [wcf91]
	sub TM01_MEGA_PUNCH
	ld e, a
	ld d, 0
	ld hl, wBagTMQuantities
	add hl, de
	ld a, [wItemQuantity]
	ld b, a
	ld a, [hl]
	sub b
	jr nc, .tmQtyStored
	xor a ; never store below zero
.tmQtyStored
	ld [hl], a
	jr .removalDone
.listRemoval
	ld a, [wWhichPokemon]
	call RemoveItemFromInventory
.removalDone
	ld a, [wcf91]
	ld [wPokedexNum], a
	call GetItemName
	call CopyStringToCF4B ; copy name to wcf4b
;;;;;;;;;; PureRGBnote: ADDED: sound effect when throwing away an item
	ld a, SFX_TELEPORT_ENTER_2
	call PlaySound
;;;;;;;;;;
	ld hl, ThrewAwayItemText
	call PrintText
	pop hl
	and a
	ret
.tooImportantToToss
	push hl
	ld hl, TooImportantToTossText
	call PrintText
	pop hl
	scf
	ret

ThrewAwayItemText:
	TX_FAR _ThrewAwayItemText
	db "@"

IsItOKToTossItemText:
	TX_FAR _IsItOKToTossItemText
	db "@"

TooImportantToTossText:
	TX_FAR _TooImportantToTossText
	db "@"

; checks if an item is a key item
; INPUT:
; [wcf91] = item ID
; OUTPUT:
; [wIsKeyItem] = result
; 00: item is not key item
; 01: item is key item
IsKeyItem_:
	ld a, $01
	ld [wIsKeyItem], a
	ld a, [wcf91]
	cp HM01_CUT ; is the item an HM or TM?
	jr nc, .checkIfItemIsHM
; if the item is not an HM or TM
	push af
	ld hl, KeyItemBitfield
	ld de, wBuffer
	ld bc, 15 ; only 11 bytes are actually used
	call CopyData
	pop af
	dec a
	ld c, a
	ld hl, wBuffer
	ld b, FLAG_TEST
	predef FlagActionPredef
	ld a, c
	and a
	ret nz
.checkIfItemIsHM
	ld a, [wcf91]
	call IsItemHM
	ret c
	xor a
	ld [wIsKeyItem], a
	ret

INCLUDE "data/items/key_items.asm"

SendNewMonToBox:
	ld de, wNumInBox
	ld a, [de]
	inc a
	ld [de], a
	ld a, [wcf91]
	ld [wd0b5], a
	ld c, a
.asm_e7b1
	inc de
	ld a, [de]
	ld b, a
	ld a, c
	ld c, b
	ld [de], a
	cp $ff
	jr nz, .asm_e7b1
	call GetMonHeader
	ld hl, wBoxMonOT
	ld bc, NAME_LENGTH
	ld a, [wNumInBox]
	dec a
	jr z, .asm_e7ee
	dec a
	call AddNTimes
	push hl
	ld bc, NAME_LENGTH
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld a, [wNumInBox]
	dec a
	ld b, a
.asm_e7db
	push bc
	push hl
	ld bc, NAME_LENGTH
	call CopyData
	pop hl
	ld d, h
	ld e, l
	ld bc, -NAME_LENGTH
	add hl, bc
	pop bc
	dec b
	jr nz, .asm_e7db
.asm_e7ee
	ld hl, wPlayerName
	ld de, wBoxMonOT
	ld bc, NAME_LENGTH
	call CopyData
	ld a, [wNumInBox]
	dec a
	jr z, .asm_e82a
	ld hl, wBoxMonNicks
	ld bc, NAME_LENGTH
	dec a
	call AddNTimes
	push hl
	ld bc, NAME_LENGTH
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld a, [wNumInBox]
	dec a
	ld b, a
.asm_e817
	push bc
	push hl
	ld bc, NAME_LENGTH
	call CopyData
	pop hl
	ld d, h
	ld e, l
	ld bc, -NAME_LENGTH
	add hl, bc
	pop bc
	dec b
	jr nz, .asm_e817
.asm_e82a
	ld hl, wBoxMonNicks
	ld a, NAME_MON_SCREEN
	ld [wNamingScreenType], a
	predef AskName
	ld a, [wNumInBox]
	dec a
	jr z, .asm_e867
	ld hl, wBoxMons
	ld bc, wBoxMon2 - wBoxMon1
	dec a
	call AddNTimes
	push hl
	ld bc, wBoxMon2 - wBoxMon1
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld a, [wNumInBox]
	dec a
	ld b, a
.asm_e854
	push bc
	push hl
	ld bc, wBoxMon2 - wBoxMon1
	call CopyData
	pop hl
	ld d, h
	ld e, l
	ld bc, wBoxMon1 - wBoxMon2
	add hl, bc
	pop bc
	dec b
	jr nz, .asm_e854
.asm_e867
	ld a, [wEnemyMonLevel]
	ld [wEnemyMonBoxLevel], a
	ld hl, wEnemyMon
	ld de, wBoxMon1
	ld bc, wEnemyMonStatExpPad - wEnemyMon ; copy species through moves only
	call CopyData
	ld hl, wPlayerID
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de
	push de
	ld a, [wCurEnemyLVL]
	ld d, a
	callab CalcExperience
	pop de
	ld a, [hExperience]
	ld [de], a
	inc de
	ld a, [hExperience + 1]
	ld [de], a
	inc de
	ld a, [hExperience + 2]
	ld [de], a
	inc de
	xor a
	ld b, NUM_STATS * 2
.asm_e89f
	ld [de], a
	inc de
	dec b
	jr nz, .asm_e89f
	ld hl, wEnemyMonDVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld hl, wEnemyMonPP
	ld b, NUM_MOVES
.asm_e8b1
	ld a, [hli]
	inc de
	ld [de], a
	dec b
	jr nz, .asm_e8b1
	ret

	
; checks if the tile in front of the player is a shore or water tile
; used for surfing and fishing
; unsets carry if it is, sets carry if not
IsNextTileShoreOrWater:
	ld a, [wCurMapTileset]
	ld hl, WaterTilesets
	ld de, 1
	call IsInArray ; does the current map allow surfing?
	jr nc, WaterTileSetIsNextTileShoreOrWater.notShoreOrWater
	; fall through
WaterTileSetIsNextTileShoreOrWater::
	ld a, [wCurMapTileset]
	cp CAVERN ; PureRGBnote: ADDED: fixes an issue with the unused tiles in the cavern tileset causing surf incorrectly (they are used now)
	jr z, .cavern
	cp SHIP_PORT ; Vermilion Dock tileset
	jr z, .skipShoreTiles ; if it's the Vermilion Dock tileset
	cp SHIP ; SS Anne tileset
	jr z, .skipShoreTiles
	ld a, [wTileInFrontOfPlayer] ; tile in front of player
	cp $48 ; eastern shore tile in Safari Zone
	jr z, .shoreOrWater
	cp $32 ; usual eastern shore tile
	jr z, .shoreOrWater
.skipShoreTiles
	ld a, [wTileInFrontOfPlayer]
	cp $14 ; water tile
	jr z, .shoreOrWater
.notShoreOrWater
	scf
	ret
.shoreOrWater
	and a
	ret
.cavern
	ld a, [wCurMap]
	cp SEAFOAM_ISLANDS_B3F
	jr z, .currentTiles
	cp SEAFOAM_ISLANDS_B4F
	jr z, .currentTiles
	jr .skipShoreTiles
.currentTiles
	; seafoam islands has water current tiles
	ld a, [wTileInFrontOfPlayer]
	cp $30
	jr z, .shoreOrWater
	cp $3B
	jr z, .shoreOrWater
	cp $42
	jr z, .shoreOrWater
	cp $43
	jr z, .shoreOrWater
	jr .skipShoreTiles

; tilesets with water
WaterTilesets:
	db OVERWORLD, FOREST, GYM, SHIP, SHIP_PORT, CAVERN, FACILITY, PLATEAU, ALPHA
	db $ff ; terminator

; reloads map view and processes sprite data
; for items that cause the overworld to be displayed
ItemUseReloadOverworldData:
	call LoadCurrentMapView
; The reload replaced the item list screen: end any icon session now.
; There is no frame left to erase, but the borrowed palette slot must
; go back to the overworld colors before the item message prints,
; like EraseItemIcon does on the menu exit paths
	ld a, [wItemIconState]
	and a
	jr z, .noIconSession
	xor a
	ld [wItemIconState], a
	callba ForceEnhancedBGPPalRefill
.noIconSession
;GBCNote - for enhanced GBC color
;makes it so that the vBGMap1 space gets updated for the side menu going away
	call DelayFrame
	callba MakeAndTransferOverworldBGMapAttributes_OpenText

	call UpdateSprites
	jp DelayFrame	;joenote - need to make sure OAM data gets updated too

; area location flags used by the pokedex area function (wMonAreaTypeFlags)
BIT_HAS_LAND_LOCATIONS EQU 0
BIT_HAS_WATER_LOCATIONS EQU 1
BIT_HAS_OLD_ROD_LOCATIONS EQU 2
BIT_HAS_GOOD_ROD_LOCATIONS EQU 3
BIT_HAS_SUPER_ROD_LOCATIONS EQU 4

; creates a list at wBuffer of maps where the mon in [wPokedexNum] can be found on land.
; this is used by the pokedex to display locations the mon can be found on the map.
FindLandLocationsOfMon:
	ld a, [wPokedexNum]
	push af
	predef LookupWildRandomMon ;joenote - adjusted to show locations of randomized wild mons
	ld b, 0
	jr FindLandOrWaterLocationsOfMon

; creates a list at wBuffer of maps where the mon in [wPokedexNum] can be found in the water.
FindWaterLocationsOfMon:
	ld a, [wPokedexNum]
	push af
	predef LookupWildRandomMon ;joenote - adjusted to show locations of randomized wild mons
	ld b, 1
FindLandOrWaterLocationsOfMon:
; input b = which kind of locations to find (0 = land, 1 = water)
	ld hl, WildDataPointers
	ld de, wBuffer
	ld c, 0
.loop
	inc hl
	ld a, [hld]
	inc a
	jr z, .done ; if at list terminator of jump table, end search
	push hl ; push list of maps
	ld a, [hli]
	ld h, [hl]
	ld l, a ; deref current map's list of pokemon into hl
	ld a, b
	and a
	jr nz, .water
	ld a, [hli]
	and a ; first byte is >0 if we have grass encounters in this map
	call nz, CheckMapForMon ; land
	jr .doneCheck
.water
	ld a, [hli]
	and a
	jr z, .noGrassMons ; this map has no grass encounters if the first byte is 0
	; skip past the grass encounters to the water mons
	push bc
	ld a, $a
	add a
	ld b, 0
	ld c, a
	add hl, bc
	pop bc
.noGrassMons
	ld a, [hli]
	and a ; first byte is >0 if we have water encounters in this map
	call nz, CheckMapForMon ; water
.doneCheck
	pop hl ; get back list of maps
	inc hl
	inc hl ; go to the next one
	inc c
	jr .loop
.done
	ld a, $ff ; list terminator
	ld [de], a
	pop af
	ld [wPokedexNum], a
	ret

CheckMapForMon:
; adds the map index in c to the list at de if the mon in [wPokedexNum]
; is in this map's encounter table (at most one entry per map)
	inc hl
	push bc
	ld b, $a
.loop
	ld a, [wPokedexNum]
	cp [hl]
	jr nz, .nextEntry
	cp MEW
	jr z, .nextEntry ;joenote - don't reveal MEW on accident
.match
	ld a, c
	ld [de], a
	inc de
	pop bc
	ret ; the mon was found, so end the search to avoid listing the map twice
.nextEntry
	inc hl
	inc hl
	dec b
	jr nz, .loop
	dec hl
	pop bc
	ret

; sets bits 0-1 of wMonAreaTypeFlags if the mon in [wPokedexNum]
; can be found on land or in the water
CheckHasLandWaterLocations:
	ld a, [wPokedexNum]
	push af
	predef LookupWildRandomMon ;joenote - adjusted to show locations of randomized wild mons
	ld hl, WildDataPointers
	ld c, 0
.loop
	inc hl
	ld a, [hld]
	inc a
	jr z, .done ; if we reached the end of the list of maps
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	and a
	jr z, .noGrassMons
	push hl
	call CheckMapForMonMatch ; land
	call c, .setLand
	pop hl
	; seek to the start of the water mons
	push bc
	ld a, $a
	add a
	ld b, 0
	ld c, a
	add hl, bc
	pop bc
.noGrassMons
	ld a, [hli]
	and a
	call nz, CheckMapForMonMatch ; water
	call c, .setWater
	pop hl
	ld a, [wMonAreaTypeFlags]
	and %11
	cp %11
	jr z, .done ; if we marked both flags we can exit this subroutine early
	inc hl
	inc hl
	inc c
	jr .loop
.setLand
	ld a, [wMonAreaTypeFlags]
	set BIT_HAS_LAND_LOCATIONS, a
	ld [wMonAreaTypeFlags], a
	ret
.setWater
	ld a, [wMonAreaTypeFlags]
	set BIT_HAS_WATER_LOCATIONS, a
	ld [wMonAreaTypeFlags], a
	ret
.done
	pop af
	ld [wPokedexNum], a
	ret

CheckMapForMonMatch:
; sets the carry if the mon in [wPokedexNum] is in this map's encounter table
	inc hl
	ld b, $a
.loop
	ld a, [wPokedexNum]
	cp [hl]
	jr nz, .nextEntry
	cp MEW
	jr z, .nextEntry ;joenote - don't reveal MEW on accident
	inc hl
	scf
	ret
.nextEntry
	inc hl
	inc hl
	dec b
	jr nz, .loop
	dec hl
	and a
	ret

; sets bits 2-3 of wMonAreaTypeFlags if the mon in [wPokedexNum]
; can be fished with the old rod or the good rod (their lists are global)
CheckHasRodLocations:
	ld a, [wPokedexNum]
	push af
	predef LookupWildRandomMon ;joenote - adjusted to show locations of randomized wild mons
	ld a, [wPokedexNum]
	cp MAGIKARP ; the old rod hooks a Magikarp 50% of the time on any water
	jr nz, .checkOldRod
	ld hl, wMonAreaTypeFlags
	set BIT_HAS_OLD_ROD_LOCATIONS, [hl]
	jr .done
.checkOldRod
	ld b, a
	ld hl, GoodRodMons + 1 ; the species bytes are at the odd offsets
	ld c, 4 ; the old rod only picks among the first 4 entries
.oldRodLoop
	ld a, [hli]
	inc hl
	cp b
	jr z, .hasOldRod
	dec c
	jr nz, .oldRodLoop
	ld c, 5 ; the expanded good rod list has 9 entries, so check the remaining ones
.goodRodLoop
	ld a, [hli]
	inc hl
	cp b
	jr z, .hasGoodRod
	dec c
	jr nz, .goodRodLoop
	jr .done
.hasOldRod
	ld hl, wMonAreaTypeFlags
	set BIT_HAS_OLD_ROD_LOCATIONS, [hl]
	; fall through: the good rod also picks among the first 4 entries
.hasGoodRod
	ld hl, wMonAreaTypeFlags
	set BIT_HAS_GOOD_ROD_LOCATIONS, [hl]
.done
	pop af
	ld [wPokedexNum], a
	ret

; creates a list at wBuffer of maps where the mon in [wPokedexNum]
; can be fished with the super rod
FindSuperRodLocationsOfMon:
	ld a, [wPokedexNum]
	push af
	predef LookupWildRandomMon ;joenote - adjusted to show locations of randomized wild mons
	ld hl, WildDataPointers
	ld de, wBuffer
	ld c, 0
.loop
	inc hl
	ld a, [hld]
	inc a
	jr z, .done
	ld a, [wCurMap]
	push af
	ld a, c
	ld [wCurMap], a
	push de
	ld a, [wPokedexNum]
	ld d, a
	push bc
	push hl
	predef ReadSuperRodData
	pop hl
	pop bc
	ld a, d
	and a
	pop de
	jr nz, .nextMap
	ld a, c
	ld [de], a
	inc de
.nextMap
	pop af
	ld [wCurMap], a
	inc hl
	inc hl
	inc c
	jr .loop
.done
	ld a, $ff ; list terminator
	ld [de], a
	pop af
	ld [wPokedexNum], a
	ret

;joenote - custom medicine items
;HL points to wPartyMonxSpecies on entry and exit
;DE must be preserved
UseCustomMedicine:	
;	ld a, [wcf91]

	cp M_GENE	
	jr z, .useMGene

	cp BERSERK_ADN	
	jr z, .useBerserkADN

	jr .exit_no_usage
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;added code for the BERSERK_ADN
.useBerserkADN
	call VitaminLevelCheck
	jp c, ItemUseMedicine.vitaminNoEffect

	push hl
	ld bc, wPartyMon1HPExp - wPartyMon1
	add hl, bc ; hl now points to stat experience
	ld b, 5
	ld c, 5
.useBerserkADN_loop
	call CheckMaxStatExp
	call c, .decB
	ld a , $ff
	ld [hli], a
	ld [hli], a
	dec c
	jr nz, .useBerserkADN_loop
	ld a, b
	sub 1
	pop hl
	
	call c, .maxDVs	;if stat exp is all at max, try to max the DVs
	jp c, ItemUseMedicine.vitaminNoEffect	;no effect if everything is already at max
	jr .exit_used_meds
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;added code for the M_GENE
.useMGene
	push hl
	ld bc, wPartyMon1DVs - wPartyMon1
	add hl, bc ; hl now points to DVs
;generate new random DVs and make sure they are biased to be more than average
;make all the DVs at least 8
	call Random_BiasDV
	or $98
	ld [hli], a
	ld a, b
	or $88
	ld [hl], a
	pop hl
	;fall through
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;jump back to the original function after using an item
.exit_used_meds
	jp ItemUseMedicine.returnDVMedicine
	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;jump back to the original function after not using an item
.exit_no_usage
	jp ItemUseMedicine.no_custom_medicine

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;max out the DVs
.maxDVs	
	push hl
	ld bc, wPartyMon1DVs - wPartyMon1
	add hl, bc ; hl now points to DVs
	ld b, 2
	ld a, [hli]
	add 1
	call c, .decB
	ld a, [hld]
	add 1
	call c, .decB
	ld a, b
	sub 1
	pop hl
	ret c	;return with carry bit set if DVs are already at max
	
	push hl
	ld bc, wPartyMon1DVs - wPartyMon1
	add hl, bc ; hl now points to DVs
	ld a, $ff
	ld [hli], a
	ld [hl], a
	pop hl
	ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;general decrement for conditionals
.decB
	dec b
	ret
	
VitaminLevelCheck:
	push hl
	ld bc, wPartyMon1Level - wPartyMon1
	add hl, bc
	ld a, [hl]
	pop hl
	cp 31
	ret
	
CheckMaxStatExp:
	push de
	ld a, [hli] ; a = MSB of stat experience of the appropriate stat
	ld d, a
	ld a, [hld]	; a = LSB of stat experience of the appropriate stat
	ld e, a
	ld a, 1
	add e
	ld a, 0
	adc a, d
	pop de
	ret		;carry bit is set if there is an overflow

; registers de and hl comparison by Vortiene
; sets carry flag if DE is greater than HL. Sets zero flag if they're equal.
CompareDEHL:
	ld a, h
	sub d
	ret nz ; if carry, DE is greater, if no carry, HL is greater
; 2nd byte comparison
	ld a, l
	sub e
	ret ; if carry, DE is greater, if no carry, HL is greater, if z, they're equal

BallMultipliers:
;	db ITEM_ID, Numerator, Denominator
	db POKE_BALL   , 1, 1	; x1
	db GREAT_BALL  , 3, 2	; x1.5
	db SAFARI_BALL , 3, 2   ; x1.5
	db ULTRA_BALL  , 2, 1	; x2
	db -1 ; end
; The Master Ball will always succeed and doesn't need to have a Ball Modifier.
