DisplayPokemartDialogue_:
	ld a, [wListScrollOffset]
	ld [wSavedListScrollOffset], a
	call UpdateSprites
	xor a
	ld [wBoughtOrSoldItemInMart], a
.loop
	xor a
	ld [wListScrollOffset], a
	ld [wCurrentMenuItem], a
	ld [wPlayerMonNumber], a
	inc a
	ld [wPrintItemPrices], a
	ld a, MONEY_BOX
	ld [wTextBoxID], a
	call DisplayTextBoxID
	ld a, BUY_SELL_QUIT_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID

; This code is useless. It copies the address of the pokemart's inventory to hl,
; but the address is never used.
	ld hl, wItemListPointer
	ld a, [hli]
	ld l, [hl]
	ld h, a

	ld a, [wMenuExitMethod]
	cp CANCELLED_MENU
	jp z, .done
	ld a, [wChosenMenuItem]
	and a ; buying?
	jp z, .buyMenu
	dec a ; selling?
	jp z, .sellMenu
	dec a ; quitting?
	jp z, .done
.sellMenu
	ld a, INIT_BAG_ITEM_LIST
	ld [wInitListType], a
	callab InitList ; sets wItemPrices for GetItemPrice
	callba MartBagSellableCount
	and a
	jp z, .bagEmpty
	xor a
	ld [wBagScreenCursor], a ; start the mart lists from the top: the
	ld [wBagScreenScroll], a ; persisted bag position does not fit them
	ld hl, PokemonSellingGreetingText
	call PrintText
	call SaveScreenTilesToBuffer1 ; save screen
.sellMenuLoop
	ld a, BAGSCREEN_MODE_VENTE
	ld [wBagScreenMode], a
	farcall BagScreen ; the bag in sell mode: carry clear = item chosen
	jp c, .returnToMainPokemartMenu ; if the player closed the menu
.confirmItemSale ; if the player is trying to sell a specific item
	ld a, PRICEDITEMLISTMENU
	ld [wListMenuID], a
	ld [hHalveItemPrices], a ; halve prices when selling
	call GetItemPrice ; the screen chose the item: fill hItemPrice
	call DisplayChooseQuantityMenu
	inc a
	jr z, .sellMenuLoop ; if the player closed the choose quantity menu with the B button
	ld hl, PokemartTellSellPriceText
	lb bc, 14, 1 ; location that PrintText always prints to, this is useless
	call PrintText
	coord hl, 14, 7
	lb bc, 8, 15
	ld a, TWO_OPTION_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; yes/no menu
	ld a, [wMenuExitMethod]
	cp CHOSE_SECOND_ITEM
	jr z, .sellMenuLoop ; if the player chose No or pressed the B button

; The following code is supposed to check if the player chose No, but the above
; check already catches it.
	ld a, [wChosenMenuItem]
	dec a
	jr z, .sellMenuLoop

.sellItem
	ld a, [wBoughtOrSoldItemInMart]
	and a
	jr nz, .skipSettingFlag1
	inc a
	ld [wBoughtOrSoldItemInMart], a
.skipSettingFlag1
	ld de, wPlayerMoney + 2
	ld hl, $ffa1 ; total price of items
	ld c, 3 ; length of money in bytes
	predef AddBCDPredef ; add without the vanilla money box redraw: the
	; bag screen owns the money display in mart mode
	ld a, SFX_PURCHASE
	call PlaySoundWaitForCurrent
	call WaitForSoundToFinish
	; remove the sold quantity from the pocket that owns the item
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_UTILITAIRE
	jr z, .soldUtility
	cp BAGCOMPARTMENT_CT
	jr z, .soldTM
	ld hl, wNumBagItems
	call RemoveItemFromInventory
	jp .sellMenuLoop
.soldUtility
	ld hl, wBagUtilityNum
	call RemoveItemFromInventory
	jp .sellMenuLoop
.soldTM
	callba MartSellTM
	jp .sellMenuLoop
.bagEmpty
	ld hl, PokemartItemBagEmptyText
	call PrintText
	call SaveScreenTilesToBuffer1
	jp .returnToMainPokemartMenu
.buyMenu
	ld a, INIT_OTHER_ITEM_LIST
	ld [wInitListType], a
	callab InitList ; sets wItemPrices for GetItemPrice
	xor a
	ld [hHalveItemPrices], a ; a sell session may have left the halve
	; flag set: the buy list must show full prices
	ld [wBagScreenCursor], a ; start the mart lists from the top: the
	ld [wBagScreenScroll], a ; persisted bag position does not fit them
	ld hl, PokemartBuyingGreetingText
	call PrintText
	call SaveScreenTilesToBuffer1
.buyMenuLoop
	ld a, BAGSCREEN_MODE_ACHAT
	ld [wBagScreenMode], a
	farcall BagScreen ; shop stock on the bag screen: carry clear = item chosen
	jp c, .returnToMainPokemartMenu ; if the player closed the menu
	callba IsMartItemLocked
	jr nz, .itemAvailable
	ld hl, PokemartItemLockedText
	call PrintText
	jp .buyMenuLoop ; same pattern as the bought-item message
