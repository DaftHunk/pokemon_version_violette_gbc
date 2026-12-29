;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Full screen bag
; Replaces DisplayListMenuID in the START menu item flow.
; Also the mart screens, the player PC and the battle bag:
; wBagScreenMode picks the bag (SAC), the shop stock (ACHAT), the bag
; in sell mode (VENTE, Important/HMs refused), the PC box (PC, single
; list, no arrows), the bag in deposit mode (STOCK: A hands the item
; to the caller which stores it in the PC box) or the battle bag
; (COMBAT: Objet and Important pockets only, A uses the item).
; Layout (20x18), based on the mart buy list (LIST_MENU_BOX geometry):
;   rows 0-2   banner: ◄ $D3 (0,1), compartment name (2,1),
;              count/capacity (14-18,1), ► $D4 (19,1)
;   rows 3-7   left panel walls (0 and 4), START logo (1,4), "Tri" (1,6)
;   rows 8-12  item icon frame (cols 0-4), 3x3 icon at (1,9)-(3,11)
;              drawn by BagScreenDrawIcon from the item icon gfx
;   rows 4-11  four entries: ▶ (5,Y), name (6,Y), ×N (14-16,Y+1), Y = 4,6,8,10
;   rows 3-11  list right wall (19), $D5 at (18,11) when items sit below,
;              $D6 at (18,3) when items sit above the window
;   rows 12-17 description box: 2 lines at (1,14) and (1,16),
;              no scrolling, no button wait (BagScreenPrintItemDescription)
; Input: none. Output: carry clear = item chosen ([wcf91] = item id,
; [wWhichPokemon] = absolute entry index, [wCurrentMenuItem] = displayed
; row for wBagSavedMenuItem). Carry set = B pressed.
; START sorts the active list; SELECT grabs an entry (▷ marker) in
; Objet/Utilitaire, ▲▼ move, SELECT or A drops it (swap), B cancels.
; This file lives in the func_bag.asm bank so the compartment tables,
; SortItems and GetBagItemQuantity are reachable with plain calls.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

BagScreen:
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	ld a, 1
	ld [hJoy7], a ; joypad state update flag
	ld hl, wStatusFlags5
	set 6, [hl] ; turn off letter printing delay
	xor a
	ld [wListMenuID], a
	ld [wUpdateSpritesEnabled], a ; hide overworld sprites behind the screen
	call UpdateSprites
	; clamp the persisted compartment
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_COUNT
	jr c, .compartmentMaybeCombat
	xor a
	ld [wBagScreenCompartment], a
.compartmentMaybeCombat
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr nz, .compartmentOk
	; the battle bag shows Objet and Important only
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .compartmentOk
	xor a
	ld [wBagScreenCompartment], a
.compartmentOk
	; keep the persisted cursor and scroll so returning from the item
	; popup lands back on the same entry (PureRGB-style) instead of the
	; top of the list; Refresh clamps the cursor and AdjustScroll fixes
	; the scroll. Only validate the cursor: WRAM is garbage at the first
	; open after boot (valid indices are below 60, the CT pocket is the
	; longest list).
	ld a, [wBagScreenCursor]
	cp 60
	jr c, .cursorOk
	xor a
	ld [wBagScreenCursor], a
.cursorOk
	xor a
	ld [wBagScreenSwapIndex], a
	call BagScreenRefresh
.mainLoop
	call BagScreenDrawCursor
.poll
	call DelayFrame
	call JoypadLowSensitivity
	ld a, [hJoyPressed]
	and A_BUTTON | B_BUTTON | SELECT | START
	jr nz, .actionKeys ; A/B/SELECT/START act once per press
	; directions come from hJoy5 (held buttons): JoypadLowSensitivity's
	; delay machine gives the same auto-repeat as the other menus
	; (first step at once, half a second pause, then a step every 5 frames)
	ld a, [hJoy5]
	and D_RIGHT | D_LEFT | D_UP | D_DOWN
	jr z, .poll
	bit 4, a ; D_RIGHT
	jp nz, .rightPressed
	bit 5, a ; D_LEFT
	jp nz, .leftPressed
	bit 6, a ; D_UP
	jr nz, .upPressed
	jr .downPressed

.actionKeys
	ld a, [hJoyPressed]
	bit 0, a ; A button
	jp nz, .aPressed
	bit 1, a ; B button
	jp nz, .bPressed
	bit 2, a ; SELECT
	jp nz, .selectPressed
	bit 3, a ; START
	jp nz, .startPressed
	jp .poll

.selectPressed
	; manual reorder (Objet/Utilitaire only, like the party menu swap)
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jp z, .poll ; no reorder on the shop stock
	cp BAGSCREEN_MODE_PC
	jp z, .poll ; fixed box order on the PC screen
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_OBJET
	jr z, .swapAllowed
	cp BAGCOMPARTMENT_UTILITAIRE
	jp nz, .poll ; fixed-order pockets
.swapAllowed
	ld a, [wBagScreenEntryCount]
	and a
	jp z, .poll ; nothing to grab in an empty list
	ld a, [wBagScreenSwapIndex]
	and a
	jr nz, .swapPressed
	; grab the highlighted entry
	ld a, [wBagScreenCursor]
	inc a ; [wBagScreenSwapIndex] counts from 1
	ld [wBagScreenSwapIndex], a
	call BagScreenPressSound
	call BagScreenDrawCursor ; show the ▷ marker on the grabbed row
	jp .poll
.swapPressed
	ld a, [wBagScreenSwapIndex]
	dec a
	ld b, a ; grabbed index
	ld a, [wBagScreenCursor]
	cp b
	jr z, .releaseSwap ; same slot: just release the grab
	ld c, a ; target index
	call BagScreenSwapEntries
