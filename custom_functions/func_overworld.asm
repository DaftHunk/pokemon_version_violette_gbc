;This function is for teleporting you home from the start menu if you get stuck
SoftlockTeleport:
;make it not work for inside the cable club
;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, [wCurMap]
	cp TRADE_CENTER
	ret z
	cp COLOSSEUM
	ret z
;;;;;;;;;;;;;;;;;;;;;;;;;;;
	ld a, PALLET_TOWN
	ld [wLastBlackoutMap], a
	ld a, [wStatusFlags6]
	set 3, a 
	res 4, a 
	set 6, a 
	ld [wStatusFlags6], a
	;reset safari zone
	ResetEvent EVENT_IN_SAFARI_ZONE
	xor a
	ld [wNumSafariBalls], a
	ld [wSafariZoneEntranceCurScript], a
	;make sure player has at least 1000 money
	ld a, [wPlayerMoney]
	and a
	ret nz
	ld a, [wPlayerMoney + 1]
	cp $10
	ret nc
	ld a, $10
	ld [wPlayerMoney + 1], a
	ret

ShowDamageValues:	;joenote - toggle damage values being shown in battle
	call WaitForSoundToFinish
	CheckAndResetEvent EVENT_DEBUG_SHOW_DAMAGE_VALUES
	ld a, SFX_TURN_OFF_PC
	jr nz, .return
	SetEvent EVENT_DEBUG_SHOW_DAMAGE_VALUES
	ld a, SFX_ENTER_PC
.return
	call PlaySound	
	ret
	
ResetAllOptions: ;joenote - reset all the special options (like for patching-up)
	ld a, SFX_LEVEL_UP
	call PlaySound

	ld a, BIT_TEXT_NO_DELAY ; no delay
	ld [wLetterPrintingDelayFlags], a

	ld a, BITS_OPTIONS_TEXT_DELAY_FAST ; fast speed
	set BIT_OPTIONS_BATTLE_SHIFT, a ;joenote - SET battle style
	ld [wOptions], a

	ld a, [wGraphicOptions]
	set BIT_GRAPHIC_60_FPS, a ; 60fps
	set BIT_GRAPHIC_ENHANCED_GBC, a ; enhanced GBC colors
	ld [wGraphicOptions], a

	ld a, [wGameplayOptions]
	set BIT_GAMEPLAY_LEVEL_CAP, a ; level cap mode
	ld [wGameplayOptions], a
	
	ResetEvent EVENT_ENABLE_WILD_RANDOM_TIERS
	ResetEvent EVENT_ENABLE_NORMAL_TRAINER_RANDOMIZATION
	ResetEvent EVENT_CINNABAR_SHORE_MISSINGNO
	ResetEvent EVENT_ENABLE_ITEM_CLAUSE
	ResetEvent EVENT_ENABLE_WILD_RANDOM
	ResetEvent EVENT_LOAD_MIRROR_MATCH
	
	ResetEvent EVENT_REMATCH_DELAY
	ResetEvent EVENT_RANDOM_TRAINER
	ResetEvent EVENT_SPECIAL_SAFARI_ZONE
	ResetEvent EVENT_DEBUG_SHOW_DAMAGE_VALUES
	ret

TrainerRematch:
	xor a
	CheckEvent EVENT_REMATCH_DELAY
	jr nz, .skip_rematch_choice
	ld hl, RematchTrainerText
	call PrintText
	call NoYesChoice
	ld a, [wCurrentMenuItem]
	and a
	ret nz
.skip_rematch_choice
	ResetEvent EVENT_REMATCH_DELAY
	xor a
	ret


		
;this function handles tracking of how fast to go on or off a bike
;biking ORs with $2
;running by holding B ORs with $1
TrackRunBikeSpeed:
	xor a
	ld[wMiscsFlags2], a
	ld a, [wWalkBikeSurfState]
	dec a ; riding a bike? (0 value = TRUE)
	call z, IsRidingBike
	ld a, [hJoyHeld]
	and B_BUTTON	;holding B to speed up? (non-zero value = TRUE)
	call nz, IsRunning	;joenote - make holding B do double-speed while walking/surfing/biking
	ld a, [wMovementFlags]
	bit 7, a
	call nz, IsSpinArrow	;player sprite spinning due to spin tiles (Rocket hideout / Viridian Gym)
	ld a, [wMiscsFlags2]
	cp 2	;is biking without speedup being done?
	jr z, .skip	;if not make the states a value from 1 to 4 (excluding biking without speedup, which needs to be 2)
	inc a	
