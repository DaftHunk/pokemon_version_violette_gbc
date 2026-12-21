;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Bag compartment engine
; The bag is split into compartments:
;   Objet      : wNumBagItems / wBagItems list (BAG_ITEM_CAPACITY)
;   Important  : wBagImportantBitmask, one bit per item of ImportantItemsOrder
;   Utilitaire : wBagUtilityNum / wBagUtilityItems list (UTILITY_ITEM_CAPACITY)
;   CT         : wBagTMQuantities, one quantity byte per TM
;   CS         : wBagHMBitmask, one bit per HM
; Item ids not found in any table default to the Objet compartment.
; This file lives in the func_bag.asm bank so the tables are reachable.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Ordered key item list. The index in this table is the bit number
; stored in wBagImportantBitmask.
ImportantItemsOrder:
	; Usable
	db BICYCLE
	db ITEMFINDER
	db POKE_FLUTE
	db OLD_ROD
	db GOOD_ROD
	db SUPER_ROD
	db PHOTO_ALBUM
	db MUSIC_PLAYER
	db TOWN_MAP
	; Passive
	db EXP_ALL
	db EXP_CATCH_UP
	db SURFBOARD
	db COIN_CASE
	db SILPH_SCOPE
	; To give
	db OLD_AMBER
	db DOME_FOSSIL
	db HELIX_FOSSIL
	; Quest
	db SECRET_KEY
	db CARD_KEY
	db LIFT_KEY
	db S_S_TICKET
	db GOLD_TEETH
	db OAKS_PARCEL
	db BIKE_VOUCHER
ImportantItemsOrderEnd:

; Ordered utility item list. Also used to route these ids.
UtilityItemsOrder:
	db ESCAPE_ROPE
	db REPEL
	db SUPER_REPEL
	db MAX_REPEL
	db RARE_CANDY
	db PP_UP
	db HP_UP
	db PROTEIN
	db IRON
	db CARBOS
	db CALCIUM
	db ZINC
	db BERSERK_ADN
	db M_GENE
	db LEAF_STONE
	db FIRE_STONE
	db THUNDER_STONE
	db WATER_STONE
	db MOON_STONE
	db SOUL_STONE
	db MIST_STONE
	db METAL_COAT
	db NUGGET
	db $FF ; end (SortItems walks the table until this byte)
UtilityItemsOrderEnd:

; Ordered Objet compartment list. Sort order for START (SortItems).
; Also used by the PC item box sort.
ObjItemsOrder:
	db POKE_BALL
	db GREAT_BALL
	db ULTRA_BALL
	db MASTER_BALL
	db POTION
	db SUPER_POTION
	db HYPER_POTION
	db MAX_POTION
	db FULL_RESTORE
	db FRESH_WATER
	db SODA_POP
	db LEMONADE
	db REVIVE
	db MAX_REVIVE
	db ANTIDOTE
	db BURN_HEAL
	db ICE_HEAL
	db AWAKENING
	db PARLYZ_HEAL
	db FULL_HEAL
	db ETHER
	db MAX_ETHER
	db ELIXER
	db MAX_ELIXER
	db X_ACCURACY
	db X_ATTACK
	db X_DEFEND
	db X_SPEED
	db X_SP_ATK
	db X_SP_DEF
	db GUARD_SPEC
	db DIRE_HIT
	db POKE_DOLL
	db $FF ; end
ObjItemsOrderEnd:

; Routes an item to its bag compartment for adding.
; In: [wcf91] = item ID, [wItemQuantity] = quantity to add
; Out: carry set = stored (bitmask or TM table), carry = result
;      carry clear = list compartment: hl = list header, d = capacity
; Clobbers a, b, c, e, hl
RouteBagItemAdd:
	ld a, [wcf91]
	cp HM01_CUT
	jr nc, .machine
	; key items: bit index = position in ImportantItemsOrder
	ld hl, ImportantItemsOrder
	ld bc, ImportantItemsOrderEnd - ImportantItemsOrder
