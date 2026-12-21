PickUpItem:
	call EnableAutoTextBoxDrawing

	ld a, [hSpriteIndexOrTextID]
	ld b, a
	ld hl, wItemBallList
.itemBallsListLoop
	ld a, [hli]
	cp $ff
	jr z, .checkMissablesList ; not an item ball -> check scripted missable balls
	cp b
	jr z, .isItemBall
	inc hl
	jr .itemBallsListLoop
 
; some item balls are shown/hidden by map scripts (SILPH_SCOPE, LIFT_KEY, M_GENE):
; they stay in the missable objects system and are hidden through HideObject
.checkMissablesList
	ld hl, wMissableObjectList
.missablesListLoop
	ld a, [hli]
	cp $ff
	ret z ; not a missable object either
	cp b
	jr z, .isMissableBall
	inc hl
	jr .missablesListLoop

.isMissableBall
	; stash the missable index in WRAM before GiveItem: hItemToRemoveID is a
	; shared scratch byte and the give-item call chain (item icon draw,
	; VBlank handlers) is not guaranteed to preserve it
	ld a, [hl]
	ld [wMissableObjectIndex], a
	ld hl, wMapSpriteExtraData
	ld a, [hSpriteIndexOrTextID]
	dec a
	add a
	ld d, 0
	ld e, a
	add hl, de
	ld a, [hl]
	ld b, a ; item
	ld c, 1 ; quantity
	call GiveItem
	jr nc, .BagFull
	predef HideObject
	jr .foundItem

.isItemBall
	ld a, [hl]
	ld [hItemToRemoveID], a

	ld hl, wMapSpriteExtraData
	ld a, [hSpriteIndexOrTextID]
	dec a
	add a
	ld d, 0
	ld e, a
	add hl, de
	ld a, [hl]
	ld b, a ; item
	ld c, 1 ; quantity
	call GiveItem
	jr nc, .BagFull

	callba HideItemBall
.foundItem
	ld a, 1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ld hl, FoundItemText
	call PrintText
	ret

.BagFull
	callba BagPrintFullText ; names the full compartment
	ret

FoundItemText:
	TX_FAR _FoundItemText
	TX_SFX_ITEM_1
	db "@"
