;joenote - LoadGBPal instances moved to RedisplayStartMenu
StartMenu_Pokedex:
	predef ShowPokedexMenu
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call Delay3
	;call LoadGBPal
	call UpdateSprites
	jp RedisplayStartMenu

StartMenu_Pokemon:
	ld a, [wPartyCount]
	and a
	jp z, RedisplayStartMenu
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	ld [wUpdateSpritesEnabled], a
	call DisplayPartyMenu
	jr .checkIfPokemonChosen
.loop
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	call GoBackToPartyMenu
.checkIfPokemonChosen
	jr nc, .chosePokemon
.exitMenu
	call GBPalWhiteOutWithDelay3
	call RestoreScreenTilesAndReloadTilePatterns
	;call LoadGBPal
	jp RedisplayStartMenu
.chosePokemon

	;joenote - add debug function for resetting stat exp and DVs
	callba DebugStatReset

	call SaveScreenTilesToBuffer1
	ld a, FIELD_MOVE_MON_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; display pokemon menu options
	ld hl, wFieldMoves
	lb bc, 2, 12 ; max menu item ID, top menu item Y
	ld e, NUM_FIELD_MOVES+1	;joenote - increase field moves that can be listed
.adjustMenuVariablesLoop
	dec e
	jr z, .storeMenuVariables
	ld a, [hli]
	and a ; end of field moves?
	jr z, .storeMenuVariables
	inc b
	dec c
	dec c
	jr .adjustMenuVariablesLoop
.storeMenuVariables
	ld hl, wTopMenuItemY
	ld a, c
	ld [hli], a ; top menu item Y
	ld a, [hFieldMoveMonMenuTopMenuItemX]
	ld [hli], a ; top menu item X
	xor a
	ld [hli], a ; current menu item ID
	inc hl
	ld a, b
	ld [hli], a ; max menu item ID
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; menu watched keys
	xor a
	ld [hl], a
	call HandleMenuInput
	push af
	call LoadScreenTilesFromBuffer1 ; restore saved screen
	pop af
	bit 1, a ; was the B button pressed?
	jp nz, .loop
; if the B button wasn't pressed
	ld a, [wMaxMenuItem]
	ld b, a
	ld a, [wCurrentMenuItem] ; menu selection
	cp b
	jp z, .exitMenu ; if the player chose Cancel
	dec b
	cp b
	jr z, .choseSwitch
	dec b
	cp b
	jp z, .choseStats
	ld c, a
	ld b, 0
	ld hl, wFieldMoves
	add hl, bc
	jp .choseOutOfBattleMove
.choseSwitch
	ld a, [wPartyCount]
	cp 2 ; is there more than one pokemon in the party?
	jp c, StartMenu_Pokemon ; if not, no switching
	call SwitchPartyMon_InitVarOrSwapData ; init [wMenuItemToSwap]
	ld a, SWAP_MONS_PARTY_MENU
	ld [wPartyMenuTypeOrMessageID], a
	call GoBackToPartyMenu
	jp .checkIfPokemonChosen
.choseStats
	call ClearSprites
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a
	predef StatusScreenLoop
	call ReloadMapData
	jp StartMenu_Pokemon
.choseOutOfBattleMove
	push hl
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	pop hl
	ld a, [hl]
	dec a
	add a
	ld b, 0
	ld c, a
	ld hl, .outOfBattleMovePointers
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wObtainedBadges] ; badges obtained
	jp hl
.outOfBattleMovePointers
	dw .cut
	dw .fly
	dw .surf
	dw .surf
	dw .strength
	dw .flash
	dw .dig
	dw .teleport
	dw .softboiled
.fly
	bit 2, a ; does the player have the Thunder Badge?
	jp z, .newBadgeRequired
	call CheckIfInOutsideMap
	jr z, .canFly
	call .checkifforest	;allow flying out of forest maps
	jr z, .canFly
	ld a, [wWhichPokemon]
	ld hl, wPartyMonNicks
	call GetPartyMonName
	ld hl, .cannotFlyHereText
	call PrintText
	jp .loop
