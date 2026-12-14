; In-game trade data (see data/pokemons/trades.asm, included below)
; entry layout: give species, get species, text index, 11-byte nickname
TRADE_ENTRY_SIZE EQU 14
NUM_IN_GAME_TRADES EQU 11

DoInGameTradeDialogue:
; trigger the trade offer/action specified by wWhichTrade
	call SaveScreenTilesToBuffer2
	ld hl, TradeMons
	ld a, [wWhichTrade]
	ld bc, TRADE_ENTRY_SIZE
	call AddNTimes
	ld a, [hli]
	ld [wInGameTradeGiveMonSpecies], a
	ld a, [hli]
	ld [wInGameTradeReceiveMonSpecies], a
	ld a, [hli]
	push af
	ld de, wInGameTradeMonNick
	ld bc, NAME_LENGTH
	call CopyData
	pop af
	ld l, a
	ld h, 0
	ld de, InGameTradeTextPointers
	add hl, hl
	add hl, de
	ld a, [hli]
	ld [wInGameTradeTextPointerTablePointer], a
	ld a, [hl]
	ld [wInGameTradeTextPointerTablePointer + 1], a
	ld a, [wInGameTradeGiveMonSpecies]
	ld de, wInGameTradeGiveMonName
	call InGameTrade_GetMonName
	ld a, [wInGameTradeReceiveMonSpecies]
	ld de, wInGameTradeReceiveMonName
	call InGameTrade_GetMonName
	ld hl, wCompletedInGameTradeFlags
	ld a, [wWhichTrade]
	ld c, a
	ld b, FLAG_TEST
	predef FlagActionPredef
	ld a, c
	and a
	ld a, $4
	ld [wInGameTradeTextPointerTableIndex], a
	jr nz, .printText
; if the trade hasn't been done yet
	xor a
	ld [wInGameTradeTextPointerTableIndex], a
	call .printText
	ld a, $1
	ld [wInGameTradeTextPointerTableIndex], a
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .printText
	call InGameTrade_DoTrade
	jr c, .printText
	ld hl, TradedForText
	call PrintText
.printText
	ld hl, wInGameTradeTextPointerTableIndex
	ld a, [hld] ; wInGameTradeTextPointerTableIndex
	ld e, a
	ld d, 0
	ld a, [hld] ; wInGameTradeTextPointerTablePointer + 1
	ld l, [hl] ; wInGameTradeTextPointerTablePointer
	ld h, a
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp PrintText

; copies name of species a to hl
InGameTrade_GetMonName:
	push de
	ld [wPokedexNum], a
	call GetMonName
	ld hl, wcd6d
	pop de
	ld bc, NAME_LENGTH
	jp CopyData

INCLUDE "data/pokemons/trades.asm"

InGameTrade_DoTrade:
	xor a ; NORMAL_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	dec a
	ld [wUpdateSpritesEnabled], a
	call DisplayPartyMenu
	push af
	call InGameTrade_RestoreScreen
	pop af
	ld a, $1
	jp c, .tradeFailed ; jump if the player didn't select a pokemon
	ld a, [wInGameTradeGiveMonSpecies]
	ld b, a
	ld a, [wcf91]
	cp b
	ld a, $2
	jp nz, .tradeFailed ; jump if the selected mon's species is not the required one
	ld a, [wWhichPokemon]
	ld hl, wPartyMon1Level
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld a, [hl]
	ld [wCurEnemyLVL], a
	ld hl, wCompletedInGameTradeFlags
	ld a, [wWhichTrade]
	ld c, a
	ld b, FLAG_SET
	predef FlagActionPredef
	ld hl, ConnectCableText
	call PrintText

	ld c, 0
	ld a, MUSIC_TRADE_SONG
	call PlayMusic

	ld a, [wWhichPokemon]
	push af
	ld a, [wCurEnemyLVL]
	push af
	call LoadHpBarAndStatusTilePatterns
	call InGameTrade_PrepareTradeData

	call GBPalWhiteOut
	ld b, SET_PAL_GENERIC
	call RunPaletteCommand
	predef InternalClockTradeAnim

	pop af
	ld [wCurEnemyLVL], a
	pop af
	ld [wWhichPokemon], a
	ld a, [wInGameTradeReceiveMonSpecies]
	ld [wcf91], a
	xor a
	ld [wMonDataLocation], a ; not used
	ld [wRemoveMonFromBox], a
	call RemovePokemon
	ld a, $80 ; prevent the player from naming the mon
	ld [wMonDataLocation], a
	call AddPartyMon
	call InGameTrade_CopyDataToReceivedMon
	callab EvolveTradeMon
	call ClearScreen
	call InGameTrade_RestoreScreen
	call PlayDefaultMusic
	
;	callba RedrawMapView
;gbcnote - it is useful to have a version of RedrawMapView that does not mess with H_AUTOBGTRANSFERENABLED
;used particularly for clean enhanced GBC colors during in-game trades
	callba RedrawMapView_NoChangeAutoBGTransfer

	and a	;this is so the carry flag gets reset
	ld a, $3
	jr .tradeSucceeded
.tradeFailed
	scf
.tradeSucceeded
	ld [wInGameTradeTextPointerTableIndex], a
	ret

InGameTrade_RestoreScreen:
	call GBPalWhiteOutWithDelay3
	call RestoreScreenTilesAndReloadTilePatterns
	call ReloadTilesetTilePatterns
	call LoadScreenTilesFromBuffer2
	call Delay3
	call LoadGBPal
	ld c, 10
	call DelayFrames
	jpba LoadWildData