.releaseSwap
	xor a
	ld [wBagScreenSwapIndex], a
	call BagScreenPressSound
	call BagScreenUpdateSelection
	jp .poll

.upPressed
	ld a, [wBagScreenCursor]
	and a
	jp z, .poll ; already at the top
	dec a
	ld [wBagScreenCursor], a
	call BagScreenAdjustScroll
	call BagScreenUpdateSelection
	jp .poll

.downPressed
	ld a, [wBagScreenEntryCount]
	ld b, a
	ld a, [wBagScreenCursor]
	inc a
	cp b
	jp nc, .poll ; already at the bottom
	ld [wBagScreenCursor], a
	call BagScreenAdjustScroll
	call BagScreenUpdateSelection
	jp .poll

.leftPressed
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jp z, .poll ; the shop stock is a single list
	cp BAGSCREEN_MODE_PC
	jp z, .poll ; the PC box is a single list
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleToggle
	ld a, [wBagScreenCompartment]
	and a
	jr z, .wrapLeft
	dec a
	jr .setCompartment
.wrapLeft
	ld a, BAGCOMPARTMENT_COUNT - 1
.setCompartment
	ld [wBagScreenCompartment], a
	xor a
	ld [wBagScreenCursor], a
	ld [wBagScreenScroll], a
	ld [wBagScreenSwapIndex], a ; the grab belongs to the old compartment
	call BagScreenRefresh
	jp .mainLoop
.battleToggle
	; battle bag: only Objet and Important, both keys wrap between them
	ld a, [wBagScreenCompartment]
	xor BAGCOMPARTMENT_IMPORTANT
	jr .setCompartment

.rightPressed
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jp z, .poll ; the shop stock is a single list
	cp BAGSCREEN_MODE_PC
	jp z, .poll ; the PC box is a single list
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleToggle
	ld a, [wBagScreenCompartment]
	inc a
	cp BAGCOMPARTMENT_COUNT
	jr c, .setCompartment
	xor a
	jr .setCompartment

.startPressed
	xor a
	ld [wBagScreenSwapIndex], a ; a sort reshuffles the list: drop any grab
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jp z, .poll ; shop stock order is fixed
	cp BAGSCREEN_MODE_PC
	jp z, .poll ; the box order is fixed
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_OBJET
	jr z, .sortList
	cp BAGCOMPARTMENT_UTILITAIRE
	jr z, .sortList
	jp .poll
.sortList
	call SortItems
	call BagScreenRefresh
	jp .mainLoop

.aPressed
	ld a, [wBagScreenSwapIndex]
	and a
	jp nz, .swapPressed ; A while holding an entry confirms the swap
	ld a, [wBagScreenEntryCount]
	and a
	jp z, .poll
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_VENTE
	jr nz, .chooseItem
	; selling: Important and HMs never leave the bag
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .cannotSell
	cp BAGCOMPARTMENT_CT
	jr nz, .chooseItem
	ld a, [wBagScreenCursor]
	call BagScreenGetEntry
	jp c, .poll
	ld [wcf91], a
	cp TM01_MEGA_PUNCH
	jr nc, .chooseItem ; a TM is sellable
.cannotSell
	ld hl, BagScreenCannotSellText
	call PrintText
	call BagScreenRefresh
	jp .mainLoop
.chooseItem
	ld a, [wBagScreenCursor]
	call BagScreenGetEntry
	jp c, .poll
	ld [wcf91], a
	call BagScreenPressSound
	ld a, b ; quantity: stash it before the callba clobbers b
	ld [wMaxItemQuantity], a ; bound for the quantity prompt
	callba HideItemIcon ; keep the frame/icon during the popup, repair after
	ld a, [wBagScreenCursor]
	ld [wWhichPokemon], a
	ld a, [wBagScreenScroll]
	ld b, a
	ld a, [wBagScreenCursor]
	sub b
	ld [wCurrentMenuItem], a ; displayed row, saved to wBagSavedMenuItem by the caller
	; mirror the exit state DisplayListMenuID used to leave behind
	ld a, CHOSE_MENU_ITEM
	ld [wMenuExitMethod], a
	xor a
	ld [hJoy7], a
	ld hl, wStatusFlags5
	res 6, [hl] ; turn letter printing delay back on
	and a ; carry clear: an item was chosen
	ret

.bPressed
	ld a, [wBagScreenSwapIndex]
	and a
	jr z, .normalB
	xor a
	ld [wBagScreenSwapIndex], a ; B while holding an entry cancels the grab
	call BagScreenPressSound
	call BagScreenDrawCursor ; erase the ▷ marker
	jp .poll
.normalB
	call BagScreenPressSound
	callba EndItemIconSession ; reset state, borrowed palette and sprite flag
	; in battle the OAM belongs to the battle and the overworld sprite
	; data is stale: re-enabling sprite updates there draws garbage
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .noSpriteRestore
	ld a, 1
	ld [wUpdateSpritesEnabled], a ; bring the overworld sprites back
	call UpdateSprites
.noSpriteRestore
	xor a
	ld [hJoy7], a
	ld hl, wStatusFlags5
	res 6, [hl] ; turn letter printing delay back on
	scf
	ret

; Redraw the whole screen from the current compartment state.
BagScreenRefresh:
	call BagScreenCountEntries
	ld [wBagScreenEntryCount], a
	and a
	jr z, .cursorOk ; empty list: navigation is a no-op
	dec a
	ld b, a
	ld a, [wBagScreenCursor]
	cp b
	jr c, .cursorOk
	jr z, .cursorOk
	ld a, b
	ld [wBagScreenCursor], a
