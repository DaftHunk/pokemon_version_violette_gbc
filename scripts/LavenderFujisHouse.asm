LavenderFujisHouseScript:
	call EnableAutoTextBoxDrawing
	ld a, [wCurMapScript]
	cp $AA
	jp z, LavenderFujisHouseScriptAA
	ret

LavenderFujisHouseScriptAA:	;joenote - adding this function to set a flag if you beat the special trainer
	xor a
	ld [wJoyIgnore], a
	ld [wCurMapScript], a
	ld a, [wIsInBattle]
	cp $ff
	ret z
;set the special trainer flag
	ld a, [wBeatSpecial4Flags]
	set 1, a
	ld [wBeatSpecial4Flags], a
	ret

LavenderFujisHouseTextPointers:
	dw LavenderFujisHouseText1
	dw LavenderFujisHouseText2
	dw LavenderFujisHouseText3
	dw LavenderFujisHouseText4
	dw LavenderFujisHouseText5
	dw LavenderFujisHouseText6
	dw LavenderFujisHouseSign_Photo

LavenderFujisHouseText1:
	TX_ASM
	CheckEvent EVENT_RESCUED_MR_FUJI
	jr nz, .asm_72e5d
	ld hl, LavenderFujisHouseText_1d8d1
	call PrintText
	jr .asm_6957f
.asm_72e5d
	ld hl, LavenderFujisHouseText_1d8d6
	call PrintText
.asm_6957f
	jp TextScriptEnd

LavenderFujisHouseText_1d8d1:
	TX_FAR _LavenderFujisHouseText_1d8d1
	db "@"

LavenderFujisHouseText_1d8d6:
	TX_FAR _LavenderFujisHouseText_1d8d6
	db "@"

LavenderFujisHouseText2:
	TX_ASM
	CheckEvent EVENT_RESCUED_MR_FUJI
	jr nz, .asm_06470
	ld hl, LavenderFujisHouseText_1d8f4
	call PrintText
	jr .asm_3d208
.asm_06470
	ld hl, LavenderFujisHouseText_1d8f9
	call PrintText
.asm_3d208
	jp TextScriptEnd

LavenderFujisHouseText_1d8f4:
	TX_FAR _LavenderFujisHouseText_1d8f4
	db "@"

LavenderFujisHouseText_1d8f9:
	TX_FAR _LavenderFujisHouseText_1d8f9
	db "@"

LavenderFujisHouseText3:
	TX_FAR _LavenderFujisHouseText3
	TX_ASM
	ld a, PSYDUCK
	call DisplayPokedex
	jp TextScriptEnd

LavenderFujisHouseText4:
	TX_FAR _LavenderFujisHouseText4
	TX_ASM
	ld a, NIDORINO
	call DisplayPokedex
	jp TextScriptEnd

LavenderFujisHouseText5:
	TX_ASM
	CheckEvent EVENT_GOT_POKE_FLUTE
	jr nz, .asm_15ac2
	ld hl, LavenderFujisHouseText_1d94c
	call PrintText
	lb bc, POKE_FLUTE, 1
	call GiveItem
	jr nc, .BagFull
	ld hl, ReceivedFluteText
	call PrintText
	SetEvent EVENT_GOT_POKE_FLUTE
	jr .asm_da749
.BagFull
	ld hl, FluteNoRoomText
	call PrintText
	jr .asm_da749
.asm_15ac2
;;;;;;;;;;;;;;;;;;;;;;;;
;joenote - fuji battle and MGENE item
	CheckEvent EVENT_ELITE_4_BEATEN	;has elite 4 been beaten?
	jr z, .no_e4_beaten		;kick out if e4 not beaten
	
	CheckEvent EVENT_FUJI_GAVE_MGENE	;got the MGENE from showing mewtwo to Fuji?
	jr nz, .doBattle
	ld a, [wPartyMon1Species]
	cp MEWTWO	;is mewtwo at the top of the party?
	jr nz, .doBattle
	;if so, give MGENE item
	ld hl, FujiTextMewtwo
	call PrintText
	lb bc, M_GENE, 1
	call GiveItem
	jr nc, .BagFull
	ld hl, ReceivedMGENEText
	call PrintText
	SetEvent EVENT_FUJI_GAVE_MGENE
	jr .asm_da749
	
.doBattle
	ld hl, FujiText_challenge	;else ask if you want to challenge
	call PrintText	;print the challenge text
	call YesNoChoice	;prompt a yes/no choice
	ld a, [wCurrentMenuItem]	;load the player choice
	and a	;check the player choice
	jr nz, .no_e4_beaten	;kick out if no chosen
	;otherwise begin loading battle
	ld hl, FujiText_prebattle	;load pre battle text
	call PrintText	;print the pre battle text
	ld hl, wStatusFlags3;set the bits for triggering battle
	set 6, [hl]	;
	set 7, [hl]	;
	ld hl, FujiTextVictorySpeech	;load text for when you win
	ld de, FujiTextVictorySpeech	;load text for when you lose
	call SaveEndBattleTextPointers	;save the win/lose text
	ld a, $8
	ld [wGymLeaderNo], a	;set bgm to gym leader music
	ld a, OPP_MFUJI	;load the trainer type
	ld [wCurOpponent], a	;set as the current opponent
	ld a, 1	;get the right roster
	ld [wTrainerNo], a
	xor a
	ld [hJoyHeld], a
	ld a, $AA
	ld [wCurMapScript], a
	jp TextScriptEnd
.no_e4_beaten
;;;;;;;;;;;;;;;;;;;;;;;;
	ld hl, MrFujiAfterFluteText
	call PrintText
.asm_da749
	jp TextScriptEnd

LavenderFujisHouseText_1d94c:
	TX_FAR _LavenderFujisHouseText_1d94c
	db "@"

ReceivedFluteText:
	TX_FAR _ReceivedFluteText
	TX_SFX_KEY_ITEM
	TX_FAR _FluteExplanationText
	db "@"

FluteNoRoomText:
	TX_FAR _FluteNoRoomText
	db "@"

MrFujiAfterFluteText:
	TX_FAR _MrFujiAfterFluteText
	db "@"

LavenderFujisHouseText6:
	TX_FAR _LavenderFujisHouseText6
	db "@"

FujiText_challenge:
	TX_FAR _FujiText_challenge
	db "@"
FujiText_prebattle:
	TX_FAR _FujiText_prebattle
	db "@"
FujiTextVictorySpeech:
	TX_FAR _FujiTextVictorySpeech
	db "@"
	
FujiTextMewtwo:
	TX_FAR _FujiTextMewtwo
	db "@"
ReceivedMGENEText:
	TX_FAR _ReceivedFluteText
	TX_SFX_ITEM_1
	db "@"

LavenderFujisHouseSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_MR_FUJI
	ld d, PHOTO_MR_FUJI
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Photo de famille"
	line "de M. Fuji"
	prompt
	db "@"