.keyItemLoop
	cp [hl]
	jr z, .setKeyItemBit
	inc hl
	inc b
	dec c
	jr nz, .keyItemLoop
	; utility compartment?
	ld hl, UtilityItemsOrder
	ld bc, UtilityItemsOrderEnd - UtilityItemsOrder
.utilityLoop
	cp [hl]
	jr z, .utility
	inc hl
	dec c
	jr nz, .utilityLoop
	; default: Objet compartment
.objet
	ld hl, wNumBagItems
	ld d, BAG_ITEM_CAPACITY
	and a ; carry clear: caller inserts into the list
	ret
.utility
	ld hl, wBagUtilityNum
	ld d, UTILITY_ITEM_CAPACITY
	and a ; carry clear: caller inserts into the list
	ret
.setKeyItemBit
	ld hl, wBagImportantBitmask
	jr SetBagBit
.machine
	cp TM01_MEGA_PUNCH
	jr nc, .tm
	; HM: bit = id - HM01
	sub HM01_CUT
	ld b, a
	ld hl, wBagHMBitmask
	jr SetBagBit
.tm
	cp TM50_SUBSTITUTE + 1
	jr nc, .objet ; unknown id: default to the Objet compartment
	sub TM01_MEGA_PUNCH ; index 0-49
	ld c, a
	ld b, 0
	ld hl, wBagTMQuantities
	add hl, bc
	ld a, [hl]
	ld b, a ; current quantity
	ld a, [wItemQuantity]
	add b
	cp 100
	jr c, .storeTMQty
	ld a, 99 ; cap
.storeTMQty
	ld [hl], a
	scf
	ret

; Sets bit b of the mask at hl (up to 3 bytes). Always succeeds.
SetBagBit:
	ld a, b
	and 7
	ld c, a
	ld a, b
	rrca
	rrca
	rrca
	and 3 ; byte offset
	ld e, a
	ld d, 0
	add hl, de
	ld a, 1
	inc c
.shiftLoop
	dec c
	jr z, .gotMask
	sla a
	jr .shiftLoop
.gotMask
	or [hl]
	ld [hl], a
	scf
	ret

; Clears bit b of the mask at hl.
; Returns carry set if the bit was set (and is now cleared), else carry clear.
ClearBagBit:
	ld a, b
	and 7
	ld c, a
	ld a, b
	rrca
	rrca
	rrca
	and 3 ; byte offset
	ld e, a
	ld d, 0
	add hl, de
	ld a, 1
	inc c
.shiftLoop
	dec c
	jr z, .gotMask
	sla a
	jr .shiftLoop
.gotMask
	ld e, a ; e = bit mask
	ld a, [hl]
	and e
	ret z ; bit not set: carry clear
	ld a, e
	cpl
	and [hl]
	ld [hl], a
	scf
	ret

; Returns a = 1 if bit b of the mask at hl is set, else a = 0 (z matches).
TestBagBit:
	ld a, b
	and 7
	ld c, a
	ld a, b
	rrca
	rrca
	rrca
	and 3 ; byte offset
	ld e, a
	ld d, 0
	add hl, de
	ld a, 1
	inc c
.shiftLoop
	dec c
	jr z, .gotMask
	sla a
	jr .shiftLoop
.gotMask
	and [hl]
	ret z
	ld a, 1
	ret

; Removes one of the item in [hItemToRemoveID] from the bag.
; Returns carry set if the item was found and removed.
; Clobbers a, b, c, d, e, hl
RemoveBagItemByID:
	ld a, [hItemToRemoveID]
	cp HM01_CUT
	jr nc, .machine
	; key items
	ld hl, ImportantItemsOrder
	ld bc, ImportantItemsOrderEnd - ImportantItemsOrder
