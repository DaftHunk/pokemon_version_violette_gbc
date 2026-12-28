BikeShopScript:
	jp EnableAutoTextBoxDrawing

BikeShopTextPointers:
	dw BikeShopText1
	dw BikeShopText2
	dw BikeShopText3
	dw BikeShopText_BasketBike
	dw BikeShopText_Toolbox
	dw BikeShopText_Gatcha

BikeShopText1:
	TX_ASM
	CheckEvent EVENT_GOT_BICYCLE
	jr z, .asm_260d4
	ld hl, BikeShopText_After
	call PrintText
	jp .Done
.asm_260d4
	ld b, BIKE_VOUCHER
	call IsItemInBag
	jr z, .asm_41190
	ld hl, BikeShopText_Coupon
	call PrintText
	lb bc, BICYCLE, 1
	call GiveItem
	jr nc, .BagFull
	ld a, BIKE_VOUCHER
	ld [hItemToRemoveID], a
	callba RemoveItemByID
	SetEvent EVENT_GOT_BICYCLE
	ld hl, BikeShopText_Received
	call PrintText
	jr .Done
.BagFull
	callba BagPrintNoRoomText
	jr .Done
.asm_41190
	ld hl, BikeShopText_Greeting
	call PrintText
	xor a
	ld [wCurrentMenuItem], a
	ld [wLastMenuItem], a
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuWatchedKeys], a
	ld a, $1
	ld [wMaxMenuItem], a
	ld a, $2
	ld [wTopMenuItemY], a
	ld a, $1
	ld [wTopMenuItemX], a
	ld hl, wStatusFlags5
	set 6, [hl]
	coord hl, 0, 0
	ld b, $4
	ld c, $f
	call TextBoxBorder
	call UpdateSprites
	coord hl, 2, 2
	ld de, BikeShopMenuText
	call PlaceString
	coord hl, 8, 3
	ld de, BikeShopMenuPrice
	call PlaceString
	ld hl, BikeShopText_Sell
	call PrintText
;joenote - from pokeyellow: This fixes the bike shop insta-text glitch.
;just need to move it up a few lines.
	ld hl, wStatusFlags5
	res 6, [hl]
	call HandleMenuInput
	bit 1, a
	jr nz, .cancel
;	ld hl, wStatusFlags5
;	res 6, [hl]
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .cancel
	ld hl, BikeShopText_NoMoney
	call PrintText
.cancel
	ld hl, BikeShopComeAgainText
	call PrintText
.Done
	jp TextScriptEnd

BikeShopMenuText:
	db   "Bicyclette"
	next "Retour@"

BikeShopMenuPrice:
	db "1000000¥@"

BikeShopText_Greeting:
	TX_FAR _BikeShopText_Greeting
	db "@"

BikeShopText_Sell:
	TX_FAR _BikeShopText_Sell
	db "@"

BikeShopText_NoMoney:
	TX_FAR _BikeShopText_NoMoney
	db "@"

BikeShopText_Coupon:
	TX_FAR _BikeShopText_Coupon
	db "@"

BikeShopText_Received:
	TX_FAR _BikeShopText_Received
	TX_SFX_KEY_ITEM
	db "@"

BikeShopComeAgainText:
	TX_FAR _BikeShopComeAgainText
	db "@"

BikeShopText_After:
	TX_FAR _BikeShopText_After
	db "@"

BikeShopText2:
	TX_ASM
	ld hl, BikeShopText_VTT
	call PrintText
	jp TextScriptEnd

BikeShopText_VTT:
	TX_FAR _BikeShopText_VTT
	db "@"

BikeShopText3:
	TX_ASM
	CheckEvent EVENT_GOT_BICYCLE

	ld hl, BikeShopText_CoolBike
	jr nz, .endScript

	ld hl, BikeShopText_Expensive
; fallthrough
.endScript
	call PrintText
	jp TextScriptEnd

BikeShopText_Expensive:
	TX_FAR _BikeShopText_Expensive
	db "@"

BikeShopText_CoolBike:
	TX_FAR _BikeShopText_CoolBike
	db "@"

BikeShopText_BasketBike:
	TX_FAR _BikeShopText_BasketBike
	db "@"

BikeShopText_Toolbox:
	TX_FAR _BikeShopText_Toolbox
	db "@"

BikeShopText_Gatcha:
	TX_FAR _BikeShopText_Gatcha
	db "@"