.skip
	ld[wMiscsFlags2], a
	ret
IsRidingBike:
	ld a, [wMiscsFlags2]
	or $2
	ld[wMiscsFlags2], a
	ret
IsRunning:
IsSpinArrow:
	ld a, [wMiscsFlags2]
	or $1
	ld[wMiscsFlags2], a
	ret

;joenote - allows for using HMs on the overworld with just a button press
;SELECT: rod if facing water, flash if the map is dark, otherwise bike
CheckForSmartHMuse:
	callba GetTileAndCoordsInFrontOfPlayer
	callba IsNextTileShoreOrWater	;unsets carry if player is facing water or shore
	jr c, .nofishing
	ld hl, TilePairCollisionsWater
	call CheckForTilePairCollisions
	jr c, .nofishing
	;are rods in the bag?
	ld b, SUPER_ROD
	push bc
	call IsItemInBag
	pop bc
	jr nz, .start
	ld b, GOOD_ROD
	push bc
	call IsItemInBag
	pop bc
	jr nz, .start
	ld b, OLD_ROD
	push bc
	call IsItemInBag
	pop bc
	jr nz, .start
.nofishing
	;flash if the map is dark: flag the map script so it plays the light-up animation
	ld a, [wObtainedBadges]
	bit BIT_BOULDERBADGE, a ; does the player have the Boulder Badge?
	jr z, .noflash
	ld a, [wMapPalOffset]
	and a
	jr z, .noflash
	ld c, FLASH
	call PartyMoveTest
	jr z, .noflash
	;print the flash message like the party menu does
	ld a, 1
	ld [wAutoTextBoxDrawingControl], a
	callba DisplayTextIDInit
	ld hl, FlashFieldMoveText
	call PrintText
	;close the text box
	ld a, $FF
	ld [hSpriteIndexOrTextID], a
	call DisplayTextID
	ld hl, wStatusFlags2
	set 7, [hl] ; the map script plays the light-up animation
	jp .return
.noflash
	;do nothing if forced to ride bike
	ld a, [wStatusFlags6]
	bit 5, a
	jp nz, .return
	;else check if bike is in bag
	ld b, BICYCLE
	push bc
	call IsItemInBag
	pop bc
	jr z, .return
.start
	push bc
	;initialize a text box without drawing anything special
	ld a, 1
	ld [wAutoTextBoxDrawingControl], a
	callba DisplayTextIDInit
	pop bc
	;determine item to use
	ld a, b
	ld [wcf91], a	;load item to be used
	ld [wPokedexNum], a	;load item so its name can be grabbed
	call GetItemName	;get the item name into de register
	call CopyStringToCF4B ; copy name from de to wcf4b so it shows up in text
	call UseItem	;use the item
	;use $ff value loaded into hSpriteIndexOrTextID to make DisplayTextID display nothing and close any text
	ld a, $FF
	ld [hSpriteIndexOrTextID], a
	call DisplayTextID
.return
	ret

;A button field moves: cut if facing a tree, surf if facing water, truck strength
TryAFieldMoveOverworld:
	callba GetTileAndCoordsInFrontOfPlayer
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;check for cut
	ld a, [wObtainedBadges]
	bit BIT_CASCADEBADGE, a ; does the player have the Cascade Badge?
	jr z, .nocut
	;does a party 'mon have CUT?
	ld c, CUT
	call PartyMoveTest
	jr z, .nocut
	;only cut when facing a cuttable tile
	callba CheckCutTile
	jr nz, .nocut
	;run the overworld-safe cut pieces (the UsedCut predef assumes the
	;party menu context and whites out the screen from here)
	ld a, $ff
	ld [wUpdateSpritesEnabled], a
	callba InitCutAnimOAM
	ld de, CutTreeBlockSwaps
	callba ReplaceTreeTileBlock
	callba RedrawMapView
	callba UsedCut.common
	callba RedrawMapView
	jp .return