.keyItemLoop
	cp [hl]
	jr z, .clearKeyItemBit
	inc hl
	inc b
	dec c
	jr nz, .keyItemLoop
	; list compartments: Objet first, then Utilitaire
	ld e, a ; keep the ID in e: the first scan clobbers a with $ff
	ld hl, wBagItems
	call .removeFromList
	jr c, .removed
	ld hl, wBagUtilityItems
	call .removeFromList
	jr nc, .notFound
.removed
	scf
	ret
.notFound
	and a ; carry clear
	ret
.clearKeyItemBit
	ld hl, wBagImportantBitmask
	call ClearBagBit
	ret
.machine
	cp TM01_MEGA_PUNCH
	jr nc, .tm
	; HM: clear bit id - HM01
	sub HM01_CUT
	ld b, a
	ld hl, wBagHMBitmask
	call ClearBagBit
	ret
.tm
	cp TM50_SUBSTITUTE + 1
	jr nc, .notFound
	sub TM01_MEGA_PUNCH ; index 0-49
	ld c, a
	ld b, 0
	ld hl, wBagTMQuantities
	add hl, bc
	ld a, [hl]
	and a
	ret z ; not owned: carry clear
	dec a
	ld [hl], a
	scf
	ret

; Searches the item list at hl for item e and returns the index of its
; smallest stack. Returns carry set + c = index if found; carry clear if not.
.searchList
	ld b, 0 ; current stack index
	ld d, $FF ; quantity of the smallest stack so far
.loop
	ld a, [hli]
	cp -1 ; terminator?
	jr z, .nope
	cp e
	jr nz, .next
	ld a, [hl] ; quantity of this stack
	cp d
	jr nc, .next ; not smaller than the best stack so far
	ld d, a
	ld c, b ; remember the smallest stack's index
.next
	inc hl
	inc b
	jr .loop
.nope
	ld a, d
	cp $FF ; carry is set when a stack was found, clear when not
	ret

; Removes one of item e from the list whose pairs start at hl.
; If the stack selected in the bag screen ([wWhichPokemon]) is in
; range and holds the item, that exact stack is consumed; otherwise
; the smallest stack is removed (by-ID behavior): a by-ID use like
; the worn-repel prompt depletes partial stacks first, so the second
; stack of a 100th pickup cleans itself up.
; Sets carry if removed, clears it if the list has none.
.removeFromList
	push hl
	dec hl ; hl = list head (count byte)
	ld a, [hl]
	and a
	jr z, .listSearch ; empty list
	ld a, [wWhichPokemon]
	cp [hl]
	jr nc, .listSearch ; selected index out of range
	inc hl
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc ; hl = selected pair
	ld a, [hl]
	cp e
	jr nz, .listSearch ; selected slot holds another item
	pop hl
	dec hl ; hl = list head
	jr .listRemove
.listSearch
	pop hl
	push hl
	call .searchList
	jr nc, .listNotFound
	ld a, c
	ld [wWhichPokemon], a
	pop hl
	dec hl ; hl = list head
.listRemove
	ld a, 1
	ld [wItemQuantity], a
	call RemoveItemFromInventory
	scf
	ret
.listNotFound
	pop hl
	and a ; carry clear
	ret

; Gets how many of an item are owned across all bag compartments.
; In: e = item ID
; Out: b = quantity owned; z set (and b = 0) if not owned
;      d = same as b: the Bankswitch callba trampoline returns with
;      b = the old bank number, so far callers must read d instead
; Clobbers a, c, hl
GetBagItemQuantity:
	ld a, e
	cp HM01_CUT
	jr nc, .machine
	; key items: bit test
	ld hl, ImportantItemsOrder
	ld bc, ImportantItemsOrderEnd - ImportantItemsOrder
.keyItemLoop
	ld a, [hl]
	cp e
	jr z, .keyItemIndex
	inc hl
	inc b
	dec c
	jr nz, .keyItemLoop
	jr .listCompartments
.keyItemIndex
	ld hl, wBagImportantBitmask
	call TestBagBit
	ld b, a
	ld d, a
	ret
