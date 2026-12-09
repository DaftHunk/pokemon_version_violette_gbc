CinnabarLabTradeRoomScript:
	jp EnableAutoTextBoxDrawing

CinnabarLabTradeRoomTextPointers:
	dw CinnabarLabTradeRoomText1
	dw CinnabarLabTradeRoomText2
	dw CinnabarLabTradeRoomText3
	dw CinnabarLabTradeRoomSign_Photo

CinnabarLabTradeRoomText1:
	TX_ASM
	CheckBothEventsSet EVENT_GOT_DOME_FOSSIL, EVENT_GOT_HELIX_FOSSIL
	jr z, .showAlreadyBoughtText ;already bought fossils
	;else
	ld hl, CinnabarLabTradeRoomTextFossileChampion
	call PrintText
	call ManualTextScroll
	CheckEvent EVENT_GOT_DOME_FOSSIL
	;if player choose dome ask for helix
	jr nz, .displayHelixText
	;otherwise ask for dome
	ld hl, CinnabarLabTradeRoomTextFossileDome
	call PrintText
	call ManualTextScroll
	jr .askForBuyingFossile
.showAlreadyBoughtText
	ld hl, CinnabarLabTradeRoomTextFossile2
	call PrintText
	jp .textEnd
.displayHelixText
	ld hl, CinnabarLabTradeRoomTextFossileHelix
	call PrintText
	jr .askForBuyingFossile
.askForBuyingFossile
	;prompt a yes/no choice
	call YesNoChoice
	;load the player choice
	ld a, [wCurrentMenuItem]
	;check the player choice
	and a
	jr nz, .textNo	;if no, jump
	;otherwise charge 10000 money
	ld [hMoney + 2], a
	ld [hMoney + 1], a
	ld a, $01
	ld [hMoney], a
	call HasEnoughMoney
	jr nc, .enoughMoney
	; not enough money
	ld hl, CinnabarLabTradeRoomTextFossileNoMoney
	call PrintText
	jr .textEnd
.textNo
	ld hl, CinnabarLabTradeRoomTextFossileNo
	call PrintText
	jr .textEnd
.enoughMoney
	CheckEvent EVENT_GOT_DOME_FOSSIL
	;if player choose dome give helix
	jr nz, .giveHelix
	;otherwise give dome
	lb bc, DOME_FOSSIL, 1
	call GiveItem
	jr nc, .bagFull
	SetEvent EVENT_GOT_DOME_FOSSIL
	jr .takeMoneyAndThanks
.giveHelix
	lb bc, HELIX_FOSSIL, 1
	call GiveItem
	jr nc, .bagFull
	SetEvent EVENT_GOT_HELIX_FOSSIL
.takeMoneyAndThanks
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
	ld hl, CinnabarLabTradeRoomTextFossileYes
	call PrintText
	jr .textEnd
.bagFull
	ld hl, CinnabarLabTradeRoomTextFossileBagFull
	call PrintText
	jr .textEnd
.textEnd
	jp TextScriptEnd

CinnabarLabTradeRoomTextFossile2:
	TX_FAR _CinnabarLabTradeRoomTextFossile2
	db "@"
CinnabarLabTradeRoomTextFossileChampion:
	TX_FAR _CinnabarLabTradeRoomTextFossileChampion
	db "@"
CinnabarLabTradeRoomTextFossileDome:
	TX_FAR _CinnabarLabTradeRoomTextFossileDome
	db "@"
CinnabarLabTradeRoomTextFossileHelix:
	TX_FAR _CinnabarLabTradeRoomTextFossileHelix
	db "@"
CinnabarLabTradeRoomTextFossileYes:
	TX_FAR _CinnabarLabTradeRoomTextFossileYes
	db "@"
CinnabarLabTradeRoomTextFossileNo:
	TX_FAR _CinnabarLabTradeRoomTextFossileNo
	db "@"
CinnabarLabTradeRoomTextFossileNoMoney:
	TX_FAR _CinnabarLabTradeRoomTextFossileNoMoney
	db "@"
CinnabarLabTradeRoomTextFossileBagFull:
	TX_FAR _CinnabarLabTradeRoomTextFossileBagFull
	db "@"

CinnabarLabTradeRoomText2:
	TX_ASM
	ld a, $7
	ld [wWhichTrade], a
	jr CinnabarLabTradeRoomDoTrade

CinnabarLabTradeRoomText3:
	TX_ASM
	ld a, $8
	ld [wWhichTrade], a
CinnabarLabTradeRoomDoTrade:
	predef DoInGameTradeDialogue
	jp TextScriptEnd

CinnabarLabTradeRoomSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_GRIMER
	ld d, PHOTO_GRIMER
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Tadmorv, créé par"
	line "la pollution"
	prompt
	db "@"
