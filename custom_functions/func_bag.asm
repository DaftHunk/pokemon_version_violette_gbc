;joenote - this is a general function for doing stuff with the bag data
;START now just sorts the displayed list
HandleBagData:
	ld a, [wListMenuID]
	cp ITEMLISTMENU
	ret nz
	jp SortItems	;sort the displayed list

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
UpdateMenuInfo:
	; update menu info
	xor a
	ld [wListScrollOffset], a
	ld [wCurrentMenuItem], a
	ld [wBagSavedMenuItem], a
	ld [wSavedListScrollOffset], a
	ld [wMenuItemToSwap], a
	ret


;Implementing the bag sorting feature written by devolov
;Wasn't hard to also make this work with the PC item box
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SortItems:
	push de
	push hl
	push bc
;	ld hl, SortItemsText ; Display the text to ask to sort
;	call PrintText
;	call YesNoChoice
;	ld a, [wCurrentMenuItem]
;	and a
;	jp z, .beginSorting ; If yes
;	jr .done
	jp .beginSorting
.finishedSwapping
	ld a, [hSwapTemp] ; If not 0, then a swap of items did occur
	and a
	jr z, .nothingSorted
;	ld hl, SortComplete
	jr .printResultText
.nothingSorted
;	ld hl, NothingToSort
.printResultText
;	call PrintText
	ld a, SFX_START_MENU
	call PlaySound
.done
	call UpdateMenuInfo
	xor a ; Zeroes a
	pop bc
	pop hl
	pop de
	ret
.beginSorting
	xor a
	ld [hSwapTemp], a ; 1 if something in the bag got sorted
	ld de, 0
	call .ldHLsorttable
	ld b, [hl] ; This is the first item to check for
	call .ldHLbagorbox
	ld c, 0 ; Relative to wBagItems, this is where we'd like to begin swapping
.loopCurrItemInBag
	ld a, [hl] ; Load the value of hl to a (which is an item number)
	cp $FF ; See if the item number is $ff, which is 'cancel'
	jr z, .findNextItem ; If it is cancel, then move onto the next item
	cp b
	jr z, .hasItem 
	; If it's not b, then go to the next item in the bag
	inc hl ; increments to the quantity past the quantity to the next item to check
	inc hl ; increments past the quantity to the next item to check
	jr .loopCurrItemInBag
.findNextItem
	ld d, 0
	inc e
	call .ldHLsorttable
	add hl, de
	ld b, [hl]
	call .ldHLbagorbox ; Resets hl to start at the beginning of the bag
	ld a, b
	cp $FF ; Check if we got through all of the items, to the last one
	jr z, .finishedSwapping
	jr .loopCurrItemInBag
.hasItem ; c contains where to swap to relative to the start of wBagItems
		 ; hl contains where the item to swap is absolute
		 ; b contains the item ID
	push de
	ld d, h
	ld e, l
	call .ldHLbagorbox
	ld a, b
	ld b, 0
	add hl, bc ; hl now holds where we'd like to swap to
	ld b, a
	ld a, [de]
	cp [hl]
	jr z, .cont ; If they're the same item
	ld a, 1
	ld [hSwapTemp], a
	ld a, [hl]
	ld [hSwapItemID],a ; [hSwapItemID] = second item ID
	inc hl
	ld a,[hld]
	ld [hSwapItemQuantity],a ; [hSwapItemQuantity] = second item quantity
	ld a,[de]
	ld [hli],a ; put first item ID in second item slot
	inc de
	ld a,[de]
	ld [hl],a ; put first item quantity in second item slot
	ld a,[hSwapItemQuantity]
	ld [de],a ; put second item quantity in first item slot
	dec de
	ld a,[hSwapItemID]
	ld [de],a ; put second item ID in first item slot
.cont
	inc c
	inc c
	pop de
	; keep placing extra stacks of the same item: duplicates used to
	; stay behind at the bottom of the list
	call .ldHLbagorbox
	ld a, c
	add l
	ld l, a
	jr nc, .recheckLoop
	inc h
.recheckLoop
	ld a, [hl]
	cp $ff
	jr z, .findNextItem ; no more stacks of this item
	cp b
	jr z, .hasItem ; place the next stack too
	inc hl
	inc hl
	jr .recheckLoop

;joenote - allow for sorting both the bag and the item PC box
.ldHLbagorbox
	ld hl, wBagItems
	push af
	ld a, [wIsInBattle]
	and a
	jr nz, .ldHLbagorbox_next ; battle bag is always the Objet list
	ld a, [wMiscFlags]
	bit BIT_NO_SPRITE_UPDATES, a
	jr z, .checkCompartment
	ld hl, wBoxItems
	jr .ldHLbagorbox_next
.checkCompartment
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_UTILITAIRE
	jr nz, .ldHLbagorbox_next
	ld hl, wBagUtilityItems
.ldHLbagorbox_next
	pop af
	ret

; pick the sort table matching the list .ldHLbagorbox will sort:
; the utility compartment sorts by UtilityItemsOrder, everything else
; (battle bag, PC box, Objet compartment) by ObjItemsOrder
.ldHLsorttable
	ld hl, ObjItemsOrder
	push af
	ld a, [wIsInBattle]
	and a
	jr nz, .ldHLsorttable_next ; battle bag is always the Objet list
	ld a, [wMiscFlags]
	bit BIT_NO_SPRITE_UPDATES, a
	jr nz, .ldHLsorttable_next ; PC box keeps the Objet order
	ld a, [wBagScreenCompartment]
	cp BAGCOMPARTMENT_UTILITAIRE
	jr nz, .ldHLsorttable_next
	ld hl, UtilityItemsOrder
.ldHLsorttable_next
	pop af
	ret


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Adapted from pureRGB
; Called from DisplayRepelWoreOffText (home bank 0) when a repel wears off.
; Checks REPEL, then SUPER_REPEL, then MAX_REPEL (weakest first, like
; pureRGB) and offers to use the first one owned, in any compartment.
; Removal goes by item ID, so any compartment works.
UseAnotherRepel:
	ld hl, .repelList
.nextRepel
	ld a, [hli]
	ld e, a		; e = repel item ID
	cp $FF
	ret z ; end of the list: no repel owned
; check if the player owns this repel (all bag compartments)
	push hl	; save the position in the repel list
	call GetBagItemQuantity	; b = quantity, z flag set if none
	ld a, b
	pop hl
	and a
	jr z, .nextRepel
; found: stash the repel id in WRAM before PrintText/YesNoChoice
	ld a, e
	ld [wcf91], a	; item ID for UseItem_
	ld [wPokedexNum], a	; item ID for GetItemName
	ld hl, RepelUseAnotherText
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	ret nz ; player chose No (or pressed B)
	call GetItemName
	call CopyStringToCF4B ; copy name to wcf4b (wStringBuffer) so it shows in the use text
	call UseItem
	ret
.repelList
	db REPEL
	db SUPER_REPEL
	db MAX_REPEL
	db $FF ; end

RepelUseAnotherText::
	TX_FAR _RepelUseAnotherText
	db "@"