.itemAvailable
	ld a, PRICEDITEMLISTMENU
	ld [wListMenuID], a
	xor a
	ld [hHalveItemPrices], a ; don't halve item prices when buying
	call GetItemPrice ; the screen chose the item: fill hItemPrice
	ld a, [wcf91]
	cp OLD_ROD
	jr z, .uniqueBuy ; the rod is a one-of-a-kind item
	call DisplayChooseQuantityMenu
	inc a
	jr z, .buyMenuLoop ; if the player closed the choose quantity menu with the B button
	jr .confirmBuy
.uniqueBuy
	ld a, 1
	ld [wItemQuantity], a
	ld hl, hItemPrice ; quantity 1: the total is the unit price
	ld de, hMoney
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
.confirmBuy
	ld a, [wcf91] ; item ID
	ld [wPokedexNum], a ; store item ID for GetItemName
	call GetItemName
	call CopyStringToCF4B ; copy name to wcf4b
	ld hl, PokemartTellBuyPriceText
	call PrintText
	coord hl, 14, 7
	lb bc, 8, 15
	ld a, TWO_OPTION_MENU
	ld [wTextBoxID], a
	call DisplayTextBoxID ; yes/no menu
	ld a, [wMenuExitMethod]
	cp CHOSE_SECOND_ITEM
	jp z, .buyMenuLoop ; if the player chose No or pressed the B button

; The following code is supposed to check if the player chose No, but the above
; check already catches it.
	ld a, [wChosenMenuItem]
	dec a
	jr z, .buyMenuLoop

.buyItem
	call .isThereEnoughMoney
	jr c, .notEnoughMoney
	ld hl, wNumBagItems
	call AddItemToInventory
	jr nc, .bagFull
	ld de, wPlayerMoney + 2
	ld hl, hMoney + 2 ; total price of items
	ld c, 3 ; length of money in bytes
	predef SubBCDPredef ; subtract without the vanilla money box redraw:
	; the bag screen owns the money display in mart mode (the funds check
	; above already ran the same comparison)
	ld a, [wcf91]
	cp OLD_ROD
	jr nz, .notUniqueItem
	ResetEvent EVENT_NOT_BOUGHT_OLD_ROD ; unique: can never be bought again
.notUniqueItem
	ld a, [wBoughtOrSoldItemInMart]
	and a
	jr nz, .skipSettingFlag2
	ld a, 1
	ld [wBoughtOrSoldItemInMart], a
.skipSettingFlag2
	ld a, SFX_PURCHASE
	call PlaySoundWaitForCurrent
	call WaitForSoundToFinish
	ld hl, PokemartBoughtItemText
	call PrintText
	jp .buyMenuLoop
.returnToMainPokemartMenu
	callba EndItemIconSession ; direct buy exits skip the screen's B path
	call UpdateSprites
	call LoadScreenTilesFromBuffer1
	callba MakeAndTransferOverworldBGMapAttributes_OpenText ; the bag screen pointed the icon cells at the borrowed palette in the BG attributes: recompute them from the map like a text box opening does
	ld a, MONEY_BOX
	ld [wTextBoxID], a
	call DisplayTextBoxID
	ld hl, PokemartAnythingElseText
	call PrintText
	jp .loop
.isThereEnoughMoney
	ld de, wPlayerMoney
	ld hl, hMoney
	ld c, 3 ; length of money in bytes
	jp StringCmp
.notEnoughMoney
	ld hl, PokemartNotEnoughMoneyText
	call PrintText
	jr .returnToMainPokemartMenu
.bagFull
	callba BagPrintFullText ; names the full compartment
	jr .returnToMainPokemartMenu
.done
	ld hl, PokemartThankYouText
	call PrintText
	ld a, 1
	ld [wUpdateSpritesEnabled], a
	call UpdateSprites
	ld a, [wSavedListScrollOffset]
	ld [wListScrollOffset], a
	ret

PokemartBuyingGreetingText:
	TX_FAR _PokemartBuyingGreetingText
	db "@"

PokemartTellBuyPriceText:
	TX_FAR _PokemartTellBuyPriceText
	db "@"

PokemartBoughtItemText:
	TX_FAR _PokemartBoughtItemText
	db "@"

PokemartNotEnoughMoneyText:
	TX_FAR _PokemartNotEnoughMoneyText
	db "@"

PokemartItemLockedText:
	TX_FAR _PokemartItemLockedText
	db "@"

PokemonSellingGreetingText:
	TX_FAR _PokemonSellingGreetingText
	db "@"

PokemartTellSellPriceText:
	TX_FAR _PokemartTellSellPriceText
	db "@"

PokemartItemBagEmptyText:
	TX_FAR _PokemartItemBagEmptyText
	db "@"

PokemartThankYouText:
	TX_FAR _PokemartThankYouText
	db "@"

PokemartAnythingElseText:
	TX_FAR _PokemartAnythingElseText
	db "@"
