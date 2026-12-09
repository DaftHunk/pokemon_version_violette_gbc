Route12GateUpstairsScript:
	jp DisableAutoTextBoxDrawing

Route12GateUpstairsTextPointers:
	dw Route12GateUpstairsText1
	dw Route12GateUpstairsText_Place

Route12GateUpstairsText1:
	TX_ASM
	CheckEvent EVENT_GOT_TM39, 1
	jr c, .asm_0ad3c
	ld hl, TM39PreReceiveText
	call PrintText
	lb bc, TM39_SWIFT, 1
	call GiveItem
	jr nc, .BagFull
	ld hl, ReceivedTM39Text
	call PrintText
	SetEvent EVENT_GOT_TM39
	jr .asm_4ba56
.BagFull
	ld hl, TM39NoRoomText
	call PrintText
	jr .asm_4ba56
.asm_0ad3c
	ld hl, TM39ExplanationText
	call PrintText
.asm_4ba56
	jp TextScriptEnd

TM39PreReceiveText:
	TX_FAR _TM39PreReceiveText
	db "@"

ReceivedTM39Text:
	TX_FAR _ReceivedTM39Text
	TX_SFX_ITEM_1
	db "@"

TM39ExplanationText:
	TX_FAR _TM39ExplanationText
	db "@"

TM39NoRoomText:
	TX_FAR _TM39NoRoomText
	db "@"

Route12GateUpstairsText_Place:
	TX_ASM
	ld hl, Route12GateUpstairsText_Binoculars
	ld b, SPRITE_FACING_UP

	call PrintTextIfFacing
	jp c, TextScriptEnd ; wrong direction: no interaction

	ld d, PLACE_LAVENDERTOWN
	callba DisplayPhotoLocation
	ld hl, .caption
	call PrintText
	callba RestoreAfterPhoto
	jp TextScriptEnd
.caption
	text "Vous voyez la"
	line "Tour #mon!"
	prompt
	db "@"

Route12GateUpstairsText_Binoculars:
	TX_FAR _Route12GateUpstairsText_Binoculars
	db "@"

; Print the text in hl if the player faces the direction in b (SPRITE_FACING_*).
; Carry set = wrong direction: the caller must end the script right away.
PrintTextIfFacing:
	ld a, [wSpriteStateData1 + 9]
	cp b
	jr z, .facing
	scf ; wrong direction
	ld a, $1
	jr .done
.facing
	call PrintText
	xor a
.done
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ret