.nocut
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;check for surfing
	ld a, [wObtainedBadges]
	bit BIT_SOULBADGE, a ; does the player have the Soul Badge?
	jp z, .nosurf
	ld a, [wWalkBikeSurfState]
	ld [wWalkBikeSurfStateCopy], a
	cp 2 ; is the player already surfing?
	jp z, .nosurf
	;surfing not allowed if forced to ride bike
	ld a, [wStatusFlags6]
	bit 5, a
	jp nz, .nosurf
	;load a 1 into wActionResultOrTookBattleTurn as a marker that we are checking surf from this function
	ld a, $01
	ld [wActionResultOrTookBattleTurn], a
	callba IsSurfingAllowed
	xor a
	ld [wActionResultOrTookBattleTurn], a
	;now check bit to see of surfing allowed
	ld hl, wStatusFlags1
	bit 1, [hl]
	res 1, [hl]
	jp z, .nosurf
	callba IsNextTileShoreOrWater	;unsets carry if player is facing water or shore
	jr c, .nosurf
	ld hl, TilePairCollisionsWater
	call CheckForTilePairCollisions2 ; refresh wTilePlayerStandingOn first (it can be stale)
	jr c, .nosurf
	xor a
	ld [hSpriteIndexOrTextID], a
	call IsSpriteInFrontOfPlayer	; check with talking range in pixels (normal range of $10)
	res 7, [hl]
	ld a, [hSpriteIndexOrTextID]
	and a ; is there a sprite in the way?
	jr nz, .nosurf
	;is the surfboard in the bag?
	ld b, SURFBOARD
	call IsItemInBag
	jr nz, .beginsurfing
	;check if a party member has surf
	ld c, SURF
	call PartyMoveTest
	jp z, .nosurf
.beginsurfing
	;we can now initiate surfing
	ld hl, wStatusFlags5
	set 7, [hl]
	ld a, 2
	ld [wWalkBikeSurfState], a ; change player state to surfing
	;update sprites
	call LoadPlayerSpriteGraphics
	call PlayDefaultMusic ; play surfing music
	;move player forward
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
	jp .return
.nosurf
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;check for the truck on Vermilion dock (it is not a sprite, so A on it reaches here)
	ld a, [wCurMap]
	cp VERMILION_DOCK
	jp nz, .return
	;the truck can only be moved before Mew is found
	CheckEventHL EVENT_FOUND_MEW
	jp nz, .return
	;the player stands at 22,0 facing left to push the truck
	ld hl, wYCoord
	ld a, [hli]
	and a
	jp nz, .return
	ld a, [hl]
	cp 22
	jp nz, .return
	ld a, [wSpriteStateData1 + 2] ; player's sprite facing direction
	cp SPRITE_FACING_LEFT
	jp nz, .return
	;open a text box so the strength text can print, then check strength
	ld a, 1
	ld [wAutoTextBoxDrawingControl], a
	callba DisplayTextIDInit
	call CheckBoulderStrength
	;use $ff value loaded into hSpriteIndexOrTextID to make DisplayTextID display nothing and close any text
	ld a, $FF
	ld [hSpriteIndexOrTextID], a
	call DisplayTextID
.return
	ret


;A on a boulder (BoulderText) or on the truck: activate strength
CheckBoulderStrength:
	ld a, [wStatusFlags1]
	bit 0, a ; is Strength already active?
	jr nz, .boulderActive
	ld a, [wObtainedBadges]
	bit BIT_RAINBOWBADGE, a ; does the player have the Rainbow Badge?
	jr z, .noStrength
	ld c, STRENGTH
	call PartyMoveTest
	jr z, .noStrength
	;a = party position: get the species for the cry and the nickname for the text
	push af
	ld hl, wPartyMon1Species
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld a, [hl]
	ld [wcf91], a
	pop af
	ld [wWhichPokemon], a
	ld hl, wPartyMonNicks
	call GetPartyMonName ; copies the nickname to wcd6d
	predef PrintStrengthTxt
	ret