.cursorOk
	call BagScreenAdjustScroll
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	call BagScreenDrawFrame
	call BagScreenDrawList
	call BagScreenDrawDescription
	call BagScreenDrawIcon
	ld a, 1
	ld [H_AUTOBGTRANSFERENABLED], a
	call Delay3
	call LoadGBPal ; vanilla list menu refill: keeps the borrowed icon slot
	ret

; Light redraw after a cursor move: only the list window, cursor,
; description and icon change; the frame and banner stay as they are.
BagScreenUpdateSelection:
	xor a
	ld [H_AUTOBGTRANSFERENABLED], a
	call BagScreenDrawList
	call BagScreenDrawCursor
	call BagScreenDrawDescription
	call BagScreenDrawIcon
	ld a, 1
	ld [H_AUTOBGTRANSFERENABLED], a
	call Delay3 ; let the thirds transfer settle before the next step
	ret

; Draw the static parts: banner, left panel, icon box and description box.
BagScreenDrawFrame:
	; load the key button tiles at vChars1 + $490: START logo $CC-$CE,
	; list arrows ◄ $D3 ► $D4 ▲ $D5 ▼ $D6. Safe in battle too: $C0-$D6
	; is the charmap's reserved dynamic-character space (French accents
	; live at $BA-$BF and $D7-$DF), and the battle EXP bar only uses
	; $C0-$C8, below this block. The vanilla battle item menu loads the
	; same block without a guard (PrintListMenuEntries).
	ld de, KeysLogoGraphics
	ld hl, vChars1 + $490
	lb bc, BANK(KeysLogoGraphics), (KeysLogoGraphicsEnd - KeysLogoGraphics) / $10
	call CopyVideoData
	; clear the screen; battle keeps cols 0-4 untouched so the player
	; mon back pic stays visible, like the vanilla battle list
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleClear
	coord hl, 0, 0
	lb bc, 18, SCREEN_WIDTH
	call ClearScreenArea
	jr .cleared
.battleClear
	coord hl, 5, 0
	lb bc, 12, 15
	call ClearScreenArea
	coord hl, 0, 12
	lb bc, 6, SCREEN_WIDTH
	call ClearScreenArea
.cleared
	; banner (rows 0-2), compartment switch arrows on its side walls
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleBanner ; battle: the banner sits right of the back pic
	coord hl, 0, 0
	lb bc, 1, 18
	call TextBoxBorder
	jr .bannerDone
.battleBanner
	coord hl, 5, 0
	lb bc, 1, 13
	call TextBoxBorder
.bannerDone
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr z, .noArrows ; the shop stock is a single list
	cp BAGSCREEN_MODE_PC
	jr z, .noArrows ; the PC box is a single list
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleArrows
	ld a, $D3 ; ◄
	Coorda 0, 1
	jr .rightArrow
.battleArrows
	ld a, $D3 ; ◄
	Coorda 5, 1
.rightArrow
	ld a, $D4 ; ►
	Coorda 19, 1
.noArrows
	; description box (rows 12-17), text lines at (1,14) and (1,16)
	coord hl, 0, 12
	lb bc, 4, 18
	call TextBoxBorder
	; item icon frame (rows 8-12, cols 0-4); drawn after the
	; description box so its bottom border merges into it
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .noIconFrame ; battle: no icon, the left zone stays empty
	coord hl, 0, 8
	lb bc, 3, 3
	call TextBoxBorder
.noIconFrame
	; list side walls; battle draws both in one pass and keeps the
	; zone left of col 5 empty for the back pic
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleWalls
	; left panel walls (rows 3-7)
	ld b, 5
	coord hl, 0, 3
.panelWallLoop
	ld a, "│"
	ld [hl], a
	ld de, 4
	add hl, de
	ld [hl], a
	ld de, SCREEN_WIDTH - 4
	add hl, de
	dec b
	jr nz, .panelWallLoop
	; list area right wall (rows 3-11)
	ld b, 9
	coord hl, 19, 3
.rightWallLoop
	ld a, "│"
	ld [hl], a
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .rightWallLoop
	jr .wallsDone
.battleWalls
	ld b, 9
	coord hl, 5, 3
	ld a, "│"
.battleWallLoop
	ld [hl], a
	ld de, 14
	add hl, de
	ld [hl], a
	ld de, SCREEN_WIDTH - 14
	add hl, de
	dec b
	jr nz, .battleWallLoop
.wallsDone
	; compartment name (bag screens) or shop title (buy mode)
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr z, .buyTitle
	cp BAGSCREEN_MODE_PC
	jr z, .pcTitle
	ld a, [wBagScreenCompartment]
	add a
	ld e, a
	ld d, 0
	ld hl, BagCompartmentNames
	add hl, de
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleNameCoord
	coord hl, 1, 1
	jr .placeCompartmentName
.battleNameCoord
	coord hl, 6, 1
.placeCompartmentName
	call PlaceString
	jr .bannerNumbers
.buyTitle
	coord hl, 1, 1
	ld de, BagScreenBuyTitle
	call PlaceString
	jr .bannerNumbers
.pcTitle
	coord hl, 1, 1
	ld de, BagScreenPCTitleText
	call PlaceString
.bannerNumbers
	; entry count / capacity (bag screens) or money (mart screens)
	ld a, [wBagScreenMode]
	and a
	jr z, .bagNumbers
	cp BAGSCREEN_MODE_STOCK
	jr z, .bagNumbers ; deposit screens keep the bag banner
	cp BAGSCREEN_MODE_COMBAT
	jr z, .bagNumbers ; the battle bag has no money display
	cp BAGSCREEN_MODE_PC
	jr z, .pcNumbers
	call BagScreenDrawMoney
	jr .sortHint
