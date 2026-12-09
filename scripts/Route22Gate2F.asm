Route22GateUpstairsScript:
	jp DisableAutoTextBoxDrawing

Route22GateUpstairsTextPointers:
	dw Route22GateUpstairsText_Assistant
	dw Route22GateUpstairsText_Cup
	dw Route22GateUpstairsText_Cup
	dw Route22GateUpstairsText_Champion
	dw Route22GateUpstairsText_Champion
	dw Route22GateUpstairsText_Place

Route22GateUpstairsText_Assistant:
	TX_ASM
	CheckEvent EVENT_GOT_EXP_CATCH_UP
	jr nz, .itemGiven

	ld a, 75 ; pokemon needed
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
	ld a, EXP_CATCH_UP ; oak's aide reward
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
	jr nz, .endScript
	
	SetEvent EVENT_GOT_EXP_CATCH_UP
.itemGiven
	ld hl, Route22GateUpstairsText_ExpCatchUp
	call PrintText
.endScript
	jp TextScriptEnd

Route22GateUpstairsText_ExpCatchUp:
	TX_FAR _Route22GateUpstairsText_ExpCatchUp
	db "@"

Route22GateUpstairsText_Cup:
	TX_ASM
	ld hl, Route22GateUpstairsText_CupText
	call PrintText
	jp TextScriptEnd

Route22GateUpstairsText_CupText:
	TX_FAR _Route22GateUpstairsText_Cup
	db "@"

Route22GateUpstairsText_Champion:
	TX_ASM
	ld hl, Route22GateUpstairsText_ChampionText
	call PrintText
	jp TextScriptEnd

Route22GateUpstairsText_ChampionText:
	TX_FAR _Route22GateUpstairsText_Champion
	db "@"

Route22GateUpstairsText_Place:
	TX_ASM
	ld hl, Route22GateUpstairsText_Binoculars
	ld b, SPRITE_FACING_UP

	call PrintTextIfFacing
	jp c, TextScriptEnd ; wrong direction: no interaction

	ld d, PLACE_INDIGOPLATEAU
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "La mythique Route"
	line "Victoire s'étend"
	cont "devant vos yeux!"
	prompt
	db "@"

Route22GateUpstairsText_Binoculars:
	TX_FAR _Route22GateUpstairsText_Binoculars
	db "@"