.noStrength
	ld hl, BoulderNoStrengthText
	jp PrintText
.boulderActive
	ld hl, BoulderActiveText
	jp PrintText

BoulderNoStrengthText:
	TX_FAR _BoulderText
	db "@"

BoulderActiveText:
	TX_FAR _CanMoveBouldersText
	db "@"

;text printed by the SELECT flash path (same bank requirement as above)
FlashFieldMoveText:
	TX_FAR _FlashLightsAreaText
	db "@"

;Check if any pokemon in the party has a certain move
;move ID should be in 'c'
;set zero flag if move not found
;clear zero flag if move found
;if move found, return party position in A (zero offset)
PartyMoveTest:
	ld a, [wPartyCount]
	and a
	ret z	;treat as not finding a move is the party count is 0
	
	push de
	push hl
	push bc
	ld b, a	;B will track the loops for party members
.loop	
	ld a, b
	dec a
	ld d, a
	ld hl, wPartyMon1Moves
	push bc
	ld bc, wPartyMon2Moves - wPartyMon1Moves
	call AddNTimes
	pop bc
	
	push bc
	ld b, NUM_MOVES
.loop2
	ld a, [hli]
	cp c
	jr z, .loop2exit
	dec b
	jr nz, .loop2
	
	;check temp field move slot if not found in move list
	push bc
	push hl
	ld b, 0
	ld c, d
	ld hl, wTempFieldMoveSlots
	add hl, bc
	ld a, [hl]
	pop hl
	pop bc
	
.loop2exit
	cp c
	pop bc
	ld a, d
	jr z, .return_nz

	dec b
	jr nz, .loop
	jr .return
.return_nz
	ld b, 0
	inc b
.return
	pop bc
	pop hl
	pop de
	ret
	
	
	


;Overworld female trainer sprite functions
LoadRedSpriteToDE:
	ld a, [wGraphicOptions]
	ld de, RedFSprite
	bit BIT_GRAPHIC_FEMALE, a	;check if girl
	jr nz, .next
	ld de, RedSprite
.next
	res BIT_GRAPHIC_FEMALE_BANK, a
	ld [wGraphicOptions], a
	ret
	
LoadSurfingSpriteToDE:
	ld a, [wGraphicOptions]
	ld de, SurfingFSprite
	bit BIT_GRAPHIC_FEMALE, a	;check if girl
	jr nz, .next
	ld de, SurfingSprite
.next
	res BIT_GRAPHIC_FEMALE_BANK, a
	ld [wGraphicOptions], a
	ret

LoadRedCyclingSpriteToDE:
	ld a, [wGraphicOptions]
	ld de, RedFCyclingSprite
	bit BIT_GRAPHIC_FEMALE, a	;check if girl
	jr nz, .donefemale
	ld de, RedCyclingSprite
.donefemale
	res BIT_GRAPHIC_FEMALE_BANK, a
	ld [wGraphicOptions], a
	ret

;***************************************************************************************************
;these functions have been moved here from overworld.asm 
;and they have been modified to work with a bank call.
;This is to free up space in rom bank 0
Determine180degreeMove:
	ld a, [wStatusFlags5]
	bit 7, a ; are we simulating button presses?
	jr nz, .noDirectionChange ; ignore direction changes if we are
	ld a, [wCheckFor180DegreeTurn]
	and a
	jr z, .noDirectionChange
	ld a, [wPlayerDirection] ; new direction
	ld b, a
	ld a, [wPlayerLastStopDirection] ; old direction
	cp b
	jr z, .noDirectionChange
; Check whether the player did a 180-degree turn.
; It appears that this code was supposed to show the player rotate by having
; the player's sprite face an intermediate direction before facing the opposite
; direction (instead of doing an instantaneous about-face), but the intermediate
; direction is only set for a short period of time. It is unlikely for it to
; ever be visible because DelayFrame is called at the start of OverworldLoop and
; normally not enough cycles would be executed between then and the time the
; direction is set for V-blank to occur while the direction is still set.
	swap a ; put old direction in upper half
	or b ; put new direction in lower half
	cp (PLAYER_DIR_DOWN << 4) | PLAYER_DIR_UP ; change dir from down to up
	jr nz, .notDownToUp
	ld a, PLAYER_DIR_LEFT
	ld [wPlayerMovingDirection], a
	jr .holdIntermediateDirectionLoop
