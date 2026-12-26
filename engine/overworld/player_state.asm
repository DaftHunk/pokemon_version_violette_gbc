; only used for setting bit 2 of wMovementFlags upon entering a new map
IsPlayerStandingOnWarp:
	ld a, [wNumberOfWarps]
	and a
	ret z
	ld c, a
	ld hl, wWarpEntries
.loop
	ld a, [wYCoord]
	cp [hl]
	jr nz, .nextWarp1
	inc hl
	ld a, [wXCoord]
	cp [hl]
	jr nz, .nextWarp2
	inc hl
	ld a, [hli] ; target warp
	ld [wDestinationWarpID], a
	ld a, [hl] ; target map
	ld [hWarpDestinationMap], a
	ld hl, wMovementFlags
	set 2, [hl] ; standing on warp flag
	ret
.nextWarp1
	inc hl
.nextWarp2
	inc hl
	inc hl
	inc hl
	dec c
	jr nz, .loop
	ret

CheckForceBikeOrSurf:
	ld hl, wStatusFlags6
	bit 5, [hl]
	ret nz
	ld hl, ForcedBikeOrSurfMaps
	ld a, [wYCoord]
	ld b, a
	ld a, [wXCoord]
	ld c, a
	ld a, [wCurMap]
	ld d, a
.loop
	ld a, [hli]
	cp $ff
	ret z ;if we reach FF then it's not part of the list
	cp d ;compare to current map
	jr nz, .incorrectMap
	ld a, [hli]
	cp b ;compare y-coord
	jr nz, .incorrectY
	ld a, [hli]
	cp c ;compare x-coord
	jr nz, .loop ; incorrect x-coord, check next item
	ld a, [wCurMap]
	cp SEAFOAM_ISLANDS_B3F
	ld a, $2
	ld [wSeafoamIslands4CurScript], a
	jr z, .forceSurfing
	ld a, [wCurMap]
	cp SEAFOAM_ISLANDS_B4F
	ld a, $2
	ld [wSeafoamIslands5CurScript], a
	jr z, .forceSurfing
	;force bike riding
	ld hl, wStatusFlags6
	set 5, [hl]
	ld a, $1
	ld [wWalkBikeSurfState], a
	ld [wWalkBikeSurfStateCopy], a
	jp ForceBikeOrSurf
.incorrectMap
	inc hl
.incorrectY
	inc hl
	jr .loop
.forceSurfing
	ld a, $2
	ld [wWalkBikeSurfState], a
	ld [wWalkBikeSurfStateCopy], a
	jp ForceBikeOrSurf

INCLUDE "data/maps/force_bike_surf.asm"

IsPlayerFacingEdgeOfMap:
	push hl
	push de
	push bc
	ld a, [wSpriteStateData1 + 9] ; player sprite's facing direction
	srl a
	ld c, a
	ld b, $0
	ld hl, .functionPointerTable
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wYCoord]
	ld b, a
	ld a, [wXCoord]
	ld c, a
	ld de, .asm_c41e
	push de
	jp hl
.asm_c41e
	pop bc
	pop de
	pop hl
	ret

.functionPointerTable
	dw .facingDown
	dw .facingUp
	dw .facingLeft
	dw .facingRight

.facingDown
	ld a, [wCurMapHeight]
	add a
	dec a
	cp b
	jr z, .setCarry
	jr .resetCarry

.facingUp
	ld a, b
	and a
	jr z, .setCarry
	jr .resetCarry

.facingLeft
	ld a, c
	and a
	jr z, .setCarry
	jr .resetCarry

.facingRight
	ld a, [wCurMapWidth]
	add a
	dec a
	cp c
	jr z, .setCarry
	jr .resetCarry
.resetCarry
	and a
	ret
.setCarry
	scf
	ret

