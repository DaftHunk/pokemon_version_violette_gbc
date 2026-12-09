Route11GateUpstairsScript:
	jp DisableAutoTextBoxDrawing

Route11GateUpstairsTextPointers:
	dw Route11GateUpstairsText1
	dw Route11GateUpstairsText2
	dw Route11GateUpstairsText_Place

Route11GateUpstairsText1:
	TX_ASM
	xor a
	ld [wWhichTrade], a
	predef DoInGameTradeDialogue
Route11GateUpstairsScriptEnd:
	jp TextScriptEnd

Route11GateUpstairsText2:
	TX_ASM
	CheckEvent EVENT_GOT_ITEMFINDER, 1
	jr c, .asm_4949b
	ld a, 30 ; pokemon needed
	ld [hOaksAideRequirement], a
	; check for Nuzzlocke
	ld a, [wGameplayOptions]
	bit BIT_GAMEPLAY_NUZLOCKE, a
	jr z, .next
	; if Nuzzlocke enabled decrease to 10 mons
	ld a, 10 ; pokemon needed
	ld [hOaksAideRequirement], a
	; fallthrough
.next	
	ld a, ITEMFINDER ; oak's aide reward
	ld [hOaksAideRewardItem], a
	ld [wPokedexNum], a
	call GetItemName
	ld h, d
	ld l, e
	ld de, wOaksAideRewardItemName
	ld bc, ITEM_NAME_LENGTH
	call CopyData
	predef OaksAideScript
	ld a, [hOaksAideResult]
	dec a
	jr nz, .asm_494a1
	SetEvent EVENT_GOT_ITEMFINDER
.asm_4949b
	ld hl, Route11GateUpstairsText_ItemFinder
	call PrintText
.asm_494a1
	jr Route11GateUpstairsScriptEnd

Route11GateUpstairsText_ItemFinder:
	TX_FAR _Route11GateUpstairsText_ItemFinder
	db "@"

Route11GateUpstairsText_Place:
	TX_ASM
	ld hl, Route11GateUpstairsText_Binoculars
	ld b, SPRITE_FACING_UP

	call PrintTextIfFacing
	jp c, TextScriptEnd ; wrong direction: no interaction

	ld d, PLACE_ROCKMOUNTAIN
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Il n'y a qu'un"
	line "seul chemin pour"
	cont "aller de Azuria"
	cont "à Lavanville:"
	cont "la Grotte Sombre!"
	prompt
	db "@"

Route11GateUpstairsText_Binoculars:
	TX_FAR _Route11GateUpstairsText_Binoculars
	db "@"
