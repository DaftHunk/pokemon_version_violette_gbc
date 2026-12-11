CeladonDinerScript:
	call EnableAutoTextBoxDrawing
	ret

CeladonDinerTextPointers:
	dw CeladonDinerText1
	dw CeladonDinerText2
	dw CeladonDinerText3
	dw CeladonDinerText4
	dw CeladonDinerText5
	dw CeladonDinerText6
	dw CeladonDinerSign_Growlithe
	dw CeladonDinerSign_Photo
	dw CeladonDinerSign_Growlithe

CeladonDinerText1:
	TX_FAR _CeladonDinerText1
	db "@"

CeladonDinerText2:
	TX_FAR _CeladonDinerText2
	db "@"

CeladonDinerText3:
	TX_FAR _CeladonDinerText3
	db "@"

CeladonDinerText4:
	TX_FAR _CeladonDinerText4
	db "@"

CeladonDinerText5:
	TX_ASM
	CheckEvent EVENT_GOT_COIN_CASE
	jr nz, .asm_eb14d
	ld hl, CeladonDinerText_491a7
	call PrintText
	lb bc, COIN_CASE, 1
	call GiveItem
	jr nc, .BagFull
	SetEvent EVENT_GOT_COIN_CASE
	ld hl, ReceivedCoinCaseText
	call PrintText
	jr .asm_68b61
.BagFull
	ld hl, CoinCaseNoRoomText
	call PrintText
	jr .asm_68b61
.asm_eb14d
	ld hl, CeladonDinerText_491b7
	call PrintText
.asm_68b61
	jp TextScriptEnd

CeladonDinerText_491a7:
	TX_FAR _CeladonDinerText_491a7
	db "@"

ReceivedCoinCaseText:
	TX_FAR _ReceivedCoinCaseText
	TX_SFX_KEY_ITEM
	db "@"

CoinCaseNoRoomText:
	TX_FAR _CoinCaseNoRoomText
	db "@"

CeladonDinerText_491b7:
	TX_FAR _CeladonDinerText_491b7
	db "@"

CeladonDinerText6:
	TX_FAR _CeladonDiner_Aide
	db "@"

CeladonDinerSign_Photo:
	TX_ASM
	SetEvent EVENT_PHOTO_ALBUM_0 + PHOTO_GROWLITHE
	ld d, PHOTO_GROWLITHE
	callba DisplayPhoto
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Au Caninos"
	line "mal léché"
	prompt
	db "@"

CeladonDinerSign_Growlithe:
	TX_FAR _CeladonDinerSign_Growlithe
	TX_ASM
	ld a, GROWLITHE
	call DisplayPokedex
	jp TextScriptEnd