.listCompartments
	ld hl, wBagItems
	call .qtyList
	ret nz
	ld hl, wBagUtilityItems
	call .qtyList
	ret nz
	ld b, 0
	ld d, b
	ret
.machine
	ld a, e
	cp TM01_MEGA_PUNCH
	jr nc, .tm
	; HM: bit test
	ld a, e
	sub HM01_CUT
	ld b, a
	ld hl, wBagHMBitmask
	call TestBagBit
	ld b, a
	ld d, a
	ret
.tm
	ld a, e
	cp TM50_SUBSTITUTE + 1
	jr nc, .none
	ld a, e
	sub TM01_MEGA_PUNCH ; index 0-49
	ld c, a
	ld b, 0
	ld hl, wBagTMQuantities
	add hl, bc
	ld a, [hl]
	ld b, a
	ld d, a
	and a
	ret
.none
	ld b, 0
	ld d, b
	xor a ; z set: not owned
	ret

; Scans the item list at hl for item e.
; Returns nz + b = quantity if found; z (b unchanged) if not found.
.qtyList
	ld a, [hli]
	cp -1 ; terminator?
	ret z
	cp e
	jr z, .found
	inc hl ; skip quantity
	jr .qtyList
.found
	ld b, [hl]
	ld d, b
	ld a, 1
	and a ; nz, carry clear
	ret

; Prints which bag compartment is full after a failed item add.
; In: [wcf91] = item ID that did not fit. Call right after the failed add:
; only the Objet and Utilitaire lists can be full (bitmask and TM routes
; always succeed), so the item always belongs to one of the two lists.
BagPrintFullText:
	ld a, [wcf91]
	ld hl, UtilityItemsOrder
	ld bc, UtilityItemsOrderEnd - UtilityItemsOrder
.utilityLoop
	cp [hl]
	jr z, .utilityFull
	inc hl
	dec c
	jr nz, .utilityLoop
	; anything not in a routing table lands in Objet
	; (same default as RouteBagItemAdd)
	ld hl, ObjetCompartmentFullText
	jp PrintText
.utilityFull
	ld hl, UtilityCompartmentFullText
	jp PrintText

ObjetCompartmentFullText:
	TX_FAR _CompartmentObjetFullText
	db "@"

UtilityCompartmentFullText:
	TX_FAR _CompartmentUtilityFullText
	db "@"

; Defensive "bag full" print for give paths that can no longer fail
; (bitmask and TM compartments always succeed): prints the generic
; no-room text, true whatever the compartment.
BagPrintNoRoomText:
	ld hl, NoRoomForItemText
	jp PrintText

NoRoomForItemText:
	TX_FAR _NoRoomForItemText
	db "@"

; Checks if the item in [wcf91] is an Important pocket item.
; Out: carry set if it is
; Clobbers a, c, hl
PCIsImportantItem:
	ld a, [wcf91]
	ld hl, ImportantItemsOrder
	ld bc, ImportantItemsOrderEnd - ImportantItemsOrder
.loop
	cp [hl]
	jr z, .found
	inc hl
	dec c
	jr nz, .loop
	and a ; not an Important item
	ret
.found
	scf
	ret

; Deposit of an Important item: the copy now lives in the PC box,
; clear its bitmask bit.
; Clobbers a, b, c, hl
PCDepositImportant:
	ld a, [wcf91]
	ld hl, ImportantItemsOrder
	ld bc, ImportantItemsOrderEnd - ImportantItemsOrder
	ld b, 0
.loop
	cp [hl]
	jr z, .found
	inc hl
	inc b
	dec c
	jr nz, .loop
	ret ; not an Important item: nothing to clear
.found
	ld hl, wBagImportantBitmask
	jp ClearBagBit

; Deposit of [wItemQuantity] copies of the TM in [wcf91]: subtract
; them from the bag TM table (clamped at zero, like the mart sell path)
; Clobbers a, b, hl
PCDepositTM:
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
	jr nc, .stored
	xor a ; never store below zero
.stored
	ld [hl], a
	ret