.pcNumbers
	ld a, [wBagScreenEntryCount]
	coord hl, 14, 1
	call .drawNumber2
	ld a, "/"
	Coorda 16, 1
	ld a, PC_ITEM_CAPACITY
	coord hl, 17, 1
	call .drawNumber2
	jr .sortHint
.bagNumbers
	; the Important compartment shows no count in any mode: the
	; capacity would spoil how many key items the game hides
	; (and in battle the narrow banner could not fit it anyway)
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_IMPORTANT
	ret z
	ld a, [wBagScreenEntryCount]
	coord hl, 14, 1
	call .drawNumber2
	ld a, "/"
	Coorda 16, 1
	ld a, [wBagScreenCompartment]
	ld e, a
	ld d, 0
	ld hl, BagCompartmentCapacities
	add hl, de
	ld a, [hl]
	coord hl, 17, 1
	call .drawNumber2
.sortHint
	; left panel hint: START sort hint where sorting works, "Sac" label
	; above the owned count in buy mode
	; (DrawFrame clears the screen first, so skipping is enough to hide it)
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr z, .drawBagLabel ; buy mode: "Sac" label above the owned count
	cp BAGSCREEN_MODE_PC
	ret z ; no sort hint on the PC box
	cp BAGSCREEN_MODE_COMBAT
	ret z ; battle: no START panel, the left zone stays empty for the back pic
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_OBJET
	jr z, .drawSortHint
	cp BAGCOMPARTMENT_UTILITAIRE
	jr z, .drawSortHint
	ret
.drawBagLabel
	coord hl, 1, 4
	ld de, BagScreenBagLabelText
	call PlaceString
	ret
.drawSortHint
	coord hl, 1, 4
	ld de, BagScreenStartLogo
	call PlaceString
	coord hl, 1, 6
	ld de, BagScreenTriText
	call PlaceString
	ret

; write a as a right-aligned 2-char number at hl
.drawNumber2
	cp 10
	jr nc, .tens
	add "0"
	ld b, a
	ld a, " "
	ld [hli], a
	ld a, b
	ld [hl], a
	ret
.tens
	ld e, "0"
.tensLoop
	inc e
	sub 10
	cp 10
	jr nc, .tensLoop
	add "0"
	ld b, a
	ld a, e
	ld [hli], a
	ld a, b
	ld [hl], a
	ret

; Draw the four list rows starting at wBagScreenScroll.
BagScreenDrawList:
	; blank the whole list band first: a shorter name or a missing ×N
	; must not leave the previous entry's tail printed behind
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleBand
	coord hl, 5, 4
	lb bc, 8, 14
	call ClearScreenArea
	jr .drawRows
.battleBand
	; battle: keep the wall at col 5 intact, rows shift right by one
	coord hl, 6, 4
	lb bc, 8, 13
	call ClearScreenArea
	ld a, [wBagScreenScroll]
	coord hl, 7, 4
	call .drawRow
	ld a, [wBagScreenScroll]
	inc a
	coord hl, 7, 6
	call .drawRow
	ld a, [wBagScreenScroll]
	add 2
	coord hl, 7, 8
	call .drawRow
	ld a, [wBagScreenScroll]
	add 3
	coord hl, 7, 10
	call .drawRow
	jr .scrollArrows
.drawRows
	ld a, [wBagScreenScroll]
	coord hl, 6, 4
	call .drawRow
	ld a, [wBagScreenScroll]
	inc a
	coord hl, 6, 6
	call .drawRow
	ld a, [wBagScreenScroll]
	add 2
	coord hl, 6, 8
	call .drawRow
	ld a, [wBagScreenScroll]
	add 3
	coord hl, 6, 10
	call .drawRow
.scrollArrows
	; scroll arrows inside the right wall: $D6 above (18,3) when items
	; sit above the window, $D5 below (18,11) when items sit below
	ld a, " "
	Coorda 18, 3
	Coorda 18, 11
	ld a, [wBagScreenScroll]
	and a
	jr z, .noUpArrow
	ld a, $D6
	Coorda 18, 3
.noUpArrow
	ld a, [wBagScreenScroll]
	add 4
	ld b, a
	ld a, [wBagScreenEntryCount]
	cp b
	jr c, .noDownArrow
	jr z, .noDownArrow
	ld a, $D5
	Coorda 18, 11
.noDownArrow
	ret

; a = entry index, hl = name coord; print the name at hl and "×N"
; one row below, right-aligned (mart price idiom)
.drawRow
	push hl
	call BagScreenGetEntry
	pop hl
	ret c ; past the end: the row stays blank
	ld [wPokedexNum], a
	ld a, b
	push af ; quantity: PlaceString clobbers bc at its terminator
	push hl ; name coord for the ×N offset
	call GetItemName ; de = wcd6d, preserves hl and bc
	call PlaceString
	pop hl
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr z, .priceShow ; buy rows show the price like the vanilla mart list
	cp BAGSCREEN_MODE_PC
	jr z, .qtyById ; the box is a plain list: decide by id alone
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .qtyDone ; unique items show no quantity
.qtyById
	ld a, [wPokedexNum]
	cp TM01_MEGA_PUNCH
	jr nc, .qtyShow ; TMs are stackable: show their quantity
	cp HM01_CUT
	jr nc, .qtyDone ; HMs are unique
	; box Important items are unique too: hide their ×1
	push hl
	ld a, [wPokedexNum]
	ld [wcf91], a ; PCIsImportantItem reads wcf91
	call PCIsImportantItem ; same bank
	pop hl
	jr c, .qtyDone ; DrawDescription rewrites wcf91 after DrawList
.qtyShow
	ld bc, SCREEN_WIDTH + 8 ; one row down, cols 14-16
	add hl, bc
	pop af ; quantity
	call BagScreenDrawQty
	ret
