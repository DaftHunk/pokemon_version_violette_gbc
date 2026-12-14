PewterPokecenterScript:
	call Serial_TryEstablishingExternallyClockedConnection
	callba NurseTextLoopBlockerCheckStandard ; PureRGB port
	ret

PewterPokecenterTextPointers:
	dw PewterHealNurseText
	dw PewterPokecenterText2
	dw PewterJigglypuffText
	dw PewterTradeNurseText
	dw PewterChanseyText
	dw PewterPokecenterText3

PewterHealNurseText:
	TX_POKECENTER_NURSE

PewterPokecenterText2:
	TX_FAR _PewterPokecenterText2
	db "@"

PewterPokecenterText3:
	TX_FAR _PewterPokecenterText3
	db "@"

PewterJigglypuffText:
	TX_ASM
	ld a, $1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ld hl, .Text
	call PrintText
	ld a, $ff
	call PlaySound	;stop music
	ld c, 32
	call DelayFrames
	ld hl, JigglypuffFacingDirections
	ld de, wJigglypuffFacingDirections
	ld bc, JigglypuffFacingDirectionsEnd - JigglypuffFacingDirections
	call CopyData

	ld a, [Sprite03SpriteImageIdx]
	ld hl, wJigglypuffFacingDirections
.findMatchingFacingDirectionLoop
	cp [hl]
	inc hl
	jr nz, .findMatchingFacingDirectionLoop
	dec hl
	push hl
	ld c, 0
	ld a, MUSIC_JIGGLYPUFF_SONG
	call PlayMusic
	pop hl
.loop
	ld a, [hl]
	ld [Sprite03SpriteImageIdx], a

; rotate the array
	push hl
	ld hl, wJigglypuffFacingDirections
	ld de, wJigglypuffFacingDirections - 1
	ld bc, JigglypuffFacingDirectionsEnd - JigglypuffFacingDirections
	call CopyData
	ld a, [wJigglypuffFacingDirections - 1]
	ld [wJigglypuffFacingDirections + 3], a
	pop hl

	ld c, 24
	call DelayFrames

	push hl
	call IsSongPlaying
	pop hl
	jr c, .loop

	ld c, 48
	call DelayFrames
	call PlayDefaultMusic
	; the song lulls the whole party to sleep
	ld hl, wPartyMon1Status
	ld de, wPartyMon2 - wPartyMon1
	ld c, 6
.sleepLoop
	ld a, [hl]
	and a ; has a status condition already?
	jr nz, .skip ; keep it
	ld a, SLP ; sleep for 7 turns
	ld [hl], a
.skip
	add hl, de
	dec c
	jr nz, .sleepLoop
	ld hl, .sleepText
	call PrintText
	jp TextScriptEnd

.Text
	TX_FAR _PewterJigglypuffText
	db "@"

.sleepText
	TX_FAR _PewterJigglypuffSleepText
	db "@"

JigglypuffFacingDirections:
	db $30 | SPRITE_FACING_DOWN
	db $30 | SPRITE_FACING_LEFT
	db $30 | SPRITE_FACING_UP
	db $30 | SPRITE_FACING_RIGHT
JigglypuffFacingDirectionsEnd:

PewterTradeNurseText:
	TX_CABLE_CLUB_RECEPTIONIST

PewterChanseyText:
	TX_FAR _ChanseyText
	TX_ASM
	ld a, CHANSEY
	call DisplayPokedex
	jp TextScriptEnd