.canFly
	call ChooseFlyDestination
	ld a, [wStatusFlags6]
	bit 3, a ; did the player decide to fly?
	push af
	call nz, .reset_safari ;make sure to reset the safari zone
	pop af
	jp nz, .goBackToMap
	call LoadFontTilePatterns
	ld hl, wStatusFlags4
	set 1, [hl]
	jp StartMenu_Pokemon
.cut
	bit 1, a ; does the player have the Cascade Badge?
	jp z, .newBadgeRequired
	predef UsedCut
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	jp CloseTextDisplay
.surf
	bit 4, a ; does the player have the Soul Badge?
	jp z, .newBadgeRequired
	callba IsSurfingAllowed
	ld hl, wStatusFlags1
	bit 1, [hl]
	res 1, [hl]
	jp z, .loop
	ld a, SURFBOARD
	ld [wcf91], a
	ld [wPseudoItemID], a
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.strength
	bit 3, a ; does the player have the Rainbow Badge?
	jp z, .newBadgeRequired
	predef PrintStrengthTxt
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.flash
	bit 0, a ; does the player have the Boulder Badge?
	jp z, .newBadgeRequired
	ld a, [wMapPalOffset]
	cp 6 ; is the screen dark?
	jr nz, .notDark
	ld hl, wStatusFlags2
	set 7, [hl] ; the map script plays the light-up animation
	jr .flashText
.notDark
	xor a
	ld [wMapPalOffset], a
.flashText
	ld hl, .flashLightsAreaText
	call PrintText
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.flashLightsAreaText
	TX_FAR _FlashLightsAreaText
	db "@"
.dig
	ld a, ESCAPE_ROPE
	ld [wcf91], a
	ld [wPseudoItemID], a
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, .loop
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.teleport
;	call CheckIfInOutsideMap
;	jr z, .canTeleport
;	call .checkifforest	;allow teleporting out of forest maps
;	jr z, .canTeleport
;	ld a, [wWhichPokemon]
;	ld hl, wPartyMonNicks
;	call GetPartyMonName
;	ld hl, .cannotUseTeleportNowText
;	call PrintText
;	jp .loop
;.canTeleport
	ld hl, .warpToLastPokemonCenterText
	call PrintText
	call .reset_safari	;make sure to reset the safari zone
	ld hl, wStatusFlags6
	set 3, [hl]
	set 6, [hl]
	ld hl, wStatusFlags4
	set 1, [hl]
	res 4, [hl]
	ld c, 60
	call DelayFrames
	call GBPalWhiteOutWithDelay3
	jp .goBackToMap
.warpToLastPokemonCenterText
	TX_FAR _WarpToLastPokemonCenterText
	db "@"
.cannotUseTeleportNowText
	TX_FAR _CannotUseTeleportNowText
	db "@"
.cannotFlyHereText
	TX_FAR _CannotFlyHereText
	db "@"
.softboiled
	ld hl, wPartyMon1MaxHP
	ld a, [wWhichPokemon]
	ld bc, wPartyMon2 - wPartyMon1
	call AddNTimes
	ld a, [hli]
	ld [H_DIVIDEND], a
	ld a, [hl]
	ld [H_DIVIDEND + 1], a
	ld a, 5
	ld [H_DIVISOR], a
	ld b, 2 ; number of bytes
	call Divide
	ld bc, wPartyMon1HP - wPartyMon1MaxHP
	add hl, bc
	ld a, [hld]
	ld b, a
	ld a, [H_QUOTIENT + 3]
	sub b
	ld b, [hl]
	ld a, [H_QUOTIENT + 2]
	sbc b
	jp nc, .notHealthyEnough
	ld a, [wPartyAndBillsPCSavedMenuItem]
	push af
	ld a, POTION
	ld [wcf91], a
	ld [wPseudoItemID], a
	call UseItem
	pop af
	ld [wPartyAndBillsPCSavedMenuItem], a
	jp .loop
.notHealthyEnough ; if current HP is less than 1/5 of max HP
	ld hl, .notHealthyEnoughText
	call PrintText
	jp .loop
.notHealthyEnoughText
	TX_FAR _NotHealthyEnoughText
	db "@"
.goBackToMap
	call RestoreScreenTilesAndReloadTilePatterns
	jp CloseTextDisplay