.qtyDone
	pop af ; discard the unused quantity
	ret
.priceShow
	; vanilla mart list idiom (PrintListMenuEntries): the price goes one
	; row below the name, right-aligned with the currency symbol; the
	; buy flow's InitList set wItemPrices before the screen was opened
	push hl
	ld a, [wPokedexNum]
	ld [wcf91], a
	call IsMartItemLocked
	jr z, .priceLocked
	call GetItemPrice ; hItemPrice = 3-byte BCD, de = hItemPrice
	pop hl
	ld bc, SCREEN_WIDTH + 5 ; one row down and 5 columns right
	add hl, bc
	ld c, $a3 ; no leading zeroes, right-aligned, currency symbol, 3 bytes
	call PrintBCDNumber
	pop af ; discard the unused quantity
	ret
.priceLocked
	; same 7-cell block the price would occupy
	pop hl
	ld bc, SCREEN_WIDTH + 5 ; one row down and 5 columns right
	add hl, bc
	ld de, MartItemLockedText
	call PlaceString
	pop af ; discard the unused quantity
	ret

; (item ID, event bit index) pairs: an item listed here shows "Indisp."
; instead of its price and can only be bought once its event is set.
; Event indexes are 16-bit. The lock applies in every shop that sells
; the item. Terminated by a $ff item byte.
MartLockedItems:
	; Viridian, Pewter, Cerulean
	db OLD_ROD
	dw EVENT_NOT_BOUGHT_OLD_ROD
	; Pewter
	db TM34_BIDE
	dw EVENT_BEAT_BROCK
	; Cerulean
	db TM11_BUBBLEBEAM
	dw EVENT_BEAT_MISTY
	; Vermilion
	db TM25_THUNDER
	dw EVENT_BEAT_LT_SURGE
	; Celadon
	db TM21_MEGA_DRAIN
	dw EVENT_BEAT_ERIKA
	; Fuchsia
	db TM06_TOXIC
	dw EVENT_BEAT_KOGA
	; Saffron
	db TM29_PSYCHIC_M
	dw EVENT_BEAT_SABRINA
	; Cinnabar
	db TM38_FIRE_BLAST
	dw EVENT_BEAT_BLAINE
	; Viridian
	db TM27_FISSURE
	dw EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI
	db $ff

; item ID in wcf91 (what the mart flows and GetItemPrice already use)
; z = the item is locked (its event has not been set yet)
; clobbers a, b, c, d, e, hl
IsMartItemLocked:
	ld a, [wcf91]
	ld b, a ; b = item ID
	ld hl, MartLockedItems
.next
	ld a, [hli]
	cp $ff
	jr z, .notLocked ; end of the table
	cp b
	jr z, .found
	inc hl ; skip the event byte
	inc hl ; (16-bit event index)
	jr .next
.notLocked
	or 1 ; a = $ff here: nz = not listed
	ret
.found
	ld a, [hli] ; event bit index, low byte
	ld c, a
	ld a, [hli] ; high byte
	ld d, a
	ld a, c
	and 7
	ld b, a ; bit within the byte
	ld a, c
	rrca
	rrca
	rrca
	and $1f ; low byte / 8
	ld e, a
	ld a, d
	add a
	add a
	add a
	add a
	add a ; high byte * 32
	or e ; byte offset in wEventFlags
	ld e, a
	ld d, 0
	ld hl, wEventFlags
	add hl, de
	ld a, [hl]
	inc b ; rotate the flag bit down to bit 0
.shiftLoop
	dec b
	jr z, .shifted
	rrca
	jr .shiftLoop
.shifted
	and 1
	ret ; z = locked

MartItemLockedText:
	db "Indisp.@"

; write "×N" at hl; a = quantity 1-99
BagScreenDrawQty:
	cp 10
	jr nc, .twoDigits
	add "0"
	ld b, a
	ld a, "×"
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, " "
	ld [hl], a
	ret
.twoDigits
	ld e, "0"
.tensLoop
	inc e
	sub 10
	cp 10
	jr nc, .tensLoop
	add "0"
	ld b, a
	ld a, "×"
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, b
	ld [hl], a
	ret

; Draw the ▶ cursor at the highlighted row and refresh wMenuCursorLocation.
BagScreenDrawCursor:
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr z, .battleErase
	ld a, " "
	Coorda 5, 4
	Coorda 5, 6
	Coorda 5, 8
	Coorda 5, 10
	jr .placeCursor
.battleErase
	ld a, " "
	Coorda 6, 4
	Coorda 6, 6
	Coorda 6, 8
	Coorda 6, 10
.placeCursor
	ld a, [wBagScreenEntryCount]
	and a
	ret z
	; hl = wTileMap + cursor column (85, or 86 in battle) + 40*(cursor - scroll)
	ld a, [wBagScreenScroll]
	ld c, a
	ld a, [wBagScreenCursor]
	sub c
	ld c, a ; c = displayed row
	add a
	add a
	add a ; a = 8*row
	ld b, a
	ld a, c
	add a
	add a
	add a
	add a
	add a ; a = 32*row
	add b ; a = 40*row
	call .cursorCol
	ld c, a
	ld b, 0
	ld hl, wTileMap
	add hl, bc
	ld a, "▶"
	ld [hl], a
	ld a, l
	ld [wMenuCursorLocation], a
	ld a, h
	ld [wMenuCursorLocation + 1], a
	; SELECT reorder: mark the grabbed entry with ▷ (party menu idiom)
	ld a, [wBagScreenSwapIndex]
	and a
	ret z
	dec a
	ld e, a ; grabbed absolute index
	ld a, [wBagScreenScroll]
	ld b, a
	ld a, e
	sub b
	ld c, a ; c = displayed row of the grabbed entry
	cp 4
	ret nc ; grabbed entry is scrolled out of the window
	add a
	add a
	add a ; a = 8*row
	ld b, a
	ld a, c
	add a
	add a
	add a
	add a
	add a ; a = 32*row
	add b ; a = 40*row
	call .cursorCol
	ld c, a
	ld b, 0
	ld hl, wTileMap
	add hl, bc
	ld a, "▷" ; unfilled right arrow: swap marker
	ld [hl], a
	ret

