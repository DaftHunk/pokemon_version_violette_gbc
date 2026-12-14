VermilionPokecenterScript:
	call Serial_TryEstablishingExternallyClockedConnection
	callba NurseTextLoopBlockerCheckStandard ; PureRGB port
	ret

VermilionPokecenterTextPointers:
	dw VermilionHealNurseText
	dw VermilionPokecenterText2
	dw VermilionPokecenterText3
	dw VermilionTradeNurseText
	dw VermilionChanseyText

VermilionHealNurseText:
	TX_POKECENTER_NURSE

VermilionPokecenterText2:
	TX_FAR _VermilionPokecenterText2
	db "@"

VermilionPokecenterText3:
	TX_FAR _VermilionPokecenterText3
	db "@"

VermilionTradeNurseText:
	TX_CABLE_CLUB_RECEPTIONIST

VermilionChanseyText:
	TX_FAR _ChanseyText
	TX_ASM
	ld a, CHANSEY
	call DisplayPokedex
	jp TextScriptEnd
