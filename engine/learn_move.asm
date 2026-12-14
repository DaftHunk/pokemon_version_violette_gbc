LearnMove:
	call SaveScreenTilesToBuffer1
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	ld hl, wcd6d
	ld de, wLearnMoveMonName
	ld bc, NAME_LENGTH
	call CopyData

DontAbandonLearning:
	ld hl, wPartyMon1Moves
	ld bc, wPartyMon2Moves - wPartyMon1Moves
	ld a, [wWhichPokemon]
	call AddNTimes
	
	;joenote - for field move slot
	jp LearnToFieldSlot
.back

	ld d, h
	ld e, l
	ld b, NUM_MOVES
.findEmptyMoveSlotLoop
	ld a, [hl]
	and a
	jr z, .next
	inc hl
	dec b
	jr nz, .findEmptyMoveSlotLoop
	push de
	call TryingToLearn
	pop de
	jp c, AbandonLearning
	push hl
	push de
	ld [wPokedexNum], a
	call GetMoveName
	ld hl, OneTwoAndText
	call PrintText
	pop de
	pop hl
.next
	ld a, [wMoveNum]
	ld [hl], a
	ld bc, wPartyMon1PP - wPartyMon1Moves
	add hl, bc
	push hl
	push de
	dec a
	ld hl, Moves
	ld bc, MoveEnd - Moves
	call AddNTimes
	ld de, wBuffer
	ld a, BANK(Moves)
	call FarCopyData
	ld a, [wBuffer + 5] ; a = move's max PP
	pop de
	pop hl
	ld [hl], a
	ld a, [wIsInBattle]
	and a
	jp z, PrintLearnedMove	
	ld a, [wWhichPokemon]
	ld b, a
	ld a, [wPlayerMonNumber]
	cp b
	jp nz, PrintLearnedMove
	
	;joenote - do not update active mon moves if it is transformed
	push bc
	ld b, a
	ld a, [wPlayerBattleStatus3]
	bit 3, a ; is the mon transformed?
	ld a, b
	pop bc
	jp nz, PrintLearnedMove
	
	ld h, d
	ld l, e
	ld de, wBattleMonMoves
	ld bc, NUM_MOVES
	call CopyData
	ld bc, wPartyMon1PP - wPartyMon1OTID
	add hl, bc
	ld de, wBattleMonPP
	ld bc, NUM_MOVES
	call CopyData
	jp PrintLearnedMove

AbandonLearning:
	ld hl, AbandonLearningText
	call PrintText
	call LearnMoveYesNo
	ld a, [wCurrentMenuItem]
	and a
	jp nz, DontAbandonLearning ; keep learning: the menu stays up
	ld hl, DidNotLearnText
	call PrintText
	call RestoreBarTiles
	call LoadScreenTilesFromBuffer1
	ld bc, $0000
	ret

PrintLearnedMove:
	ld hl, LearnedMove1Text
	call PrintText
	; back to the party/battle screen: restore the tiles and screen
	call RestoreBarTiles
	call LoadScreenTilesFromBuffer1
	ld bc, $0100
	ret
PrintLearnedFieldMove:
	ld hl, LearnedMove1Text
	call PrintText
	ld bc, $0101	;make c=1 to indicate the move was learned as a field move
	ret

TryingToLearn:
	push hl
	ld hl, TryingToLearnText
	call PrintText
	pop hl
	ld bc, -NUM_MOVES
	add hl, bc
	push hl
	ld de, wMoves
	ld bc, NUM_MOVES
	call CopyData
	callab FormatMovesString
	pop hl
	; forget menu cursor: 0 = the new move, 1-4 = current moves
	; start on the first current move
	ld a, 1
	ld [wCurrentMenuItem], a
.loop
	push hl
	call .redrawMenu
.inputPhase
	call .menuInput
	pop hl
	bit BIT_B_BUTTON, a
	jp nz, .cancel
	bit BIT_START, a
	jp nz, .choseMove
	; SELECT: the only other button that can return from .menuInput
	jp .viewMoveData

