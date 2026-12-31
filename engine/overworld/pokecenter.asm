DisplayPokemonCenterDialogue_:
	CheckEvent EVENT_NURSE_TEXT_LOOP_BLOCKER
	jr z, .normalText
	ld c, 14 ; number of frames for the nurse to bow (faster than usual)
	call .nurseBows
	ld a, 1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	jp UpdateSprites
.normalText
	call SaveScreenTilesToBuffer1 ; save screen
	ld hl, PokemonCenterWelcomeText
	call PrintText
	ld hl, wStatusFlags4
	bit 2, [hl]
	set 1, [hl]
	set 2, [hl]
	jr nz, .skipShallWeHealYourPokemon
	ld hl, ShallWeHealYourPokemonText
	call PrintText
	call YesNoChoicePokeCenter ; yes/no menu
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .declinedHealing ; if the player chose No
.skipShallWeHealYourPokemon
	callba SnapFollowerToPlayer ; healing confirmed: the follower moves onto the player's tile (the healing machine animation then hides all sprites, and it reappears when healing ends)
	call SetLastBlackoutMap
	call LoadScreenTilesFromBuffer1 ; restore screen
	ld hl, NeedYourPokemonText
	call PrintText
	ld a, $18
	ld [wSpriteStateData1 + $12], a ; make the nurse turn to face the machine
	call Delay3
	predef HealParty
	callba AnimateHealingMachine ; do the healing machine animation
	SetEvent EVENT_NURSE_TEXT_LOOP_BLOCKER
	xor a
	ld [wMusicFade], a
;	ld a, [wAudioSavedROMBank]
;	ld [wAudioROMBank], a
	ld a, [wMapMusicSoundID]
	ld [wLastMusicSoundID], a
;	ld [wNewSoundID], a
	call PlayMusic
	ld hl, PokemonFightingFitText
	call PrintText
	ld c, $14 ; length of nurse bowing in frames
	call .nurseBows
	jr .done
.declinedHealing
	call LoadScreenTilesFromBuffer1 ; restore screen
.done
	ld hl, PokemonCenterFarewellText
	call PrintText
	jp UpdateSprites
.nurseBows
	ld a, $14
	ld [wSpriteStateData1 + $12], a ; make the nurse bow
	call DelayFrames
	ret

PokemonCenterWelcomeText:
	TX_FAR _PokemonCenterWelcomeText
	db "@"

ShallWeHealYourPokemonText:
	TX_DELAY
	TX_FAR _ShallWeHealYourPokemonText
	db "@"

NeedYourPokemonText:
	TX_FAR _NeedYourPokemonText
	db "@"

PokemonFightingFitText:
	TX_FAR _PokemonFightingFitText
	db "@"

PokemonCenterFarewellText:
	TX_DELAY
	TX_FAR _PokemonCenterFarewellText
	db "@"

; PureRGB port: re-talking to the nurse right after healing only makes her
; bow. Walking off her tile re-enables the normal dialogue.
; A dedicated bit suppresses only the nurse's text box: other NPCs talked to
; from her tile still display theirs.
NurseTextLoopBlockerCheckStandard::
	ld hl, NurseTextLoopBlockerStandardCoords
	jr NurseTextLoopBlockerCheck
NurseTextLoopBlockerCheckPlateau::
	ld hl, NurseTextLoopBlockerPlateauCoords
NurseTextLoopBlockerCheck:
	call ArePlayerCoordsInArray
	jr c, .atNurse
	ResetEvent EVENT_NURSE_TEXT_LOOP_BLOCKER
	jp EnableAutoTextBoxDrawing
.atNurse
	CheckEvent EVENT_NURSE_TEXT_LOOP_BLOCKER
	ret z
	ld hl, wAutoTextBoxDrawingControl
	set BIT_NURSE_BOW_BLOCKER, [hl]
	ret

NurseTextLoopBlockerStandardCoords:
	db 3, 3 ; tile in front of the nurse, same layout in every pokecenter
	db $ff
NurseTextLoopBlockerPlateauCoords:
	db 7, 7 ; tile in front of the Indigo Plateau Lobby nurse
	db $ff