IsWarpTileInFrontOfPlayer:
	push hl
	push de
	push bc
	call _GetTileAndCoordsInFrontOfPlayer
	ld a, [wCurMap]
	cp SS_ANNE_BOW
	jr z, .ssAnne5
	ld a, [wSpriteStateData1 + 9] ; player sprite's facing direction
	srl a
	ld c, a
	ld b, 0
	ld hl, .warpTileListPointers
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wTileInFrontOfPlayer]
	ld de, $1
	call IsInArray
.done
	pop bc
	pop de
	pop hl
	ret

.warpTileListPointers:
	dw .facingDownWarpTiles
	dw .facingUpWarpTiles
	dw .facingLeftWarpTiles
	dw .facingRightWarpTiles

.facingDownWarpTiles
	db $01,$12,$17,$3D,$04,$18,$33,$FF

.facingUpWarpTiles
	db $01,$5C,$FF

.facingLeftWarpTiles
	db $1A,$4B,$FF

.facingRightWarpTiles
	db $0F,$4E,$FF

.ssAnne5
	ld a, [wTileInFrontOfPlayer]
	cp $15
	jr nz, .notSSAnne5Warp
	scf
	jr .done
.notSSAnne5Warp
	and a
	jr .done

IsPlayerStandingOnDoorTileOrWarpTile:
	push hl
	push de
	push bc
	callba IsPlayerStandingOnDoorTile
	jr c, .done
	ld a, [wCurMapTileset]
	add a
	ld c, a
	ld b, $0
	ld hl, WarpTileIDPointers
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $1
	aCoord 8, 9
	call IsInArray
	jr nc, .done
	ld hl, wMovementFlags
	res 2, [hl]
.done
	pop bc
	pop de
	pop hl
	ret

INCLUDE "data/maps/warp_tile_ids.asm"

PrintSafariZoneSteps:
	ld a, [wCurMap]
	cp SAFARI_ZONE_EAST
	ret c
	cp CERULEAN_CAVE_2F
	ret nc
	coord hl, 0, 0
	ld b, 3
	ld c, 7
	call TextBoxBorder
	coord hl, 1, 1
	ld de, wSafariSteps
	lb bc, 2, 3
	call PrintNumber
	coord hl, 4, 1
	ld de, SafariSteps
	call PlaceString
	coord hl, 1, 3
	ld de, SafariBallText
	call PlaceString
	ld a, [wNumSafariBalls]
	cp 10
	jr nc, .asm_c56d
	coord hl, 5, 3
	ld a, " "
	ld [hl], a
.asm_c56d
	coord hl, 6, 3
	ld de, wNumSafariBalls
	lb bc, 1, 2
	jp PrintNumber

SafariSteps:
	db "/500@"

SafariBallText:
	db "BALL×× @"

GetTileAndCoordsInFrontOfPlayer:
	call GetPredefRegisters

;joenote - coordinates backed up to wTempColCoords for possible use with ReadTileFromVram
_GetTileAndCoordsInFrontOfPlayer:
	ld a, [wYCoord]
	ld d, a
	ld a, [wXCoord]
	ld e, a
	ld a, [wSpriteStateData1 + 9] ; player's sprite facing direction
	and a ; cp SPRITE_FACING_DOWN
	jr nz, .notFacingDown
; facing down
	ld a, 8
	ld [wTempColCoords], a
	ld a, 11
	ld [wTempColCoords + 1], a
	aCoord 8, 11
	inc d
	jr .storeTile
.notFacingDown
	cp SPRITE_FACING_UP
	jr nz, .notFacingUp
; facing up
	ld a, 8
	ld [wTempColCoords], a
	ld a, 7
	ld [wTempColCoords + 1], a
	aCoord 8, 7
	dec d
	jr .storeTile
.notFacingUp
	cp SPRITE_FACING_LEFT
	jr nz, .notFacingLeft
; facing left
	ld a, 6
	ld [wTempColCoords], a
	ld a, 9
	ld [wTempColCoords + 1], a
	aCoord 6, 9
	dec e
	jr .storeTile