.newBadgeRequired
	ld hl, .newBadgeRequiredText
	call PrintText
	jp .loop
.reset_safari
	;reset safari zone
	ResetEvent EVENT_IN_SAFARI_ZONE
	xor a
	ld [wNumSafariBalls], a
	ld [wSafariZoneEntranceCurScript], a
	ret
.checkifforest
	;used for fly and teleport
	ld a, [wCurMapTileset]
	cp FOREST
	ret
.newBadgeRequiredText
	TX_FAR _NewBadgeRequiredText
	db "@"

; writes a blank tile to all possible menu cursor positions on the party menu
ErasePartyMenuCursors:
	coord hl, 0, 1
	ld bc, 2 * 20 ; menu cursor positions are 2 rows apart
	ld a, 6 ; 6 menu cursor positions
.loop
	ld [hl], " "
	add hl, bc
	dec a
	jr nz, .loop
	ret

ItemMenuLoop:
	; skip the palette reset while an item icon session is active: it
	; overwrites the borrowed icon slot and attributes, graying the icon
	; until the bag screen redraws it (the bag screen refills the
	; palettes itself via Refresh -> LoadGBPal)
	ld a, [wItemIconState]
	and a
	jr nz, .iconSessionOn
	call RunDefaultPaletteCommand	;GBCNote - make sure this comes first for GBC enhanced colors
.iconSessionOn
	call LoadScreenTilesFromBuffer2DisableBGTransfer ; restore saved screen

StartMenu_Item:
	ld a, [wLinkState]
	dec a ; is the player in the Colosseum or Trade Centre?
	jr nz, .notInCableClubRoom
	ld hl, CannotUseItemsHereText
	call PrintText
	jr .exitMenu
.notInCableClubRoom
	xor a
	ld [wPrintItemPrices], a
	ld a, [wBagSavedMenuItem]
	ld [wCurrentMenuItem], a
	farcall BagScreen ; full screen bag: carry clear = item chosen
	ld a, [wCurrentMenuItem]
	ld [wBagSavedMenuItem], a
	jr nc, .choseItem
.exitMenu
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	; the item icon's GBC attributes still point the 3x3 cells it covered
	; at the borrowed BGP slot after the tiles are restored, tinting the
	; start menu screen until the text display closes. Now that wTileMap
	; holds the restored screen, let the vanilla attribute recompute run:
	; it rewrites every attribute from the tile map and transfers them to
	; the BG map shown while the text box is open.
	callba MakeAndTransferOverworldBGMapAttributes_OpenText
	call UpdateSprites
	jp RedisplayStartMenu
.choseItem
; erase menu cursor (blank each tile in front of an item name)
	ld a, " "
	Coorda 5, 4
	Coorda 5, 6
	Coorda 5, 8
	Coorda 5, 10
	call PlaceUnfilledArrowMenuCursor
	xor a
	ld [wMenuItemToSwap], a
;	ld a, [wcf91]
;	cp BICYCLE
;	jp z, .useOrTossItem
;	cp SURFBOARD	;joenote - fixing surfboard glitch freeze
;	jp z, .useOrTossItem
;.notBicycle1
	ld a, USE_TOSS_MENU_TEMPLATE
	ld [wTextBoxID], a
	call DisplayTextBoxID
	ld hl, wTopMenuItemY
	ld a, 11
	ld [hli], a ; top menu item Y
	ld a, 13
	ld [hli], a ; top menu item X
	xor a
	ld [hli], a ; current menu item ID
	inc hl
	inc a ; a = 1
	ld [hli], a ; max menu item ID
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; menu watched keys
	xor a
	ld [hl], a ; old menu item id
	call HandleMenuInput
	call PlaceUnfilledArrowMenuCursor
	bit 1, a ; was the B button pressed?
	jr z, .useOrTossItem
	jp ItemMenuLoop
.useOrTossItem ; if the player made the choice to use or toss the item
	ld a, [wcf91]
	ld [wPokedexNum], a
	call GetItemName
	call CopyStringToCF4B ; copy name to wcf4b
	ld a, [wCurrentMenuItem] ; 0 = Utiliser, 1 = Jeter
	cp a, 1
	jp z, .tossItem
	; the SURFBOARD/BICYCLE checks below test the item ID: reload it here,
	; the submenu checks above left the menu index (0 for Utiliser) in a
	ld a, [wcf91]
	cp SURFBOARD	;joenote - fixing surfboard glitch freeze, and cannot use surfboard if being forced to ride bike
	jr z, .is_surfboard
	cp BICYCLE