; a = 40*row from the caller; returns a = row offset + cursor column:
; 85 overworld, 86 in battle (the wall adds one column)
.cursorCol
	add 85
	ld b, a
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_COMBAT
	jr nz, .gotCursorCol
	inc b
.gotCursorCol
	ld a, b
	ret

; Keep wBagScreenScroll within one screenful of wBagScreenCursor, and
; fill the window: never scroll past the point where blank rows would
; show below the last entry (short lists pin the window to the top).
BagScreenAdjustScroll:
	ld a, [wBagScreenEntryCount]
	sub 4
	jr nc, .gotMaxScroll
	xor a
.gotMaxScroll
	ld b, a ; b = max scroll = entry count - 4
	ld a, [wBagScreenScroll]
	cp b
	jr c, .cursorClamp
	ld a, b
	ld [wBagScreenScroll], a
.cursorClamp
	ld a, [wBagScreenScroll]
	ld b, a
	ld a, [wBagScreenCursor]
	ld c, a
	ld a, b
	cp c
	jr c, .checkUpper
	jr z, .ok
	ld a, c ; cursor above the window: pull the window up
	ld [wBagScreenScroll], a
	ret
.checkUpper
	ld a, b
	add 3
	cp c
	jr nc, .ok
	ld a, c ; cursor below the window: push the window down
	sub 3
	ld [wBagScreenScroll], a
.ok
	ret

; a = display index in the active compartment
; carry clear: a = item id, b = quantity. Carry set: out of range.
BagScreenGetEntry:
	ld c, a
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr nz, .notShop
	; shop stock: single item ids, $FF-terminated, no quantities
	ld a, c
	ld e, a
	ld d, 0
	ld hl, wItemList
	inc hl ; skip the entry count byte: LoadItemList copies count first
	add hl, de
	ld a, [hl]
	cp $ff
	jp z, .outOfRange
	ld b, 99 ; full quantity for the buy prompt
	and a
	ret
.notShop
	cp BAGSCREEN_MODE_PC
	jr nz, .fromBag
	; PC box: count byte, then id+qty pairs, $FF-terminated
	ld a, [wNumBoxItems]
	cp c
	jp z, .outOfRange
	jp c, .outOfRange
	ld a, c
	add a
	ld e, a
	ld d, 0
	ld hl, wNumBoxItems
	inc hl
	add hl, de
	ld a, [hli]
	ld b, [hl]
	and a
	ret
.fromBag
	ld a, [wBagScreenCompartment]
	and a
	jr z, .fromObjet
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .fromImportant
	cp BAGCOMPARTMENT_UTILITAIRE
	jr z, .fromUtilitaire
	jr .fromTM ; CT/CS pocket: owned HMs first, then owned TMs

.fromObjet
	ld a, [wNumBagItems]
	cp c
	jp z, .outOfRange
	jp c, .outOfRange
	ld a, c
	add a
	ld e, a
	ld d, 0
	ld hl, wBagItems
	add hl, de
	ld a, [hli]
	ld b, [hl]
	and a
	ret
.fromUtilitaire
	ld a, [wBagUtilityNum]
	cp c
	jp z, .outOfRange
	jp c, .outOfRange
	ld a, c
	add a
	ld e, a
	ld d, 0
	ld hl, wBagUtilityItems
	add hl, de
	ld a, [hli]
	ld b, [hl]
	and a
	ret
.fromImportant
	ld hl, wBagImportantBitmask
	ld d, 0 ; owned count
	ld e, 1 ; bit mask within the current byte
	ld b, 0 ; linear bit index
.impLoop
	ld a, b
	cp IMPORTANT_ITEM_COUNT
	jr nc, .outOfRange
	ld a, [hl]
	and e
	jr z, .impNextBit
	ld a, d
	cp c
	jr z, .impFound
	inc d
.impNextBit
	inc b
	sla e
	jr nz, .impLoop ; 8 bits done when e wraps to 0
	inc hl
	ld e, 1
	jr .impLoop
.impFound
	ld a, b
	ld e, a
	ld d, 0
	ld hl, ImportantItemsOrder
	add hl, de
	ld a, [hl]
	ld b, 1
	and a
	ret
.fromTM
	; owned HMs first, in HM01..HM07 bit order
	ld a, [wBagHMBitmask]
	ld e, a
	ld d, 0 ; owned count
	ld b, HM01_CUT
.hmLoop
	ld a, e
	and a
	jr z, .hmsDone ; no more owned HMs
	srl e
	jr nc, .hmNext
	ld a, d
	cp c
	jr z, .hmFound
	inc d
.hmNext
	inc b
	ld a, b
	cp HM01_CUT + 7 ; 7 HMs
	jr c, .hmLoop
.hmsDone
	; past the owned HMs: switch to the TM list
	ld a, c
	sub d ; index among the owned TMs
	ld c, a
	ld hl, wBagTMQuantities
	ld d, 0 ; owned count
	ld b, 0 ; TM index
.tmLoop
	ld a, b
	cp NUM_TMS
	jr nc, .outOfRange
	ld a, [hl]
	and a
	jr z, .tmNext
	ld a, d
	cp c
	jr z, .tmFound
	inc d