; draws the learn-move menu over the party/battle screen
.redrawMenu
	; refresh the move name: wcf4b only holds 2 bytes, so the name
	; spills into exp/dex scratch vars that other code overwrites
	ld a, [wMoveNum]
	ld [wPokedexNum], a
	call GetMoveName
	call CopyStringToCF4B
	ld hl, WhichMoveToForgetText
	call PrintText
	; hide the party screen behind the menu
	coord hl, 0, 0
	lb bc, 12, 20
	call ClearScreenArea
	call .hidePartySprites
	; frame showing the new move above the current move list
	coord hl, 4, 5
	ld b, 1
	ld c, 14
	call TextBoxBorder
	coord hl, 4, 7
	ld b, 4
	ld c, 14
	call TextBoxBorder

	ld a, [wStatusFlags7]
	bit 6, a
	call nz, UpdateSprites ; joenote - disable sprites behind the text box

	; reload key icons, the movedex may have overwritten them
	ld de, KeysLogoGraphics
	ld hl, vChars1 + $490 ; tile $C9: right past the exp bar tiles ($C0-$C8)
	lb bc, BANK(KeysLogoGraphics), (KeysLogoGraphicsEnd - KeysLogoGraphics) / $10
	call CopyVideoData
	; print the key hints at the top left of the screen
	coord hl, 0, 1
	ld de, MovedexHintText
	call PlaceString
	coord hl, 0, 3
	ld de, PressStartToChooseText
	call PlaceString

	; print the new move name inside its frame
	coord hl, 6, 6
	ld de, wcf4b
	call PlaceString

	coord hl, 6, 8
	ld de, wMovesString
	ld a, [hFlags_0xFFF6]
	set 2, a
	ld [hFlags_0xFFF6], a
	call PlaceString
	ld a, [hFlags_0xFFF6]
	res 2, a
	ld [hFlags_0xFFF6], a

	call .drawCursor
	ret

.menuInput
	; the new move row and the move rows are not evenly spaced, so
	; HandleMenuInput can't place the cursor for this menu
	xor a
	ld [hJoy7], a ; report newly pressed buttons only
.inputLoop
	call JoypadLowSensitivity
	ld a, [hJoy5]
	and a
	jr z, .inputLoop
	bit BIT_D_UP, a
	jr nz, .cursorUp
	bit BIT_D_DOWN, a
	jr nz, .cursorDown
	and B_BUTTON | SELECT | START
	jr z, .inputLoop ; A/LEFT/RIGHT: ignore silently, no redraw
	ret ; an action button: return it in a to the caller
.cursorUp
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .upDec
	ld a, NUM_MOVES + 1 ; wrap around to the bottom item
.upDec
	dec a
	ld [wCurrentMenuItem], a
	call .drawCursor
	jr .inputLoop
.cursorDown
	ld a, [wCurrentMenuItem]
	inc a
	cp NUM_MOVES + 1
	jr c, .downOk
	xor a
.downOk
	ld [wCurrentMenuItem], a
	call .drawCursor
	jr .inputLoop

.drawCursor
	; item 0 = new move (row 6), items 1-4 = current moves (rows 8-11)
	; clear every cursor cell, then draw the one in use
	ld a, " "
	coord hl, 5, 6
	ld [hl], a
	coord hl, 5, 8
	ld [hl], a
	coord hl, 5, 9
	ld [hl], a
	coord hl, 5, 10
	ld [hl], a
	coord hl, 5, 11
	ld [hl], a
	ld a, [wCurrentMenuItem]
	and a
	jr z, .drawCursorAtNewMove
	dec a
	coord hl, 5, 8
	ld de, SCREEN_WIDTH
.drawCursorRowLoop
	and a
	jr z, .drawCursorTile
	add hl, de
	dec a
	jr .drawCursorRowLoop
.drawCursorAtNewMove
	coord hl, 5, 6
.drawCursorTile
	ld a, "▶"
	ld [hl], a
	ret

.viewMoveData
	; keep wcf91 and hl: callba clobbers a, bc and hl (Bankswitch)
	ld a, [wcf91]
	push af
	push hl
	; show the data page of the move under the cursor
	ld a, [wCurrentMenuItem]
	and a
	jr z, .viewNewMove
	dec a
	ld hl, wMoves
	ld b, 0
	ld c, a
	add hl, bc
	ld a, [hl]
	jr .gotMoveToView
.viewNewMove
	ld a, [wMoveNum]
.gotMoveToView
	ld [wMovedexMoveID], a ; pass the ID via WRAM, callba clobbers a
	; remember the back pic needs a reload (bit 3)
	ld hl, wBattleFunctionalFlags
	set 2, [hl]
	callba ShowMoveDataFromID
	pop hl
	pop af
	ld [wcf91], a
	jp .loop

.choseMove
	ld a, [wCurrentMenuItem]
	and a
	jr z, .cancel ; the new move row was selected: stop learning it
	; tile restoration is deferred to the exit paths
	dec a ; cursor items 1-4 are current moves 0-3
	ld c, a
	ld b, 0
	push hl ; the move list base, kept for the .hm path
	add hl, bc
	ld a, [hl] ; id of the move that will be forgotten
	push af
	push bc
	call IsMoveHM
	pop bc
	pop de
	ld a, d
	jr c, .hm
	pop hl
	add hl, bc
	and a
	ret
.hm
	ld hl, HMCantDeleteText
	call PrintText
	pop hl
	jp .loop
.cancel
	; tile restoration is deferred to the exit paths
	scf
	ret