;	jr nz, .notBicycle2
	jr nz, .notBicycle ; dafthunk #4
.is_surfboard
	ld a, [wStatusFlags6]
	bit 5, a
	jr z, .useItem_closeMenu
	ld hl, CannotGetOffHereText
	call PrintText
	jp ItemMenuLoop
;.notBicycle2
;	ld a, [wCurrentMenuItem]
;	and a
;	jr nz, .tossItem
; use item
;	ld [wPseudoItemID], a ; a must be 0 due to above conditional jump
.notBicycle
	xor a
	ld [wPseudoItemID], a
	ld a, [wcf91]
	cp HM01_CUT
	jr nc, .useItem_partyMenu
	ld hl, UsableItems_CloseMenu
	ld de, 1
	call IsInArray
	jr c, .useItem_closeMenu
	ld a, [wcf91]
	ld hl, UsableItems_PartyMenu
	ld de, 1
	call IsInArray
	jr c, .useItem_partyMenu
; bring the overworld sprites back before the item runs: the bag list
; menu keeps them hidden while an item icon session is active
; (wUpdateSpritesEnabled = 0), so the item (e.g. BICYCLE) would otherwise
; play its animation and text with the player invisible
	ld a, 1
	ld [wUpdateSpritesEnabled], a
	call UseItem
	jp ItemMenuLoop
.useItem_closeMenu
	xor a
	ld [wPseudoItemID], a
; same as the generic use path above: redraw the player as soon as USE
; was selected, before the item's animation and text play
	ld a, 1
	ld [wUpdateSpritesEnabled], a
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	and a
	jp z, ItemMenuLoop
	jp CloseStartMenu
.useItem_partyMenu
	ld a, [wUpdateSpritesEnabled]
	push af
	call UseItem
	ld a, [wActionResultOrTookBattleTurn]
	cp $02
	jp z, .partyMenuNotDisplayed
	call GBPalWhiteOutWithDelay3
	call RestoreScreenTilesAndReloadTilePatterns
	pop af
	ld [wUpdateSpritesEnabled], a
	jp StartMenu_Item
.partyMenuNotDisplayed
	pop af
	ld [wUpdateSpritesEnabled], a
	jp ItemMenuLoop
.tossItem
	; Important is never tossable; the CT/CS pocket only tosses
	; TMs (HMs stay blocked in .tossTM)
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .cannotTossItem
	cp BAGCOMPARTMENT_CT
	jr z, .tossTM
	call IsKeyItem
	ld a, [wIsKeyItem]
	and a
	jr nz, .skipAskingQuantity
	call DisplayChooseQuantityMenu
	inc a
	jr z, .tossZeroItems
.skipAskingQuantity
	ld hl, wNumBagItems ; toss from the active compartment list
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_UTILITAIRE
	jr nz, .tossList
	ld hl, wBagUtilityNum
.tossList
	call TossItem
.tossZeroItems
	jp ItemMenuLoop
.tossTM
	ld a, [wcf91]
	cp TM01_MEGA_PUNCH
	jr c, .cannotTossItem ; CS are never tossable
	call DisplayChooseQuantityMenu
	inc a
	jr z, .tossZeroItems
	ld hl, wBagTMQuantities ; unused by the TM branch of TossItem_
	call TossItem
	jp ItemMenuLoop
.cannotTossItem
	ld hl, CannotTossFromBagText
	call PrintText
	jp ItemMenuLoop

CannotUseItemsHereText:
	TX_FAR _CannotUseItemsHereText
	db "@"

CannotTossFromBagText:
	TX_FAR _TooImportantToTossText
	db "@"

CannotGetOffHereText:
	TX_FAR _CannotGetOffHereText
	db "@"