.notFacingLeft
	cp SPRITE_FACING_RIGHT
	jr nz, .storeTile
; facing right
	ld a, 10
	ld [wTempColCoords], a
	ld a, 9
	ld [wTempColCoords + 1], a
	aCoord 10, 9
	inc e
.storeTile
;joenote - check to see if colliding with cuttable shrub
;- if so, read the tile from vram 9800 coordinates instead as it may have been cut down already
	cp $3d	;bottom left shrub tile
	call z, ReadTileFromVram
	call ApplySolidSubunits ; swap in a solid id inside per-block solid sub-units
	call ApplyWarpSubunits ; swap in the player-only warp stand-in (dock gangway)
	ld c, a
	ld [wTileInFrontOfPlayer], a
	ret

; Per-block solid sub-units.
; Walking collision only ever tests the lower-left tile of each 16x16
; sub-unit of a 32x32 block, so sub-units that must be solid regardless of
; their tiles (merged collision-duplicate tiles, new wall blocks...) are
; listed here by block id and swapped with an always-solid tile id.
; input: a = tile in front of the player
;        d = front Y, e = front X (16x16 units, both preserved)
; output: a = collision-effective tile id
ApplySolidSubunits:
	push de ; d and e are part of the predef output
	push af ; keep the tile id and the caller's flags
	ld a, [wCurMapTileset]
	cp OVERWORLD
	jr z, .checkBlock
.restoreTile
	pop af ; a = tile unchanged
	pop de
	ret
.checkBlock
	call SolidSubunitsLookup
	ld hl, OverworldSolidSubunits
.tableLoop
	ld a, [hli]
	cp $ff
	jr z, .restoreFromTable
	cp d
	jr nz, .skipEntry
	ld a, [hli] ; mask of the solid sub-units of this block
	and e
	jr z, .skipStandin ; sub-unit not solid: skip the stand-in byte
.solid
	pop af
	ld a, [hl] ; stand-in tile id of this block (compared nowhere)
	pop de
	ret
.skipStandin
	inc hl
	jr .tableLoop
.skipEntry
	inc hl
	inc hl
	jr .tableLoop
.restoreFromTable
	pop af
	pop de
	ret

; NPC-side entry point for the per-block solid sub-units, called by
; CanWalkOntoTile (movement.asm, bank $1). Computes the sprite's destination
; coordinates from c2x4/c2x5 (stored with a +4 offset) plus the movement
; deltas, then applies the same block/mask substitution. Entries flagged
; (OverworldWarpSubunits) are player-only and not applied here.
; NOTE: the far-call engine's return path (Bankswitch .Return in home.asm)
; clobbers a, b and c, so the result is passed back in d.
; input: wTileInFrontOfPlayer = tile the sprite would walk onto
;	 d = Y movement delta (-1, 0 or 1)
;	 e = X movement delta (-1, 0 or 1)
; output: d = collision-effective tile id
;		 b, c and hl are preserved (a and e are not)
ApplySolidSubunitsNPC:
	ld a, [wCurMapTileset]
	cp OVERWORLD
	jr z, .checkBlock
	ld a, [wTileInFrontOfPlayer] ; not an overworld map: the tile is unchanged
	ld d, a
	ret
.checkBlock
	push bc
	push hl
; sprite map positions are stored with a +4 offset (c2x4/c2x5)
	ld h, wSpriteStateData2 / $100
	ld a, [H_CURRENTSPRITEOFFSET]
	add $4
	ld l, a
	ld a, [hli] ; c2x4: Y position (+4)
	add d
	sub $4
	ld d, a ; d = destination Y (16x16 units)
	ld a, [hl] ; c2x5: X position (+4)
	add e
	sub $4
	ld e, a ; e = destination X (16x16 units)
	ld a, [wTileInFrontOfPlayer]
	call ApplySolidSubunits ; a = collision-effective tile id
	ld d, a ; d = collision-effective tile id (survives the far-call return)
	pop hl
	pop bc
	ret
 
