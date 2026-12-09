CinnabarLabFossilRoomScript:
	jp EnableAutoTextBoxDrawing

CinnabarLabFossilRoomTextPointers:
	dw CinnabarLabFossilRoomText1
	dw CinnabarLabFossilRoomText2
	dw CinnabarLabFossilRoomText3
	dw CinnabarLabFossilRoomText4
	dw CinnabarLabFossilRoomText5
	dw CinnabarLabFossilRoomText6

CinnabarLabFossilRoomScript_GetFossilsInBag:
; construct a list of all fossils in the player's bag
	xor a
	ld [wFilteredBagItemsCount], a
	ld de, wFilteredBagItems
	ld hl, FossilsList
.loop
	ld a, [hli]
	and a
	jr z, .done
	push hl
	push de
	ld [wPokedexNum], a
	ld b, a
	predef GetQuantityOfItemInBag
	pop de
	pop hl
	ld a, b
	and a
	jr z, .loop

	; A fossil's in the bag
	ld a, [wPokedexNum]
	ld [de], a
	inc de
	push hl
	ld hl, wFilteredBagItemsCount
	inc [hl]
	pop hl
	jr .loop
.done
	ld a, $ff
	ld [de], a
	ret

FossilsList:
	db DOME_FOSSIL
	db HELIX_FOSSIL
	db OLD_AMBER
	db $00

CinnabarLabFossilRoomText1:
	TX_ASM
	
	;joenote - do not allow if the cloning event sequence has been initiated
	ld hl, CinnabarLabFossilRoomText_MachineUsed
	CheckEvent EVENT_GAVE_GENE_TO_LAB
	jr nz, .done
	CheckEvent EVENT_CLONING_STILL_GESTATING
	jr nz, .done

	CheckEvent EVENT_GAVE_FOSSIL_TO_LAB
	jr nz, .asm_75d96
	ld hl, CinnabarLabFossilRoomText_75dc6
	call PrintText
	call CinnabarLabFossilRoomScript_GetFossilsInBag
	ld a, [wFilteredBagItemsCount]
	and a
	jr z, .asm_75d8d
	callba GiveFossilToCinnabarLab
	jr .asm_75d93
.asm_75d8d
	ld hl, CinnabarLabFossilRoomText_75dcb
.done
	call PrintText
.asm_75d93
	jp TextScriptEnd
.asm_75d96
	CheckEventAfterBranchReuseA EVENT_LAB_STILL_REVIVING_FOSSIL, EVENT_GAVE_FOSSIL_TO_LAB
	jr z, .asm_75da2
	ld hl, CinnabarLabFossilRoomText_75dd0
	call PrintText
	jr .asm_75d93
.asm_75da2
	call LoadFossilItemAndMonNameBank1D
	ld hl, CinnabarLabFossilRoomText_75dd5
	call PrintText
	SetEvent EVENT_LAB_HANDING_OVER_FOSSIL_MON
	ld a, [wFossilMon]
	ld b, a
	ld c, 30
	call GivePokemon
	jr nc, .asm_75d93
	ResetEvents EVENT_GAVE_FOSSIL_TO_LAB, EVENT_LAB_STILL_REVIVING_FOSSIL, EVENT_LAB_HANDING_OVER_FOSSIL_MON
	jr .asm_75d93

CinnabarLabFossilRoomText_75dc6:
	TX_FAR _CinnabarLabFossilRoomText_75dc6
	db "@"

CinnabarLabFossilRoomText_75dcb:
	TX_FAR _CinnabarLabFossilRoomText_75dcb
	db "@"

CinnabarLabFossilRoomText_75dd0:
	TX_FAR _CinnabarLabFossilRoomText_75dd0
	db "@"

CinnabarLabFossilRoomText_75dd5:
	TX_FAR _CinnabarLabFossilRoomText_75dd5
	db "@"

CinnabarLabFossilRoomText2:
	TX_ASM
	ld a, $3
	ld [wWhichTrade], a
	predef DoInGameTradeDialogue
	jp TextScriptEnd

LoadFossilItemAndMonNameBank1D:
	jpba LoadFossilItemAndMonName

	
;joenote - adding a cloning NPC
CinnabarLabFossilRoomText3:
	TX_ASM