.notDownToUp
	cp (PLAYER_DIR_UP << 4) | PLAYER_DIR_DOWN ; change dir from up to down
	jr nz, .notUpToDown
	ld a, PLAYER_DIR_RIGHT
	ld [wPlayerMovingDirection], a
	jr .holdIntermediateDirectionLoop
.notUpToDown
	cp (PLAYER_DIR_RIGHT << 4) | PLAYER_DIR_LEFT ; change dir from right to left
	jr nz, .notRightToLeft
	ld a, PLAYER_DIR_DOWN
	ld [wPlayerMovingDirection], a
	jr .holdIntermediateDirectionLoop
.notRightToLeft
	cp (PLAYER_DIR_LEFT << 4) | PLAYER_DIR_RIGHT ; change dir from left to right
	jr nz, .holdIntermediateDirectionLoop
	ld a, PLAYER_DIR_UP
	ld [wPlayerMovingDirection], a
.holdIntermediateDirectionLoop
	call UpdateSprites	;joenote - make the transitional frames viewable
	call DelayFrame
	ld hl, wMiscFlags
	set BIT_TURNING, [hl]
	ld hl, wCheckFor180DegreeTurn
	dec [hl]
	jr nz, .holdIntermediateDirectionLoop
	ld a, [wPlayerDirection]
	ld [wPlayerMovingDirection], a
	xor a
	ret
.noDirectionChange
	scf
	ret

CheckWestMap:
	ld a, [wXCoord]
	cp $ff
	jp nz, CheckEastMap
	ld a, [wMapConn3Ptr]
	cp $ff ; is the west connection set to $FF?
	jr z, CheckEastMap ; if so, branch
	ld [wCurMap], a
	ld a, [wWestConnectedMapXAlignment] ; new X coordinate upon entering west map
	ld [wXCoord], a
	ld a, [wYCoord]
	ld c, a
	ld a, [wWestConnectedMapYAlignment] ; Y adjustment upon entering west map
	add c
	ld c, a
	ld [wYCoord], a
	ld a, [wWestConnectedMapViewPointer] ; pointer to upper left corner of map without adjustment for Y position
	ld l, a
	ld a, [wWestConnectedMapViewPointer + 1]
	ld h, a
	srl c
	jr z, .savePointer1
.pointerAdjustmentLoop1
	ld a, [wWestConnectedMapWidth] ; width of connected map
	add MAP_BORDER * 2
	ld e, a
	ld d, 0
	ld b, 0
	add hl, de
	dec c
	jr nz, .pointerAdjustmentLoop1
.savePointer1
	ld a, l
	ld [wCurrentTileBlockMapViewPointer], a ; pointer to upper left corner of current tile block map section
	ld a, h
	ld [wCurrentTileBlockMapViewPointer + 1], a	
	xor a ;zet zero flag
	ret
	
CheckEastMap:
	ld a, [wXCoord]
	ld b, a
	ld a, [wCurrentMapWidth2] ; map width
	cp b
	jp nz, CheckNorthMap
	cp $ff ; is the east connection set to $FF?
	jr z, CheckNorthMap ; if so, branch
	ld a, [wMapConn4Ptr]
	ld [wCurMap], a
	ld a, [wEastConnectedMapXAlignment] ; new X coordinate upon entering east map
	ld [wXCoord], a
	ld a, [wYCoord]
	ld c, a
	ld a, [wEastConnectedMapYAlignment] ; Y adjustment upon entering east map
	add c
	ld c, a
	ld [wYCoord], a
	ld a, [wEastConnectedMapViewPointer] ; pointer to upper left corner of map without adjustment for Y position
	ld l, a
	ld a, [wEastConnectedMapViewPointer + 1]
	ld h, a
	srl c
	jr z, .savePointer2
.pointerAdjustmentLoop2
	ld a, [wEastConnectedMapWidth]
	add MAP_BORDER * 2
	ld e, a
	ld d, 0
	ld b, 0
	add hl, de
	dec c
	jr nz, .pointerAdjustmentLoop2
