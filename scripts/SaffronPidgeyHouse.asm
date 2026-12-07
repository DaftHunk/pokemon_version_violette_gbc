SaffronPidgeyHouseScript:
	jp EnableAutoTextBoxDrawing

SaffronPidgeyHouseTextPointers:
	dw SaffronPidgeyHouseText1
	dw SaffronPidgeyHouseText2
	dw SaffronPidgeyHouseText3
	dw SaffronPidgeyHouseText4

SaffronPidgeyHouseText1:
	TX_FAR _SaffronPidgeyHouseText1
	db "@"

SaffronPidgeyHouseText2:
	TX_FAR _SaffronPidgeyHouseText2
	TX_ASM
	ld a, PIDGEY
	call DisplayPokedex
	jp TextScriptEnd

SaffronPidgeyHouseText3:
	TX_FAR _SaffronPidgeyHouseText3
	db "@"

SaffronPidgeyHouseText4:
	TX_FAR _SaffronPidgeyHouseText4
	db "@"