.tmNext
	inc hl
	inc b
	jr .tmLoop
.tmFound
	ld a, [hl] ; quantity
	ld e, a
	ld a, TM01_MEGA_PUNCH
	add b ; a = TM01 + index
	ld b, e
	and a
	ret
.hmFound
	ld a, b
	ld b, 1
	and a
	ret
.outOfRange
	scf
	ret

; a = number of entries in the active compartment
BagScreenCountEntries:
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr nz, .notShop
	ld hl, wItemList
	inc hl ; skip the entry count byte: LoadItemList copies count first
	ld c, 0
.shopLoop
	ld a, [hli]
	cp $ff
	jr z, .shopDone
	inc c
	jr .shopLoop
.shopDone
	ld a, c
	ret
.notShop
	cp BAGSCREEN_MODE_PC
	jr nz, .fromBag
	ld a, [wNumBoxItems]
	ret
.fromBag
	ld a, [wBagScreenCompartment]
	and a
	jr z, .objet
	cp BAGCOMPARTMENT_IMPORTANT
	jr z, .important
	cp BAGCOMPARTMENT_UTILITAIRE
	jr z, .utilitaire
	jr .tm ; CT/CS pocket
.objet
	ld a, [wNumBagItems]
	ret
.utilitaire
	ld a, [wBagUtilityNum]
	ret
.important
	ld hl, wBagImportantBitmask
	ld d, IMPORTANT_BITMASK_BYTES
	ld c, 0
.impBytes
	ld a, [hli]
	ld e, 8
.impBits
	srl a
	jr nc, .impSkip
	inc c
.impSkip
	dec e
	jr nz, .impBits
	dec d
	jr nz, .impBytes
	ld a, c
	ret
.tm
	ld hl, wBagTMQuantities
	ld d, NUM_TMS
	ld c, 0
.tmLoop
	ld a, [hli]
	and a
	jr z, .tmSkip
	inc c
.tmSkip
	dec d
	jr nz, .tmLoop
	; add the owned HMs (7 slots)
	ld a, [wBagHMBitmask]
	ld e, 7
.hmBits
	srl a
	jr nc, .hmSkip
	inc c
.hmSkip
	dec e
	jr nz, .hmBits
	ld a, c
	ret

; Print the highlighted item's description (bag and buy mode) or the
; vendor's line (sell mode) in the compact description box. In every
; mode the highlighted item id lands in wcf91: the icon and the mart's
; GetItemPrice both read it.
BagScreenDrawDescription:
	; blank the text lines first (rows 13-16, inside the box)
	coord hl, 1, 13
	lb bc, 4, 18
	call ClearScreenArea
	ld a, [wBagScreenMode]
	and a
	jr z, .itemDescription
	cp BAGSCREEN_MODE_PC
	jr z, .itemDescription
	cp BAGSCREEN_MODE_STOCK
	jr z, .itemDescription
	cp BAGSCREEN_MODE_COMBAT
	jr z, .itemDescription
	ld a, [wBagScreenEntryCount]
	and a
	jr z, .vendorLine
	ld a, [wBagScreenCursor]
	call BagScreenGetEntry
	jr c, .vendorLine
	ld [wcf91], a
.vendorLine
	ld a, [wBagScreenMode]
	cp BAGSCREEN_MODE_ACHAT
	jr nz, .sellingLine
	; buy mode: owned count below the "Sac" label at (1,6), then the
	; item description where the vendor line used to sit
	ld a, [wBagScreenEntryCount]
	and a
	ret z
	ld a, [wBagScreenCursor]
	call BagScreenGetEntry
	ret c
	ld [wcf91], a
	call BagScreenDrawOwnedCount
	jr .itemDescription
.sellingLine
	coord hl, 1, 14
	ld de, BagScreenSellingLine1
	call PlaceString
	coord hl, 1, 16
	ld de, BagScreenSellingLine2
	call PlaceString
	ret
.itemDescription
	ld a, [wBagScreenEntryCount]
	and a
	ret z
	ld a, [wBagScreenCursor]
	call BagScreenGetEntry
	ret c
	ld [wcf91], a
	farcall BagScreenPrintItemDescription
	ret

; Draw the highlighted item's icon in the frame (rows 8-12, cols 0-4).
; Reuses the item icon engine of func_bag.asm: 9 tiles at vChars1 + $400
; (tile IDs $C0-$C8, incompatible with the battle EXP bar), cells written
; at (1,9)-(3,11), GBC palette borrowed through the wItemIconState
; session protocol so HideItemIcon / EndItemIconSession keep working.
; The item id comes from wcf91, set by BagScreenDrawDescription.
BagScreenDrawIcon:
	; never draw in battle: tile IDs $C0-$C8 are the EXP bar there
	ld a, [wIsInBattle]
	and a
	ret nz
	; start an icon session if none is active (palette borrow + sprite
	; hooks); after a submenu or a leaked session the state is non-zero
	; already and the full redraw below repairs everything anyway
	ld a, [wItemIconState]
	and a
	jr nz, .sessionOn
	ld a, $FE
	ld [wItemIconState], a
.sessionOn
	; keep the erase paths restoring the description box top border:
	; these cells hold it for the whole screen lifetime
	callba SaveItemFrameTiles ; cross-bank: the icon engine moved to its own bank
	ld a, [wBagScreenEntryCount]
	and a
	jr z, .emptyIcon
	ld a, [wcf91]
	and a
	jr z, .emptyIcon
	ld b, a ; item id
	cp HM01_CUT
	jr nc, .tmhmIcon
	; regular item: de = 2 * (id - 1), lookup in the icon bank
	dec a
	add a
	ld e, a
	ld d, 0
	push bc ; save the item id: callba clobbers b and hl
	callba GetItemIconPointer ; de = icon source address
	pop bc
	ld a, e
	or d
	jr z, .emptyIcon ; no icon for this item
	jr .gotIcon