.savePointer2
	ld a, l
	ld [wCurrentTileBlockMapViewPointer], a ; pointer to upper left corner of current tile block map section
	ld a, h
	ld [wCurrentTileBlockMapViewPointer + 1], a
	xor a
	ret
	
CheckNorthMap:
	ld a, [wYCoord]
	cp $ff
	jp nz, CheckSouthMap
	ld a, [wMapConn1Ptr]
	cp $ff ; is the north connection set to $FF?
	jr z, CheckSouthMap ; if so, branch
	ld [wCurMap], a
	ld a, [wNorthConnectedMapYAlignment] ; new Y coordinate upon entering north map
	ld [wYCoord], a
	ld a, [wXCoord]
	ld c, a
	ld a, [wNorthConnectedMapXAlignment] ; X adjustment upon entering north map
	add c
	ld c, a
	ld [wXCoord], a
	ld a, [wNorthConnectedMapViewPointer] ; pointer to upper left corner of map without adjustment for X position
	ld l, a
	ld a, [wNorthConnectedMapViewPointer + 1]
	ld h, a
	ld b, 0
	srl c
	add hl, bc
	ld a, l
	ld [wCurrentTileBlockMapViewPointer], a ; pointer to upper left corner of current tile block map section
	ld a, h
	ld [wCurrentTileBlockMapViewPointer + 1], a
	xor a
	ret

CheckSouthMap:
	ld a, [wYCoord]
	ld b, a
	ld a, [wCurrentMapHeight2]
	cp b
	ret nz
	ld a, [wMapConn2Ptr]
	cp $ff ; is the south connection set to $FF?
	jp z, OverworldLoop ; if so, it's not worth crashing the game, so branch
	ld [wCurMap], a
	ld a, [wSouthConnectedMapYAlignment] ; new Y coordinate upon entering south map
	ld [wYCoord], a
	ld a, [wXCoord]
	ld c, a
	ld a, [wSouthConnectedMapXAlignment] ; X adjustment upon entering south map
	add c
	ld c, a
	ld [wXCoord], a
	ld a, [wSouthConnectedMapViewPointer] ; pointer to upper left corner of map without adjustment for X position
	ld l, a
	ld a, [wSouthConnectedMapViewPointer + 1]
	ld h, a
	ld b, 0
	srl c
	add hl, bc
	ld a, l
	ld [wCurrentTileBlockMapViewPointer], a ; pointer to upper left corner of current tile block map section
	ld a, h
	ld [wCurrentTileBlockMapViewPointer + 1], a
	xor a
	ret
;***************************************************************************************************



;joenote - this function ONLY checks if a sprite is in front of the player
;			wherein the sprite is unseen due to a menu (not being hidden)
IsOffScreenSpriteInFrontOfPlayer:
	ld d, $10 ; talking range in pixels (normal range)
	lb bc, $3c, $40 ; Y and X position of player sprite
	ld a, [wSpriteStateData1 + 9] ; direction the player is facing
.checkIfPlayerFacingUp
	cp SPRITE_FACING_UP
	jr nz, .checkIfPlayerFacingDown
; facing up
	ld a, b
	sub d
	ld b, a
	ld a, PLAYER_DIR_UP
	jr .doneCheckingDirection

.checkIfPlayerFacingDown
	cp SPRITE_FACING_DOWN
	jr nz, .checkIfPlayerFacingRight
; facing down
	ld a, b
	add d
	ld b, a
	ld a, PLAYER_DIR_DOWN
	jr .doneCheckingDirection

.checkIfPlayerFacingRight
	cp SPRITE_FACING_RIGHT
	jr nz, .playerFacingLeft
; facing right
	ld a, c
	add d
	ld c, a
	ld a, PLAYER_DIR_RIGHT
	jr .doneCheckingDirection

.playerFacingLeft
; facing left
	ld a, c
	sub d
	ld c, a
	ld a, PLAYER_DIR_LEFT

.doneCheckingDirection
	ld [wPlayerDirection], a
	ld a, [wNumSprites] ; number of sprites
	and a
	ret z

; if there are sprites
	ld hl, wSpriteStateData1 + $10
	ld d, a
	ld e, $01
