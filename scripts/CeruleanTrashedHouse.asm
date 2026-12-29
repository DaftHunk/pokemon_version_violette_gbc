CeruleanHouseTrashedScript:
	call EnableAutoTextBoxDrawing
	ret

CeruleanHouseTrashedTextPointers:
	dw CeruleanHouseTrashedText1
	dw CeruleanHouseTrashedText_RobbedWoman
	dw CeruleanHouseTrashedText_NewWayOut

CeruleanHouseTrashedText1:
	TX_ASM
	ld b, HM06_DIG
	predef GetQuantityOfItemInBag
	and b
	jr z, .noHM

	ld hl, CeruleanHouseTrashedText_FoundHM
	call PrintText
	jr .endScript

.noHM
	ld hl, CeruleanHouseTrashedText_RobbedMan
	call PrintText
; fallthrough
.endScript
	jp TextScriptEnd

CeruleanHouseTrashedText_RobbedMan:
	TX_FAR _CeruleanHouseTrashedText_RobbedMan
	db "@"

CeruleanHouseTrashedText_FoundHM:
	TX_FAR _CeruleanHouseTrashedText_FoundHM
	db "@"

CeruleanHouseTrashedText_RobbedWoman:
	TX_FAR _CeruleanHouseTrashedText_RobbedWoman
	db "@"

CeruleanHouseTrashedText_NewWayOut:
	TX_FAR _CeruleanHouseTrashedText_NewWayOut
	db "@"
