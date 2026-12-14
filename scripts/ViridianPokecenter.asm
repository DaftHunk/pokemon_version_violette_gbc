ViridianPokeCenterScript:
	call Serial_TryEstablishingExternallyClockedConnection
	callba NurseTextLoopBlockerCheckStandard ; PureRGB port
	ret

ViridianPokecenterTextPointers:
	dw ViridianHealNurseText
	dw ViridianPokeCenterText2
	dw ViridianPokeCenterText3
	dw ViridianTradeNurseText
	dw ViridianPokeCenter_AideRandom
	dw ViridianChanseyText

ViridianHealNurseText:
	TX_POKECENTER_NURSE

ViridianPokeCenterText2:
	TX_FAR _ViridianPokeCenterText2
	db "@"

ViridianPokeCenterText3:
	TX_FAR _ViridianPokeCenterText3
	db "@"

ViridianTradeNurseText:
	TX_CABLE_CLUB_RECEPTIONIST

ViridianPokeCenter_AideRandom:
	TX_FAR _ViridianPokeCenter_AideRandom
	db "@"

ViridianChanseyText:
	TX_FAR _ChanseyText
	TX_ASM
	ld a, CHANSEY
	call DisplayPokedex
	jp TextScriptEnd
