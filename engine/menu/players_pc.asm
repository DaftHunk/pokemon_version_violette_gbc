PlayerPC:
	ld hl, wStatusFlags5
	set 6, [hl]
	ld a, ITEM_NAME
	ld [wNameListType], a
	call SaveScreenTilesToBuffer1
	xor a
	ld [wBagSavedMenuItem], a
	ld [wParentMenuItem], a
	ld a, [wMiscFlags]
	bit BIT_USING_GENERIC_PC, a ; accessing player's PC through another PC?
	jr nz, PlayerPCMenu
; accessing it directly
	ld a, SFX_TURN_ON_PC
	call PlaySound
	ld hl, TurnedOnPC2Text
	call PrintText

PlayerPCMenu:
	ld a, [wParentMenuItem]
	ld [wCurrentMenuItem], a
	ld hl, wMiscFlags
	set BIT_NO_MENU_BUTTON_SOUND, [hl]
	res BIT_NO_SPRITE_UPDATES, [hl]
	call LoadScreenTilesFromBuffer2
	callba MakeAndTransferOverworldBGMapAttributes_OpenText ; the bag screen pointed the icon cells at the borrowed palette in the BG attributes: recompute them from the map like a text box opening does
	coord hl, 0, 0
	ld b, $6 ; 3 entries: one row less than the vanilla 4-entry menu
	ld c, $e
	call TextBoxBorder
	call UpdateSprites
	coord hl, 2, 2
	ld de, PlayersPCMenuEntries
	call PlaceString
	ld hl, wTopMenuItemY
	ld a, 2
	ld [hli], a ; wTopMenuItemY
	dec a
	ld [hli], a ; wTopMenuItemX
	inc hl
	inc hl
	ld a, 2
	ld [hli], a ; wMaxMenuItem
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; wMenuWatchedKeys
	xor a
	ld [hl], a
	ld hl, wListScrollOffset
	ld [hli], a ; wListScrollOffset
	ld [hl], a ; wMenuWatchMovingOutOfBounds
	ld [wPlayerMonNumber], a
	ld hl, WhatDoYouWantText
	call PrintText
	call HandleMenuInput
	bit 1, a
	jp nz, ExitPlayerPC
	call PlaceUnfilledArrowMenuCursor
	ld a, [wCurrentMenuItem]
	ld [wParentMenuItem], a
	and a
	jp z, PlayerPCWithdraw
	dec a
	jp z, PlayerPCDeposit
	jp ExitPlayerPC

ExitPlayerPC:
	ld a, [wMiscFlags]
	bit BIT_USING_GENERIC_PC, a ; accessing player's PC through another PC?
	jr nz, .next
; accessing it directly
	ld a, SFX_TURN_OFF_PC
	call PlaySound
	call WaitForSoundToFinish
.next
	ld hl, wMiscFlags
	res BIT_NO_MENU_BUTTON_SOUND, [hl]
	call LoadScreenTilesFromBuffer2
	xor a
	ld [wListScrollOffset], a
	ld [wBagSavedMenuItem], a
	ld hl, wStatusFlags5
	res 6, [hl]
	xor a
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ret

; the full screen PC box. A opens the Retirer/Jeter popup, B returns
; to the PC menu.
PlayerPCWithdraw:
	xor a
	ld [wCurrentMenuItem], a
	ld [wListScrollOffset], a
	ld [wBagScreenCursor], a ; start the box list from the top
	ld [wBagScreenScroll], a
.withdrawLoop
	ld a, BAGSCREEN_MODE_PC
	ld [wBagScreenMode], a
	farcall BagScreen ; the PC box: carry clear = item chosen
	jp c, PlayerPCMenu
; contextual popup: Retirer or Jeter
	ld a, " "
	Coorda 5, 4
	Coorda 5, 6
	Coorda 5, 8
	Coorda 5, 10
	call PlaceUnfilledArrowMenuCursor
	xor a
	ld [wMenuItemToSwap], a
	ld a, WITHDRAW_TOSS_MENU_TEMPLATE
	ld [wTextBoxID], a
	call DisplayTextBoxID
	ld hl, wTopMenuItemY
	ld a, 11
	ld [hli], a ; top menu item Y
	ld a, 11
	ld [hli], a ; top menu item X (cursor col; text starts at col 12)
	xor a
	ld [hli], a ; current menu item ID
	inc hl
	inc a
	ld [hli], a ; max menu item ID
	ld a, A_BUTTON | B_BUTTON
	ld [hli], a ; menu watched keys
	xor a
	ld [hl], a ; old menu item id
	call HandleMenuInput
	call PlaceUnfilledArrowMenuCursor
	bit 1, a
	jp nz, .withdrawLoop ; B: back to the screen
	ld a, [wCurrentMenuItem] ; 0 = Retirer, 1 = Jeter
	and a
	jr z, .withdrawItem