;do not allow if the fossil event sequence has been initiated
	ld hl, CinnabarLabFossilRoomText_MachineUsed
	CheckEvent EVENT_GAVE_FOSSIL_TO_LAB
	jp nz, .done
	CheckEvent EVENT_LAB_STILL_REVIVING_FOSSIL
	jp nz, .done
	CheckEvent EVENT_LAB_HANDING_OVER_FOSSIL_MON
	jp nz, .done
	CheckEvent EVENT_CLONING_STILL_GESTATING	;still gestating pokemon
	jp nz, .done
	
	ld hl, CinnabarLabFossilRoomText_Party
	ld a, [wPartyCount]
	cp 2
	jp c, .done
	cp 6
	jp nc, .done
	
	CheckEvent EVENT_GAVE_GENE_TO_LAB	;gave gene sample to lab
	jp nz, .getMon
	
;do not allow cloning of legendary pokemon
	ld a, [wPartyMon1Species]
	ld hl, CinnabarLabFossilRoomText_Legend
	cp MEW
	jp z, .done
	cp MEWTWO
	jp z, .done
	cp ARTICUNO
	jp z, .done
	cp ZAPDOS
	jp z, .done
	cp MOLTRES
	jp z, .done
	cp MEWTWO_ARMOR
	jp z, .done
	cp HOOH
	jp z, .done

	callba GenericMoneyDisplayScript
	ld hl, CinnabarLabFossilRoomText_Clone0
	call PrintText
	call YesNoChoice
	ld hl, CinnabarLabFossilRoomText_Bye
	ld a, [wCurrentMenuItem]
	and a
	jp nz, .done
	
	;charge 200 money
	xor a
	ld [hMoney], a	
	ld [hMoney + 2], a	
	ld a, $02
	ld [hMoney + 1], a  
	call HasEnoughMoney
	jr nc, .enoughMoney
	; not enough money
	ld hl, CinnabarLabFossilRoomText_NoMoney
	jp .done
.enoughMoney
	; Charge 200 money
	xor a
	ld [wPriceTemp], a
	ld [wPriceTemp + 2], a	
	ld a, $02
	ld [wPriceTemp + 1], a	
	ld hl, wPriceTemp + 2
	ld de, wPlayerMoney + 2
	ld c, $3
	predef SubBCDPredef
	
	callba GenericMoneyDisplayScript
	ld a, SFX_PURCHASE
	call PlaySoundWaitForCurrent
	call WaitForSoundToFinish
	
	ld a, [wPartyMon1DVs]
	ld b, a
	ld a, [wPartyMon1DVs+1]
	ld c, a
	ld a, [wPartyMon2DVs]
	ld d, a
	ld a, [wPartyMon2DVs+1]
	ld e, a
	predef DVPunnettSquare

	ld a, h
	ld [wFossilMonDVs], a
	and $F0
	swap a
	ld [wBuffer], a
	ld a, h
	and $0F
	ld [wBuffer+1], a
	ld a, l
	ld [wFossilMonDVs+1], a
	and $F0
	swap a
	ld [wBuffer+2], a
	ld a, l
	and $0F
	ld [wBuffer+3], a
	
	ld hl, CinnabarLabFossilRoomText_Clone1
	call PrintText
	call YesNoChoice
	ld hl, CinnabarLabFossilRoomText_Bye
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .done
	
	ld hl, CinnabarLabFossilRoomText_Clone2
	call PrintText
	call YesNoChoice
	ld hl, CinnabarLabFossilRoomText_Bye
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .done
	
	;charge 10000 money
	xor a
	ld [hMoney + 2], a
	ld [hMoney + 1], a
	ld a, $01
	ld [hMoney], a
	call HasEnoughMoney
	jr nc, .enoughMoney2
	; not enough money
	ld hl, CinnabarLabFossilRoomText_NoMoney
	jr .done
.enoughMoney2
	; Charge 10000 money
	xor a
	ld [wPriceTemp + 2], a
	ld [wPriceTemp + 1], a
	ld a, $01
	ld [wPriceTemp], a
	ld hl, wPriceTemp + 2
	ld de, wPlayerMoney + 2
	ld c, $3
	predef SubBCDPredef
	
	callba GenericMoneyDisplayScript
	ld a, SFX_PURCHASE
	call PlaySoundWaitForCurrent
	call WaitForSoundToFinish
	

	ld a, [wPartyMon1Species]
	ld [wFossilMon], a
	SetEvent EVENT_GAVE_GENE_TO_LAB
	SetEvent EVENT_CLONING_STILL_GESTATING
	ld hl, CinnabarLabFossilRoomText_Clone3

.done
	call PrintText
.end
	jp TextScriptEnd