; items which bring up the party menu when used
UsableItems_PartyMenu:
	db MOON_STONE
	db ANTIDOTE
	db BURN_HEAL
	db ICE_HEAL
	db AWAKENING
	db PARLYZ_HEAL
	db FULL_RESTORE
	db MAX_POTION
	db HYPER_POTION
	db SUPER_POTION
	db POTION
	db FIRE_STONE
	db THUNDER_STONE
	db WATER_STONE
	db HP_UP
	db PROTEIN
	db IRON
	db CARBOS
	db CALCIUM
	db ZINC
	db RARE_CANDY
	db LEAF_STONE
	db FULL_HEAL
	db REVIVE
	db MAX_REVIVE
	db FRESH_WATER
	db SODA_POP
	db LEMONADE
	db X_ATTACK
	db X_DEFEND
	db X_SPEED
	db X_SP_ATK
	db X_SP_DEF
	db PP_UP
	db ETHER
	db MAX_ETHER
	db ELIXER
	db MAX_ELIXER
	db M_GENE	;joenote - custom items
	db BERSERK_ADN
	db METAL_COAT  ;dafthunk #19
	db SOUL_STONE
	db MIST_STONE
	db $ff

; items which close the item menu when used
UsableItems_CloseMenu:
	db ESCAPE_ROPE
	db ITEMFINDER
	db POKE_FLUTE
	db OLD_ROD
	db GOOD_ROD
	db SUPER_ROD
	db $ff

StartMenu_TrainerInfo:
; the trainer card covers the whole map view: hide the follower while it
; is shown (see StartMenu_Option)
	ld hl, wFollowerStateFlags
	set 2, [hl]
	ld a, $ff
	ld [wSpriteStateData1 + $f2], a
	call GBPalWhiteOut
	call ClearScreen
	call UpdateSprites
	ld a, [hTilesetType]
	push af
	xor a
	ld [hTilesetType], a
	call DrawTrainerInfo
	predef DrawBadges ; draw badges
	ld b, SET_PAL_TRAINER_CARD
	call RunPaletteCommand
	
	ld a, [wOnSGB]
	and a
	call z, Delay3	;joenote - If on GB-DMG, wait 3 frames for the screen to redraw each third
;	call Delay3
	
	call GBPalNormal
	call WaitForTextScrollButtonPress ; wait for button press
	ld a, SFX_PRESS_AB	;joenote - this menu is the only one that lacks a sfx when you leave
	call PlaySound
	call GBPalWhiteOut
	call LoadFontTilePatterns
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call RunDefaultPaletteCommand
	call ReloadMapData
	
	ld a, [wOnSGB]
	and a
	call z, Delay3	;joenote - If on GB-DMG, wait 3 frames for the screen to redraw each third
;	call Delay3
	
	;call LoadGBPal		;joenote - moved this to RedisplayStartMenu for smoother whiteout transition
	pop af
	ld [hTilesetType], a
	call ReloadTilesetTilePatterns
	jp RedisplayStartMenu

; loads tile patterns and draws everything except for gym leader faces / badges
DrawTrainerInfo:
;joenote - support female trainer sprite
	ld de, RedPicFFront
	lb bc, BANK(RedPicFFront), $01
	ld a, [wGraphicOptions]
	bit BIT_GRAPHIC_FEMALE, a	;check if girl
	jr nz, .next
	ld de, RedPicFront
	lb bc, BANK(RedPicFront), $01