; player-only warp stand-ins: solid sub-units that exist to make a facing-down
; warp tile appear in front of the player (e.g. the Vermilion dock gangway).
; NPC movement ignores these: they are warp tricks, not walls.
; input/output contract identical to ApplySolidSubunits
ApplyWarpSubunits:
	push de
	push af
	ld a, [wCurMapTileset]
	cp OVERWORLD
	jr z, .checkBlock
.restoreTile
	pop af
	pop de
	ret
.checkBlock
	call SolidSubunitsLookup
	ld hl, OverworldWarpSubunits
.tableLoop
	ld a, [hli]
	cp $ff
	jr z, .restoreFromTable
	cp d
	jr nz, .skipEntry
	ld a, [hli] ; mask of the solid sub-units of this block
	and e
	jr z, .skipStandin
.solid
	pop af
	ld a, [hl] ; stand-in tile id of this block
	pop de
	ret
.skipStandin
	inc hl
	jr .tableLoop
.skipEntry
	inc hl
	inc hl
	jr .tableLoop
.restoreFromTable
	pop af
	pop de
	ret

; shared block/sub-unit lookup for the solid sub-unit walk checks.
; input: d = front/destination Y (16x16 units), e = front/destination X
; output: d = block id, e = sub-unit mask
; clobbers a, b, c, hl
SolidSubunitsLookup:
; sub-unit index = (Y & 1) * 2 + (X & 1)
	ld a, d
	and $1
	add a
	ld l, a
	ld a, e
	and $1
	or l
	push af ; sub-unit index
	ld a, d
	srl a
	ld b, a ; b = front block row (Y / 2)
	ld a, e
	srl a
	ld c, a ; c = front block column (X / 2)
	ld hl, wOverworldMap
	ld a, [wCurMapWidth]
	add $6
	ld e, a
	ld d, $0
	add hl, de
	add hl, de
	add hl, de ; 3 rows of north border
	ld e, $3
	add hl, de ; 3 blocks of west border
	ld e, a ; e = stride (map width + 6)
	ld a, b
	and a
	jr z, .addedRows
	cp $7f ; north edge: front Y < 0, srl gave a bogus row
	jr z, .northEdge
.rowsLoop
	add hl, de
	dec b
	jr nz, .rowsLoop
	jr .addedRows
.northEdge
	ld a, l
	sub e ; front block row = -1
	ld l, a
	ld a, h
	sbc $0
	ld h, a
.addedRows
	ld a, c
	cp $7f ; west edge: front X < 0, srl gave a bogus column
	jr z, .westEdge
	ld b, $0
	add hl, bc ; + front block column
	jr .gotBlock
.westEdge
	dec hl ; front block column = -1
.gotBlock
	ld a, [hl]
	ld d, a ; d = front block id
	pop af ; a = sub-unit index, flags restored
	ld b, a
	ld a, $1
	jr z, .haveMask ; index 0 = NW
.maskLoop
	sla a
	dec b
	jr nz, .maskLoop
.haveMask
	ld e, a ; e = sub-unit mask
	ret

; sub-unit bit values inside a 32x32 block (the tile walking collision tests
; is the lower-left tile of each 16x16 sub-unit)
NW EQU %0001
NE EQU %0010
SW EQU %0100
SE EQU %1000

OverworldSolidSubunits:
; triplets of block id, mask of the sub-units that stay solid,
; and the stand-in tile id swapped in for those sub-units
; $71 merged into $1b (fence/wall sub-units that stay solid)
	db $90, SW | SE, $1f
	db $91, NW | NE, $1f
	db $a1, NW | SW, $1f
	db $de, NW | NE, $1f
	db $f4, NW | SW, $1f
	db $f7, NE | SE, $1f
	db $f8, NE | SE, $1f
