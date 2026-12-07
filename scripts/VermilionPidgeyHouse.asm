VermilionPidgeyHouseScript:
	call EnableAutoTextBoxDrawing
	ret

VermilionPidgeyHouseTextPointers:
	dw VermilionPidgeyHouseText1
	dw VermilionPidgeyHouseText2
	dw VermilionPidgeyHouseText3

VermilionPidgeyHouseText1:
	TX_FAR _VermilionPidgeyHouseText1
	db "@"

VermilionPidgeyHouseText2:
	TX_FAR _VermilionPidgeyHouseText2
	TX_ASM
	ld a, PIDGEY
	call DisplayPokedex
	jp TextScriptEnd

VermilionPidgeyHouseText3:
	TX_FAR _VermilionPidgeyHouseText3
	db "@"