.next
	predef DisplayPicCenteredOrUpperRight
	call DisableLCD
	coord hl, 0, 2
	ld a, " "
	call TrainerInfo_DrawVerticalLine
	coord hl, 1, 2
	call TrainerInfo_DrawVerticalLine
	ld hl, vChars2 + $70
	ld de, vChars2
	ld bc, $70 * 4
	call CopyData
	ld hl, TrainerInfoTextBoxTileGraphics ; trainer info text box tile patterns
	ld de, vChars2 + $770
	ld bc, $0080
	push bc
	call TrainerInfo_FarCopyData
	ld hl, CircleTile
	ld de, vChars2 + $760
	ld bc, $10
	call TrainerInfo_FarCopyData
	pop bc
	ld hl, BadgeNumbersTileGraphics  ; badge number tile patterns
	ld de, vChars1 + $480
	call TrainerInfo_FarCopyData
	ld hl, GymLeaderFaceAndBadgeTileGraphics  ; gym leader face and badge tile patterns
	ld de, vChars2 + $200
	ld bc, $0400
	ld a, BANK(GymLeaderFaceAndBadgeTileGraphics)
	call FarCopyData2
	ld hl, TextBoxGraphics
	ld de, $00d0
	add hl, de ; hl = colon tile pattern
	ld de, vChars1 + $460
	ld bc, $0010
	ld a, $04
	push bc
	call FarCopyData2
	pop bc
	ld hl, TrainerInfoTextBoxTileGraphics + $80  ; background tile pattern
	ld de, vChars1 + $470
	call TrainerInfo_FarCopyData
	call EnableLCD
	ld hl, wTrainerInfoTextBoxWidthPlus1
	ld a, 18 + 1
	ld [hli], a
	dec a
	ld [hli], a
	ld [hl], 1
	coord hl, 0, 0
	call TrainerInfo_DrawTextBox
	ld hl, wTrainerInfoTextBoxWidthPlus1
	ld a, 16 + 1
	ld [hli], a
	dec a
	ld [hli], a
	ld [hl], 3
	coord hl, 1, 10
	call TrainerInfo_DrawTextBox
	coord hl, 0, 10
	ld a, $c7
	call TrainerInfo_DrawVerticalLine
	coord hl, 19, 10
	call TrainerInfo_DrawVerticalLine
	coord hl, 6, 9
	ld de, TrainerInfo_BadgesText
	call PlaceString
	coord hl, 2, 2
	ld de, TrainerInfo_NameMoneyTimeText
	call PlaceString
	coord hl, 7, 2
	ld de, wPlayerName
	call PlaceString
	coord hl, 8, 4
	ld de, wPlayerMoney
	ld c, LEFT_ALIGN | LEADING_ZEROES | 3
	call PrintBCDNumber
	ld [hl], "¥"
	coord hl, 7, 6
	predef PrintPlayTime
	ret

TrainerInfo_FarCopyData:
	ld a, BANK(TrainerInfoTextBoxTileGraphics)
	jp FarCopyData2

TrainerInfo_NameMoneyTimeText:
	db   "Nom:"
	next "Arg.:"
	next "Temps:@"

; $76 is a circle tile
TrainerInfo_BadgesText:
	db $76,"Badges",$76,"@"

; draws a text box on the trainer info screen
; height is always 6
; INPUT:
; hl = destination address
; [wTrainerInfoTextBoxWidthPlus1] = width
; [wTrainerInfoTextBoxWidth] = width - 1
; [wTrainerInfoTextBoxNextRowOffset] = distance from the end of a text box row to the start of the next
TrainerInfo_DrawTextBox:
	ld a, $79 ; upper left corner tile ID
	lb de, $7a, $7b ; top edge and upper right corner tile ID's
	call TrainerInfo_DrawHorizontalEdge ; draw top edge
	call TrainerInfo_NextTextBoxRow
	ld a, [wTrainerInfoTextBoxWidthPlus1]
	ld e, a
	ld d, 0
	ld c, 6 ; height of the text box
.loop
	ld [hl], $7c ; left edge tile ID
	add hl, de
	ld [hl], $78 ; right edge tile ID
	call TrainerInfo_NextTextBoxRow
	dec c
	jr nz, .loop
	ld a, $7d ; lower left corner tile ID
	lb de, $77, $7e ; bottom edge and lower right corner tile ID's

TrainerInfo_DrawHorizontalEdge:
	ld [hli], a ; place left corner tile
	ld a, [wTrainerInfoTextBoxWidth]
	ld c, a
	ld a, d
.loop
	ld [hli], a ; place edge tile
	dec c
	jr nz, .loop
	ld a, e
	ld [hl], a ; place right corner tile
	ret

TrainerInfo_NextTextBoxRow:
	ld a, [wTrainerInfoTextBoxNextRowOffset] ; distance to the start of the next row
.loop
	inc hl
	dec a
	jr nz, .loop
	ret

; draws a vertical line
; INPUT:
; hl = address of top tile in the line
; a = tile ID
TrainerInfo_DrawVerticalLine:
	ld de, SCREEN_WIDTH
	ld c, 8
