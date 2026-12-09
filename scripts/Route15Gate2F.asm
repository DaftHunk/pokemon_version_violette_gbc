Route15GateUpstairsScript:
	jp DisableAutoTextBoxDrawing

Route15GateUpstairsTextPointers:
	dw Route15GateUpstairsText1
	dw Route15GateUpstairsText_Place

Route15GateUpstairsText1:
	TX_ASM
	CheckEvent EVENT_GOT_EXP_ALL
	jr nz, .asm_49683

	ld a, 50 ; pokemon needed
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
	ld a, EXP_ALL ; oak's aide reward
	ld [hOaksAideRewardItem], a
	ld [wPokedexNum], a
	call GetItemName
	ld hl, wcd6d
	ld de, wOaksAideRewardItemName
	ld bc, ITEM_NAME_LENGTH
	call CopyData
	predef OaksAideScript
	ld a, [hOaksAideResult]
	cp $1
	jr nz, .asm_49689
	SetEvent EVENT_GOT_EXP_ALL
.asm_49683
	ld hl, Route15GateUpstairsText_4968c
	call PrintText
.asm_49689
	jp TextScriptEnd

Route15GateUpstairsText_4968c:
	TX_FAR _Route15GateUpstairsText_4968c
	db "@"

Route15GateUpstairsText_Place:
	TX_ASM
	ld hl, Route15UpstairsText_Binoculars
	ld b, SPRITE_FACING_UP

	call PrintTextIfFacing
	jp c, TextScriptEnd ; wrong direction: no interaction

	ld d, PLACE_SEAFOAMISLANDS
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Vous voyez deux"
	line "petites îles!"
	prompt
	db "@"

Route15UpstairsText_Binoculars:
	TX_FAR _Route15UpstairsBinocularsText
	db "@"