.tmhmIcon
	; all TMs and HMs share a single sprite
	ld de, TMHMIcon
.gotIcon
	; remember the drawn item before lb clobbers b
	ld a, b
	ld [wItemIconState], a
	; load the 9 icon tiles (144 bytes) to vChars1 + $400
	ld hl, vChars1 + $400
	lb bc, BANK(ItemIconPointers), 9
	call CopyVideoData
	; write the tile IDs to the tile map at (1,9) to (3,11)
	coord hl, 1, 9
	ld a, $C0
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	coord hl, 1, 10
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	inc a
	coord hl, 1, 11
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	callba SetItemIconColor ; GBC: point the 9 cells at the borrowed palette
	callba ForceEnhancedBGPPalRefill ; serve the borrowed slot immediately
	ret
.emptyIcon
	; empty list or item without an icon: blank cells in the frame
	callba ClearItemIconCells
	ld a, $FF
	ld [wItemIconState], a
	callba ForceEnhancedBGPPalRefill
	ret

; swap the 2-byte entries (id, quantity) at absolute indices b and c
; in the active list compartment (Objet or Utilitaire)
BagScreenSwapEntries:
	ld a, b
	call .entryAddr ; hl = first entry
	push hl
	ld a, c
	call .entryAddr ; hl = second entry
	ld d, h
	ld e, l
	pop hl ; hl = first entry, de = second entry
	; swap the id bytes, then the quantity bytes (b is free now)
	ld a, [hl]
	ld b, a ; b = first id
	ld a, [de]
	ld [hl], a ; first id = second id
	ld a, b
	ld [de], a ; second id = first id
	inc hl
	inc de
	ld a, [hl]
	ld b, a ; b = first qty
	ld a, [de]
	ld [hl], a ; first qty = second qty
	ld a, b
	ld [de], a ; second qty = first qty
	ret

; a = entry index -> hl = address of its 2-byte entry
.entryAddr
	add a
	ld e, a
	ld d, 0
	ld hl, wBagItems
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_UTILITAIRE
	jr nz, .gotBase
	ld hl, wBagUtilityItems
.gotBase
	add hl, de
	ret

; play the menu press sound unless the player disabled menu sounds
BagScreenPressSound:
	ld a, [wMiscFlags]
	bit BIT_NO_MENU_BUTTON_SOUND, a
	ret nz
	ld a, SFX_PRESS_AB
	call PlaySound
	ret

BagCompartmentNames:
	dw .nameObjet, .nameUtilitaire, .nameImportant, .nameCT
.nameObjet
	db "Médicament@"
.nameImportant
	db "Important@"
.nameUtilitaire
	db "Utilitaire@"
.nameCT
	db "CT/CS@"

BagCompartmentCapacities:
	; CT/CS pocket: owned TMs plus the 7 HM slots
	db BAG_ITEM_CAPACITY, UTILITY_ITEM_CAPACITY, IMPORTANT_ITEM_COUNT, NUM_TMS + 7

BagScreenStartLogo:
	db $CC, $CD, $CE, "@"
BagScreenTriText:
	db "Tri@"
BagScreenBagLabelText:
	db "Sac@"

; Print the player's money in the banner, cols 12-18. DisplayMoneyBox
; idiom: write the currency string first, then the BCD number over its
; leading spaces so the ¥ stays put at the right edge.
; buy mode: print the owned total of the stock item in [wcf91] below the
; "Sac" label, at (1,6)-(3,6)
BagScreenDrawOwnedCount:
	ld a, [wcf91]
	ld e, a
	callba GetBagItemQuantity ; d = owned across compartments
	ld a, d
	cp 99
	jr c, .gotCount
	ld a, 99
.gotCount
	cp 10
	jr nc, .twoDigits
	add "0"
	ld d, a
	coord hl, 1, 6
	ld a, "×"
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, " "
	ld [hl], a
	ret
.twoDigits
	ld e, "0"
.tensLoop
	inc e
	sub 10
	cp 10
	jr nc, .tensLoop
	add "0" ; ones digit
	ld d, a
	coord hl, 1, 6
	ld a, "×"
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, d
	ld [hl], a
	ret

BagScreenDrawMoney:
	coord hl, 12, 1
	ld de, BagScreenCurrencyText
	call PlaceString
	coord hl, 12, 1
	ld de, wPlayerMoney
	ld c, LEADING_ZEROES | 3
	call PrintBCDNumber
	ret

BagScreenCurrencyText:
	db "      ¥@"

BagScreenBuyTitle:
	db "Achat@"
BagScreenPCTitleText:
	db "PC@"
BagScreenSellingLine1:
	db "Que désires-tu@"
BagScreenSellingLine2:
	db "vendre?@"

BagScreenCannotSellText:
	TX_FAR _TooImportantToTossText
	db "@"

; a = number of sellable entries in the bag: Objet, Utilitaire and the
; owned TMs (HMs and Important are never sold)
MartBagSellableCount:
	ld a, [wNumBagItems]
	ld b, a
	ld a, [wBagUtilityNum]
	add b
	ld b, a
	ld hl, wBagTMQuantities
	ld d, NUM_TMS
.tmLoop
	ld a, [hli]
	and a
	jr z, .tmNext
	inc b
.tmNext
	dec d
	jr nz, .tmLoop
	ld a, b
	and a
	ret

; sell [wItemQuantity] copies of the TM in [wcf91]; the quantity prompt
; already bounds the amount to the owned quantity
MartSellTM:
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
	jr nc, .store
	xor a
.store
	ld [hl], a
	ret