.getMon
	ld hl, CinnabarLabFossilRoomText_Clone4
	call PrintText
	
	ld a, [wFossilMon]
	ld [wcf91], a
	push de
	callba DevolveMon
	callba DevolveMon
	pop de
	
	ld a, [wcf91]
	ld b, a
	ld c, 5
	call GivePokemon
	
	ld a, [wPartyCount]
	dec a
	ld bc, wPartyMon2 - wPartyMon1
	ld hl, wPartyMon1DVs
	call AddNTimes
	ld a, [wFossilMonDVs]
	ld [hli], a
	ld a, [wFossilMonDVs+1]
	ld [hl], a

	ResetEvents EVENT_GAVE_GENE_TO_LAB, EVENT_CLONING_STILL_GESTATING
	jr .end
	

CinnabarLabFossilRoomText4:
	TX_ASM
	ld hl, CinnabarLabFossilRoomText_Book1A
	call PrintText
	ld hl, CinnabarLabFossilRoomText_Book0
	call PrintText
	call YesNoChoice
	ld hl, CinnabarLabFossilRoomText_Bye
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .done
	ld hl, CinnabarLabFossilRoomText_Book1B
.done
	call PrintText
	jp TextScriptEnd

CinnabarLabFossilRoomText5:
	TX_ASM
	ld hl, CinnabarLabFossilRoomText_Book2A
	call PrintText
	ld hl, CinnabarLabFossilRoomText_Book0
	call PrintText
	call YesNoChoice
	ld hl, CinnabarLabFossilRoomText_Bye
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .done
	ld hl, CinnabarLabFossilRoomText_Book2B
.done
	call PrintText
	jp TextScriptEnd

CinnabarLabFossilRoomText6:
	TX_ASM
	ld hl, CinnabarLabFossilRoomText_Book3A
	call PrintText
	ld hl, CinnabarLabFossilRoomText_Book0
	call PrintText
	call YesNoChoice
	ld hl, CinnabarLabFossilRoomText_Bye
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .done
	ld hl, CinnabarLabFossilRoomText_Book3B
.done
	call PrintText
	jp TextScriptEnd



CinnabarLabFossilRoomText_Clone0:
	TX_FAR _CinnabarLabFossilRoomText_Clone0
	db "@"
CinnabarLabFossilRoomText_Clone1:
	TX_FAR _CinnabarLabFossilRoomText_Clone1
	db "@"
CinnabarLabFossilRoomText_Clone2:
	TX_FAR _CinnabarLabFossilRoomText_Clone2
	db "@"
CinnabarLabFossilRoomText_Clone3:
	TX_FAR _CinnabarLabFossilRoomText_Clone3
	db "@"
CinnabarLabFossilRoomText_Clone4:
	TX_FAR _CinnabarLabFossilRoomText_Clone4
	db "@"
CinnabarLabFossilRoomText_MachineUsed:
	TX_FAR _CinnabarLabFossilRoomText_MachineUsed
	db "@"
CinnabarLabFossilRoomText_Bye:
	TX_FAR _CinnabarLabFossilRoomText_Bye
	db "@"
CinnabarLabFossilRoomText_NoMoney:
	TX_FAR _CinnabarLabFossilRoomText_NoMoney
	db "@"
CinnabarLabFossilRoomText_Party:
	TX_FAR _CinnabarLabFossilRoomText_Party
	db "@"
CinnabarLabFossilRoomText_Legend:
	TX_FAR _CinnabarLabFossilRoomText_Legend
	db "@"
CinnabarLabFossilRoomText_Book0:
	TX_FAR _CinnabarLabFossilRoomText_Book0
	db "@"
CinnabarLabFossilRoomText_Book1A:
	TX_FAR _CinnabarLabFossilRoomText_Book1A
	db "@"
CinnabarLabFossilRoomText_Book1B:
	TX_FAR _CinnabarLabFossilRoomText_Book1B
	db "@"
CinnabarLabFossilRoomText_Book2A:
	TX_FAR _CinnabarLabFossilRoomText_Book2A
	db "@"
CinnabarLabFossilRoomText_Book2B:
	TX_FAR _CinnabarLabFossilRoomText_Book2B
	db "@"
CinnabarLabFossilRoomText_Book3A:
	TX_FAR _CinnabarLabFossilRoomText_Book3A
	db "@"
CinnabarLabFossilRoomText_Book3B:
	TX_FAR _CinnabarLabFossilRoomText_Book3B
	db "@"