; toss the chosen box entry
	callba PCIsImportantItem
	jr nc, .tossEntry
.tooImportant
	ld hl, PCTooImportantText
	call PrintText
	jp .withdrawLoop
.tossEntry
	call PCChooseQuantity
	jp c, .withdrawLoop
	ld hl, wNumBoxItems
	call TossItem ; home trampoline: TossItem_ reads the list in hl
	jp .withdrawLoop
.withdrawItem
	call PCChooseQuantity
	jp c, .withdrawLoop
	ld hl, wNumBagItems
	call AddItemToInventory ; routed to the item's compartment
	jr c, .withdrew
.cannotCarry
	ld hl, CantCarryMoreText
	call PrintText
	jp .withdrawLoop
.withdrew
	ld hl, wNumBoxItems
	call RemoveItemFromInventory
	call WaitForSoundToFinish
	ld a, SFX_WITHDRAW_DEPOSIT
	call PlaySound
	call WaitForSoundToFinish
	ld a, [wcf91]
	ld [wPokedexNum], a
	call GetItemName ; the stored/withdrew texts read the name at wcd6d
	ld hl, WithdrewItemText
	call PrintText
	jp .withdrawLoop

; the full screen bag in deposit mode: A hands the chosen item to the
; PC box, B returns to the PC menu. Every pocket is reachable, so
; Important items can be stored (the item id and source compartment
; travel in wcf91 / wBagScreenCompartment).
PlayerPCDeposit:
	xor a
	ld [wCurrentMenuItem], a
	ld [wListScrollOffset], a
	ld [wBagScreenCursor], a ; start the bag lists from the top
	ld [wBagScreenScroll], a
.depositLoop
	ld a, BAGSCREEN_MODE_STOCK
	ld [wBagScreenMode], a
	farcall BagScreen ; the bag in deposit mode: carry clear = item chosen
	jp c, PlayerPCMenu
	ld a, [wcf91]
	cp HM01_CUT
	jr c, .depositItem
	cp TM01_MEGA_PUNCH
	jr nc, .depositItem
; HMs stay with the player
	ld hl, PCTooImportantText
	call PrintText
	jp .depositLoop
.depositItem
	call PCChooseQuantity
	jp c, .depositLoop
	ld hl, wNumBoxItems
	call AddItemToInventory ; plain box insert (capacity 20 types)
	jr nc, .noRoom
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .depositImportant
	cp BAGCOMPARTMENT_CT
	jr z, .depositTM
	cp BAGCOMPARTMENT_UTILITAIRE
	jr z, .depositUtility
	ld hl, wNumBagItems
	jr .depositRemove
.depositUtility
	ld hl, wBagUtilityNum
.depositRemove
	call RemoveItemFromInventory
	jr .stored
.depositImportant
	callba PCDepositImportant ; clear the bitmask bit
	jr .stored
.depositTM
	callba PCDepositTM ; subtract from the bag TM table
.stored
	call WaitForSoundToFinish
	ld a, SFX_WITHDRAW_DEPOSIT
	call PlaySound
	call WaitForSoundToFinish
	ld a, [wcf91]
	ld [wPokedexNum], a
	call GetItemName ; the stored/withdrew texts read the name at wcd6d
	ld hl, ItemWasStoredText
	call PrintText
	jp .depositLoop
.noRoom
	ld hl, NoRoomToStoreText
	call PrintText
	jp .depositLoop

; prompt for the quantity, bounded by wMaxItemQuantity (the screen
; sets it to the chosen entry's quantity); single copies skip the
; prompt. Carry set = cancelled with B. [wItemQuantity] = quantity.
PCChooseQuantity:
	ld a, [wMaxItemQuantity]
	dec a
	jr z, .single
	call DisplayChooseQuantityMenu
	inc a
	jr z, .cancelled
	and a
	ret
.single
	ld a, 1
	ld [wItemQuantity], a
	and a
	ret
.cancelled
	scf
	ret

PlayersPCMenuEntries:
	db   "Retirer objet"
	next "Stocker objet"
	next "Déconnexion@"

TurnedOnPC2Text:
	TX_FAR _TurnedOnPC2Text
	db "@"

WhatDoYouWantText:
	TX_FAR _WhatDoYouWantText
	db "@"

ItemWasStoredText:
	TX_FAR _ItemWasStoredText
	db "@"

NoRoomToStoreText:
	TX_FAR _NoRoomToStoreText
	db "@"

WithdrewItemText:
	TX_FAR _WithdrewItemText
	db "@"

CantCarryMoreText:
	TX_FAR _CantCarryMoreText
	db "@"

PCTooImportantText:
	TX_FAR _TooImportantToTossText
	db "@"