InGameTrade_PrepareTradeData:
	ld hl, wTradedPlayerMonSpecies
	ld a, [wInGameTradeGiveMonSpecies]
	ld [hli], a ; wTradedPlayerMonSpecies
	ld a, [wInGameTradeReceiveMonSpecies]
	ld [hl], a ; wTradedEnemyMonSpecies
;stash the traded mon DVs for the shiny palette shown during the trade animation
	ld a, [wWhichPokemon]
	ld hl, wPartyMon1DVs
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld de, wFossilMonDVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wPartyMonOT
	ld bc, NAME_LENGTH
	ld a, [wWhichPokemon]
	call AddNTimes
	ld de, wTradedPlayerMonOT
	ld bc, NAME_LENGTH
	call InGameTrade_CopyData
	call GetInGameTradeTrainerName ; hl = unique OT name of this trade's NPC
	ld de, wTradedEnemyMonOT
	call InGameTrade_CopyData
	ld de, wLinkEnemyTrainerName
	call InGameTrade_CopyData
	ld hl, wPartyMon1OTID
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wWhichPokemon]
	call AddNTimes
	ld de, wTradedPlayerMonOTID
	ld bc, $2
	call InGameTrade_CopyData
	call Random
	ld hl, hRandomAdd
	ld de, wTradedEnemyMonOTID
	jp CopyData

InGameTrade_CopyData:
	push hl
	push bc
	call CopyData
	pop bc
	pop hl
	ret

InGameTrade_CopyDataToReceivedMon:
	ld hl, wPartyMonNicks
	ld bc, NAME_LENGTH
	call InGameTrade_GetReceivedMonPointer
	ld hl, wInGameTradeMonNick
	ld bc, NAME_LENGTH
	call CopyData
	ld hl, wPartyMonOT
	ld bc, NAME_LENGTH
	call InGameTrade_GetReceivedMonPointer
	call GetInGameTradeTrainerName ; ROM table entry, wWhichTrade survives the trade animation
	call CopyData
	ld hl, wPartyMon1OTID
	ld bc, wPartyMon2 - wPartyMon1
	call InGameTrade_GetReceivedMonPointer
	ld hl, wTradedEnemyMonOTID
	ld bc, $2
	jp CopyData

; the received mon's index is (partyCount - 1),
; so this adds bc to hl (partyCount - 1) times and moves the result to de
InGameTrade_GetReceivedMonPointer:
	ld a, [wPartyCount]
	dec a
	call AddNTimes
	ld e, l
	ld d, h
	ret

; Adapted from PureRGB
; each in-game trade NPC gives its own OT name (table in data/pokemons/trades.asm)
; wWhichTrade is unusable here: it aliases wTradedPlayerMonSpecies ($cd3d),
; which InGameTrade_PrepareTradeData overwrites, so find the trade by species
GetInGameTradeTrainerName:
	ld hl, TradeMons
	ld a, [wInGameTradeReceiveMonSpecies]
	ld b, a
	ld c, 0
.loop
	inc hl
	ld a, [hli]
	cp b
	jr z, .found
	inc c
	ld a, c
	cp NUM_IN_GAME_TRADES
	jr z, .notFound
	ld a, l
	add TRADE_ENTRY_SIZE - 2
	ld l, a
	jr nc, .loop
	inc h
	jr .loop
.notFound
	ld hl, InGameTrade_TrainerStrings
	ld bc, NAME_LENGTH
	ret
.found
	ld hl, InGameTrade_TrainerStrings
	ld a, c
	ld bc, NAME_LENGTH
	and a
	ret z
	ld bc, NAME_LENGTH
.add
	add hl, bc
	dec a
	jr nz, .add
	ret

InGameTradeTextPointers:
	dw TradeTextPointers1
	dw TradeTextPointers2
	dw TradeTextPointers3

TradeTextPointers1:
	dw WannaTrade1Text
	dw NoTrade1Text
	dw WrongMon1Text
	dw Thanks1Text
	dw AfterTrade1Text

TradeTextPointers2:
	dw WannaTrade2Text
	dw NoTrade2Text
	dw WrongMon2Text
	dw Thanks2Text
	dw AfterTrade2Text

TradeTextPointers3:
	dw WannaTrade3Text
	dw NoTrade3Text
	dw WrongMon3Text
	dw Thanks3Text
	dw AfterTrade3Text

ConnectCableText:
	TX_FAR _ConnectCableText
	db "@"

TradedForText:
	TX_FAR _TradedForText
	TX_SFX_KEY_ITEM
	TX_DELAY
	db "@"

WannaTrade1Text:
	TX_FAR _WannaTrade1Text
	db "@"

NoTrade1Text:
	TX_FAR _NoTrade1Text
	db "@"

WrongMon1Text:
	TX_FAR _WrongMon1Text
	db "@"

Thanks1Text:
	TX_FAR _Thanks1Text
	db "@"

AfterTrade1Text:
	TX_FAR _AfterTrade1Text
	db "@"

WannaTrade2Text:
	TX_FAR _WannaTrade2Text
	db "@"

NoTrade2Text:
	TX_FAR _NoTrade2Text
	db "@"

WrongMon2Text:
	TX_FAR _WrongMon2Text
	db "@"

Thanks2Text:
	TX_FAR _Thanks2Text
	db "@"

AfterTrade2Text:
	TX_FAR _AfterTrade2Text
	db "@"

WannaTrade3Text:
	TX_FAR _WannaTrade3Text
	db "@"

NoTrade3Text:
	TX_FAR _NoTrade3Text
	db "@"

WrongMon3Text:
	TX_FAR _WrongMon3Text
	db "@"

Thanks3Text:
	TX_FAR _Thanks3Text
	db "@"

AfterTrade3Text:
	TX_FAR _AfterTrade3Text
	db "@"