; $50 merged into $04 (block $0f: gate door sub-units; $04 is a facing-down
; warp tile, so use the old solid door tile $50 to avoid re-entering gates)
	db $0f, NW | NE, $50
	db $ff

OverworldWarpSubunits:
; player-only warp stand-ins: the solid sub-units that make a facing-down
; warp tile appear in front of the player
; $04 merged into $3c (block $05: half-solid top edge; $04 is a facing-down
; warp tile, keep it as stand-in so the Vermilion dock warp still works)
	db $05, NW | NE, $04
	db $ff

GetTileTwoStepsInFrontOfPlayer:
	xor a
	ld [$ffdb], a
	ld hl, wYCoord
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, [wSpriteStateData1 + 9] ; player's sprite facing direction
	and a ; cp SPRITE_FACING_DOWN
	jr nz, .notFacingDown
; facing down
	ld hl, $ffdb
	set 0, [hl]
	aCoord 8, 13
	inc d
	jr .storeTile
.notFacingDown
	cp SPRITE_FACING_UP
	jr nz, .notFacingUp
; facing up
	ld hl, $ffdb
	set 1, [hl]
	aCoord 8, 5
	dec d
	jr .storeTile
.notFacingUp
	cp SPRITE_FACING_LEFT
	jr nz, .notFacingLeft
; facing left
	ld hl, $ffdb
	set 2, [hl]
	aCoord 4, 9
	dec e
	jr .storeTile
.notFacingLeft
	cp SPRITE_FACING_RIGHT
	jr nz, .storeTile
; facing right
	ld hl, $ffdb
	set 3, [hl]
	aCoord 12, 9
	inc e
.storeTile
	ld c, a
	ld [wTileInFrontOfBoulderAndBoulderCollisionResult], a
	ld [wTileInFrontOfPlayer], a
	ret

CheckForCollisionWhenPushingBoulder:
	call GetTileTwoStepsInFrontOfPlayer
	;don't let boulders be pushed onto impassable tiles (walls, water, ...)
	push bc
	push de
	ld d, c
	callba _CheckTilePassable ; carry = impassable, a = $ff
	pop de
	pop bc
	jr c, .done ; if the tile two steps ahead is not passable
	ld hl, TilePairCollisionsLand
	call CheckForTilePairCollisions2
	ld a, $ff
	jr c, .done ; if there is an elevation difference between the current tile and the one two steps ahead
	ld a, [wTileInFrontOfBoulderAndBoulderCollisionResult]
	cp $15 ; stairs tile
	ld a, $ff
	jr z, .done ; if the tile two steps ahead is stairs
	call CheckForBoulderCollisionWithSprites
.done
	ld [wTileInFrontOfBoulderAndBoulderCollisionResult], a
	ret

; sets a to $ff if there is a collision and $00 if there is no collision
CheckForBoulderCollisionWithSprites:
	ld a, [wBoulderSpriteIndex]
	dec a
	swap a
	ld d, 0
	ld e, a
	ld hl, wSpriteStateData2 + $14
	add hl, de
	ld a, [hli] ; map Y position
	ld [$ffdc], a
	ld a, [hl] ; map X position
	ld [$ffdd], a
	ld a, [wNumSprites]
	ld c, a
	ld de, $f
	ld hl, wSpriteStateData2 + $14
	ld a, [$ffdb]
	and $3 ; facing up or down?
	jr z, .pushingHorizontallyLoop
.pushingVerticallyLoop
	inc hl
	ld a, [$ffdd]
	cp [hl]
	jr nz, .nextSprite1 ; if X coordinates don't match
	dec hl
	ld a, [hli]
	ld b, a
	ld a, [$ffdb]
	rrca
	jr c, .pushingDown
; pushing up
	ld a, [$ffdc]
	dec a
	jr .compareYCoords
.pushingDown
	ld a, [$ffdc]
	inc a