.hidePartySprites
	; hide the 6 party icon sprites (4 OAM entries each)
	ld a, [wIsInBattle]
	and a
	ret nz ; in battle the OAM belongs to the battle scene
	ld hl, wOAMBuffer
	ld de, 4
	ld b, 6 * 4
	ld a, 160 ; y position off screen
.hidePartySpritesLoop
	ld [hl], a
	add hl, de
	dec b
	jr nz, .hidePartySpritesLoop
	ret

RestoreBarTiles::
	; reload the HP/exp bar tiles the menus replaced,
	; plus the battle HUD tiles when learning in battle
	ld a, [wIsInBattle]
	and a
	jr z, .notInBattle
	callba LoadHudAndHpBarAndStatusTilePatterns
	; the movedex page overwrites the back pic's last two tiles
	; (they overlap the text box tiles at vChars2 + $600)
	ld hl, wBattleFunctionalFlags
	bit 2, [hl]
	jr z, .backPicOk
	res 2, [hl]
	ld a, [wBattleMonSpecies2]
	ld [wd0b5], a
	call GetMonHeader
	predef LoadMonBackPic
.backPicOk
	ret
.notInBattle
	ld hl, wBattleFunctionalFlags
	res 2, [hl] ; not consumed here: clear the request anyway
	call LoadHpBarAndStatusTilePatterns
	ret

LearnedMove1Text:
	TX_FAR _LearnedMove1Text
	TX_SFX_ITEM_1 ; plays SFX_GET_ITEM_1 in the party menu (rare candy) and plays SFX_LEVEL_UP in battle
	TX_BLINK
	db "@"

WhichMoveToForgetText:
	TX_FAR _WhichMoveToForgetText
	db "@"

AbandonLearningText:
	TX_FAR _AbandonLearningText
	db "@"

DidNotLearnText:
	TX_FAR _DidNotLearnText
	db "@"

TryingToLearnText:
	TX_FAR _TryingToLearnText
	db "@"

OneTwoAndText:	;joenote - fixed to switch to the correct bank when playing the poof sfx
	TX_FAR _OneTwoAndText
	TX_DELAY
	TX_ASM
	ld a, SFX_SWAP
	call PlaySoundWaitForCurrent
	ld hl, PoofText
	ret

PoofText:
	TX_FAR _PoofText
	TX_DELAY
ForgotAndText:
	TX_FAR _ForgotAndText
	db "@"

HMCantDeleteText:
	TX_FAR _HMCantDeleteText
	db "@"

MovedexHintText:
	db $C9, $CA, $CB, " Ouvrir CapaDex@"

PressStartToChooseText:
	db $CC, $CD, $CE, " Valider@"

LearnMoveYesNo:
	coord hl, 14, 7
	lb bc, 8, 15
	ld a, TWO_OPTION_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; yes/no menu
	ret

;joenote - for field move slot
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
LearnToFieldSlot:
;return z flag if not executed
;return nz flag if field move slot was learned
	push hl
	
	ld a, [wIsInBattle]
	and a
	jr nz, .return_fail	;do not allow the learning of a temporary field move in battle
	
	call SetCarryIfFieldMove
	jr nc, .return_fail
	
	ld hl, LearnTempFieldMoveText
	call PrintText
	call LearnMoveYesNo
	ld a, [wCurrentMenuItem]
	rra
	jr c, .return_fail	;exit if No is chosen
	
	;move to the correct field move slot
	ld a, [wWhichPokemon]
	ld c, a
	ld b,0
	ld hl, wTempFieldMoveSlots
	add hl, bc
	
	;exit if a move is already in that slot
	ld a, [hl]
	and a
	jr z, .next
	ld hl, LearnTempFieldMoveTextDenied
	call PrintText
	jr .return_occupied
.next
	
	;fill the slot with the move
	ld a, [wMoveNum]
	ld [hl], a
	
.return_success
	xor a
	add 1
	pop hl
	jp PrintLearnedFieldMove
.return_fail
	xor a
	pop hl
	jp DontAbandonLearning.back
.return_occupied
	xor a
	pop hl
	jp AbandonLearning

LearnTempFieldMoveText:
	TX_FAR _LearnTempFieldMoveText
	db "@"
LearnTempFieldMoveTextDenied:
	TX_FAR _LearnTempFieldMoveTextDenied
	db "@"

SetCarryIfFieldMove:
	ld a, [wMoveNum]
	push hl
	push de
	push bc
	ld hl, FieldMoveList
	ld de, $0001
	call IsInArray
	pop bc
	pop de
	pop hl
	;carry is set if this is a field move
	ret
FieldMoveList:
	db	CUT
	db	FLY
	db	SURF
	db	STRENGTH
	db	FLASH
	db	DIG
	db	TELEPORT
	db	SOFTBOILED
	db	$FF 