.loop
	ld [hl], a
	add hl, de
	dec c
	jr nz, .loop
	ret

StartMenu_SaveReset:
	ld a, [wStatusFlags4]
	bit 6, a ; is the player using the link feature?
	jp nz, Init
	predef SaveSAV ; save the game
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	;jp HoldTextDisplayOpen
	jp CloseStartMenu ;joenote - prevent menu from being held open with A button
						;and instead only hold for a single button press

StartMenu_Option:
; the options screen covers the whole map view: hide the follower for as
; long as it is open. bit 2 of wFollowerStateFlags makes FollowerUpdate
; hold the image index at $ff, and the DrawStartMenu hook re-evaluates the
; bit when the start menu is redrawn on the way back
	ld hl, wFollowerStateFlags
	set 2, [hl]
	ld a, $ff
	ld [wSpriteStateData1 + $f2], a
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	call ClearScreen
	call UpdateSprites
	callab DisplayOptionMenu
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call LoadTextBoxTilePatterns
	call UpdateSprites
	call ReloadTilesetTilePatterns
	jp RedisplayStartMenu

SwitchPartyMon:
	call SwitchPartyMon_InitVarOrSwapData ; swap data
	ld a, [wSwappedMenuItem]
	call SwitchPartyMon_ClearGfx
	ld a, [wCurrentMenuItem]
	call SwitchPartyMon_ClearGfx
	jp RedrawPartyMenu__

SwitchPartyMon_ClearGfx:
	push af
	coord hl, 0, 0
	ld bc, SCREEN_WIDTH * 2
	call AddNTimes
	ld c, SCREEN_WIDTH * 2
	ld a, " "
.clearMonBGLoop ; clear the mon's row in the party menu
	ld [hli], a
	dec c
	jr nz, .clearMonBGLoop
	pop af
	ld hl, wOAMBuffer
	ld bc, $10
	call AddNTimes
	ld de, $4
	ld c, e
.clearMonOAMLoop
	ld [hl], $a0
	add hl, de
	dec c
	jr nz, .clearMonOAMLoop
	call WaitForSoundToFinish
	ld a, SFX_SWAP
	jp PlaySound

SwitchPartyMon_InitVarOrSwapData:
; This is used to initialise [wMenuItemToSwap] and to actually swap the data.
	ld a, [wMenuItemToSwap]
	and a ; has [wMenuItemToSwap] been initialised yet?
	jr nz, .pickedMonsToSwap
; If not, initialise [wMenuItemToSwap] so that it matches the current mon.
	ld a, [wWhichPokemon]
	inc a ; [wMenuItemToSwap] counts from 1
	ld [wMenuItemToSwap], a
	ret
.pickedMonsToSwap
	xor a
	ld [wPartyMenuTypeOrMessageID], a
	ld a, [wMenuItemToSwap]
	dec a
	ld b, a
	ld a, [wCurrentMenuItem]
	ld [wSwappedMenuItem], a
	cp b ; swapping a mon with itself?
	jr nz, .swappingDifferentMons
; can't swap a mon with itself
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	ret
.swappingDifferentMons
	ld a, b
	ld [wMenuItemToSwap], a

	call SwapTempFieldMoves ;joenote - for field move slot

	push hl
	push de
	ld hl, wPartySpecies
	ld d, h
	ld e, l
	ld a, [wCurrentMenuItem]
	add l
	ld l, a
	jr nc, .noCarry
	inc h
.noCarry
	ld a, [wMenuItemToSwap]
	add e
	ld e, a
	jr nc, .noCarry2
	inc d
.noCarry2
	ld a, [hl]
	ld [hSwapTemp], a
	ld a, [de]
	ld [hl], a
	ld a, [hSwapTemp]
	ld [de], a
	ld hl, wPartyMons
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wCurrentMenuItem]
	call AddNTimes
	push hl
	ld hl, wPartyMons
	ld bc, wPartyMon2 - wPartyMon1
	ld a, [wMenuItemToSwap]
	call AddNTimes
	pop de
	ld c, wPartyMon2 - wPartyMon1