.compareYCoords
	cp b
	jr z, .failure
.nextSprite1
	dec c
	jr z, .success
	add hl, de
	jr .pushingVerticallyLoop
.pushingHorizontallyLoop
	ld a, [hli]
	ld b, a
	ld a, [$ffdc]
	cp b
	jr nz, .nextSprite2
	ld b, [hl]
	ld a, [$ffdb]
	bit 2, a
	jr nz, .pushingLeft
; pushing right
	ld a, [$ffdd]
	inc a
	jr .compareXCoords
.pushingLeft
	ld a, [$ffdd]
	dec a
.compareXCoords
	cp b
	jr z, .failure
.nextSprite2
	dec c
	jr z, .success
	add hl, de
	jr .pushingHorizontallyLoop
.failure
	ld a, $ff
	ret
.success
	xor a
	ret

;joenote - given window coords, get the corresponding tile in VRAM into 'a'
ReadTileFromVram:
	;b=X window offset
	;c=Y window offset
	push bc
	push hl
	ld a, [wTempColCoords]
	ld b, a
	ld a, [wTempColCoords + 1]
	ld c, a
	call GetBGMapVramAddress
.wait
	ld a, [hl]
	cp $ff
	jr z, .wait
	pop hl
	pop bc
	ret

;joenote - given a window offset in BC, put the address of its 9800 vram section in HL
GetBGMapVramBaseAddress:
	ld bc, $0000
GetBGMapVramAddress:
	;b=X window offset
	;c=Y window offset
	;get the x offset in vram
	ld a, [rSCX]
	call .div8
	add b
	cp $20
	call nc, .sub20
	ld b, a
	;get the y offset in vram
	ld a, [rSCY]
	call .div8
	add c
	cp $20
	call nc, .sub20
	ld c, a
	;set vram starting address
	ld hl, $9800
	;move to proper y coordinate
	push de
	ld de, $0020
.loop	
	sub 1
	jr c, .endloop
	add hl, de
	jr .loop
.endloop
	;move to proper x coordinate
	ld d, $00
	ld e, b
	add hl, de
	pop de		
	ret
.div8
	srl a
	srl a
	srl a
	ret
.sub20
	sub $20
	ret

; ;joenote - keeping this is comments in case I ever find it useful for something.
; Copy9800VramWindowToTileMap_cutTrees:
	; call GetBGMapVramBaseAddress
	; ld de, wTileMap
	; ld b, SCREEN_HEIGHT
; .outerloop

	; push hl
	; ld c, SCREEN_WIDTH
; .innerloop
	; call .treeCmp	;see if the tile is a cut tree tile
	; call z, .load
	; inc de
	; call .incHLVramX
	; dec c
	; jr nz, .innerloop
	; pop hl
	
	; call .add32toHL
	; dec b
	; jr nz, .outerloop
	; ret

; .add32toHL	;go to the next y coord row
	; push bc
	; ld bc, $0020
	; add hl, bc
	; pop bc
	; ld a, h	
	; cp $9C
	; ret nz
	; sub $04	;loop back around if overflowing into next vram section
	; ld h, a
	; ret
; .treeCmp
	; ld a, [de]
	; cp $2d
	; jr z, .treeCmp_found
	; cp $2e
	; jr z, .treeCmp_found
	; cp $3d
	; jr z, .treeCmp_found
	; cp $3e
	; jr z, .treeCmp_found
	; ret
; .treeCmp_found
	; ld a, [hl]
	; cp $ff
	; jr z, .treeCmp_found
	; cp $2c
	; ret
; .load
	; ld a, [hl]
	; cp $ff
	; jr z, .load
	; ld [de], a
	; ret
; .incHLVramX
	; ld a, $1F 
	; and l
	; inc hl
	; cp $1F
	; ret nz
	; push bc		;loop back around if overflowing into next vram column
	; ld bc, -32
	; add hl, bc
	; pop bc
	; ret