.spriteLoop
	push hl

	ld a, e
	ld [H_CURRENTSPRITEOFFSET], a	
	push de
	push bc
	predef IsObjectHidden
	pop bc
	pop de
	pop hl
	push hl
	ld a, [$ffe5]
	and a
	jp nz, .nextSprite
	
	inc hl
	inc hl
	inc hl
	inc hl
	ld a, [hli] ; Y location
	cp b
	jr nz, .nextSprite
	
	inc hl
	ld a, [hl] ; X location
	cp c
	jr z, .foundSpriteInFrontOfPlayer
	
.nextSprite
	pop hl
	ld a, l
	add $10
	ld l, a
	inc e
	dec d
	jr nz, .spriteLoop
	ret

.foundSpriteInFrontOfPlayer
	pop hl
	ld a, l
	and $f0
	inc a
	ld l, a ; hl = $c1x1
	ld a, e
	ld [hSpriteIndexOrTextID], a
	ret

;make the defeated Snorlax walk off screen with its follower walking sheet
;input: wEmotionBubbleSpriteIndex = sprite index of the Snorlax
;NB: callba clobbers a/bc/hl at entry, so args must go through WRAM
SnorlaxFledAnimation:
	;LCD-safe VRAM copies: rSTAT-polling copy loop (same idiom as the follower refresh)
	ldh a, [hFlagsFFFA]
	push af
	set 3, a
	ldh [hFlagsFFFA], a
	;hl = dest: the Snorlax's 4-tile VRAM slot ($780 first, $7c0 second)
	ld a, [wEmotionBubbleSpriteIndex]
	swap a
	ld c, a
	ld b, 0
	ld hl, wSpriteStateData2 + $0e
	add hl, bc
	ld a, [hl] ; VRAM slot: 11 or 12 for 4-tile sprites
	cp 12
	ld hl, vSprites + $7c0
	jr z, .gotDest
	ld hl, vSprites + $780
.gotDest
	push hl
	;up to 24 steps of 8 px: enough to cross the whole screen
	ld a, 24
	ld [wWhichEmotionBubble], a ; step counter, parity picks stand/walk
.frameCopy
	;de = source frame: follower sheet + facing (down $00, up $40) + walk ($c0)
	ld a, [wSpriteStateData1 + 2] ; player facing, fixed during the script
	and $0c
	ld de, SnorlaxFollowerSheet + $40
	jr nz, .gotSrc
	ld de, SnorlaxFollowerSheet
.gotSrc
	ld a, [wWhichEmotionBubble]
	bit 0, a
	jr z, .gotFrame
	ld a, e
	add $c0
	ld e, a
	jr nc, .gotFrame
	inc d
.gotFrame
	ld h, d
	ld l, e ; hl = source
	pop de ; de = dest
	push de
	ld bc, $40 ; 4 tiles
	ld a, BANK(SnorlaxFollowerSheet)
	call FarCopyData2
	ld hl, wWhichEmotionBubble
	dec [hl]
	jr z, .done
;slide the sprite 8 px away from the player (1 px per frame)
	ld hl, wSpriteStateData1 + 4
	ld a, [wEmotionBubbleSpriteIndex]
	swap a
	ld c, a
	ld b, 0
	add hl, bc ; hl = sprite Y pixel position
	ld a, [wSpriteStateData1 + 2]
	and $0c
	jr z, .down
	ld c, 8
.upLoop
	dec [hl]
	call DelayFrame
	dec c
	jr nz, .upLoop
	ld a, [hl]
	cp $90 ; sprite still on-screen
	jr c, .frameCopy
	cp $f1 ; still sliding out through the top edge
	jr nc, .frameCopy
	jr .done ; fully off-screen: stop here
	jr .frameCopy
.down
	ld c, 8
.downLoop
	inc [hl]
	call DelayFrame
	dec c
	jr nz, .downLoop
	ld a, [hl]
	cp $90 ; sprite top still above the bottom edge
	jr c, .frameCopy
	jr .done ; fully off-screen: stop here
	jr .frameCopy
.done
	pop de
	pop af
	ldh [hFlagsFFFA], a
	ret