; swap both mon structs in place, no temp buffer
.swapMonStructLoop
	ld a, [de]
	ld b, a
	ld a, [hl]
	ld [de], a
	ld a, b
	ld [hl], a
	inc hl
	inc de
	dec c
	jr nz, .swapMonStructLoop
	ld hl, wPartyMonOT
	ld a, [wCurrentMenuItem]
	call SkipFixedLengthTextEntries
	push hl
	ld hl, wPartyMonOT
	ld a, [wMenuItemToSwap]
	call SkipFixedLengthTextEntries
	pop de
	ld c, NAME_LENGTH
.swapOTLoop
	ld a, [de]
	ld b, a
	ld a, [hl]
	ld [de], a
	ld a, b
	ld [hl], a
	inc hl
	inc de
	dec c
	jr nz, .swapOTLoop
	ld hl, wPartyMonNicks
	ld a, [wCurrentMenuItem]
	call SkipFixedLengthTextEntries
	push hl
	ld hl, wPartyMonNicks
	ld a, [wMenuItemToSwap]
	call SkipFixedLengthTextEntries
	pop de
	ld c, NAME_LENGTH
.swapNickLoop
	ld a, [de]
	ld b, a
	ld a, [hl]
	ld [de], a
	ld a, b
	ld [hl], a
	inc hl
	inc de
	dec c
	jr nz, .swapNickLoop
	ld a, [wMenuItemToSwap]
	ld [wSwappedMenuItem], a
	xor a
	ld [wMenuItemToSwap], a
	ld [wPartyMenuTypeOrMessageID], a
	pop de
	pop hl
	ret

SwapTempFieldMoves:	;joenote - for field move slot
	push hl
	push bc
	push de
	
	ld a, [wCurrentMenuItem]
	ld c, a
	ld b,0
	ld hl, wTempFieldMoveSlots
	add hl, bc
	ld d, h
	ld e, l
	
	ld a, [wMenuItemToSwap]
	ld c, a
	ld b,0
	ld hl, wTempFieldMoveSlots
	add hl, bc
	
	ld a, [de]
	ld b, a
	ld a, [hl]
	ld [de], a
	ld a, b
	ld [hl], a
	
	pop de
	pop bc
	pop hl
	ret

; PureRGBnote: ADDED: we can change boxes whenever we want.
StartMenu_PortablePC::
	ld a, [wCurrentMenuItem]
	ld [wBattleAndStartSavedMenuItem], a ; save current menu selection
	ld a, [wMapTextPtr]
	ld b, a
	ld a, [wMapTextPtr + 1]
	ld c, a
	push bc ; save the current maptextptr for later because that property can be modified by changing boxes
	call SaveScreenTilesToBuffer2 ; copy background from wTileMap to wTileMapBackup2
	callfar LoadBillsPCExtraTiles
	farcall ChangeBox
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call Delay3 ; allow the old screen to load before putting back the textbox tile patterns
	call UpdateSprites
	pop bc ; recover the original maptextptr in case we changed the value by changing boxes
	ld a, b
	ld [wMapTextPtr], a 
	ld a, c
	ld [wMapTextPtr + 1], a
.done
	jp RedisplayStartMenu

; ADDED: the Lecteur (music player) START menu entry, shown once
; EVENT_GOT_MUSIC_PLAYER is set (see DrawStartMenu)
StartMenu_MusicPlayer::
; the sound test screen covers the whole map view: hide the follower for as
; long as it is open, like StartMenu_Option does
	ld hl, wFollowerStateFlags
	set 2, [hl]
	ld a, $ff
	ld [wSpriteStateData1 + $f2], a
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	call ClearScreen
	call UpdateSprites
	ld a, $01
	ld [H_AUTOBGTRANSFERENABLED], a ; the sound test menu expects auto transfer enabled
	ld de, KeysLogoGraphics
	ld hl, vChars1 + $400
	lb bc, BANK(KeysLogoGraphics), (KeysLogoGraphicsEnd - KeysLogoGraphics) / $10
	call CopyVideoData ; load the button icon tiles used by the music player prompts
	callfar DisplaySoundTestMenu
	call LoadScreenTilesFromBuffer2 ; restore saved screen
	call LoadTextBoxTilePatterns
	call UpdateSprites
	call ReloadTilesetTilePatterns
	jp RedisplayStartMenu
