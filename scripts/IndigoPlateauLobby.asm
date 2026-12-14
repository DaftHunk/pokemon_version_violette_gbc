IndigoPlateauLobbyScript:
	call Serial_TryEstablishingExternallyClockedConnection
	callba NurseTextLoopBlockerCheckPlateau ; PureRGB port
	ld hl, wCurrentMapScriptFlags
	bit BIT_CUR_MAP_LOADED_2, [hl]
	res BIT_CUR_MAP_LOADED_2, [hl]
	ret z
	ld hl, wBeatLorelei
	bit 1, [hl]
	res 1, [hl]
	ret z
	; Elite 4 events
	ResetEventRange ELITE4_EVENTS_START, EVENT_INDIGO_LANCES_ROOM_LOCK_DOOR
	ret

IndigoPlateauLobbyTextPointers:
	dw IndigoHealNurseText
	dw IndigoPlateauLobbyText2
	dw IndigoPlateauLobbyText3
	dw IndigoCashierText
	dw IndigoTradeNurseText
	dw IndigoChanseyText

IndigoHealNurseText:
	TX_POKECENTER_NURSE

IndigoPlateauLobbyText2:
	TX_ASM
	CheckEvent EVENT_ELITE_4_BEATEN ;joenote - add text for after beating the elite 4
	ld hl, IndigoPlateauLobbyText2_normal
	jr z, .print
	ld hl, IndigoPlateauLobbyText2_ALT
.print	
	call PrintText
	jp TextScriptEnd
	
IndigoPlateauLobbyText2_normal:
	TX_FAR _IndigoPlateauLobbyText2
	db "@"

IndigoPlateauLobbyText3:
	TX_FAR _IndigoPlateauLobbyText3
	db "@"

IndigoTradeNurseText:
	TX_CABLE_CLUB_RECEPTIONIST

IndigoPlateauLobbyText2_ALT:
	text "Yo! Champion"
	line "d'hier et"
	cont "d'aujourd'hui!"

	para "A la Ligue #mon"
	line "tu vas devoir"
	cont "affronter le"
	cont "Conseil des 4"
	cont "à la suite."

	para "Si tu perds, tu"
	line "devras recommencer"
	cont "à zéro!"
	cont "Bref tu connais."
	cont "Alors vas y!"
	done
	db "@"

IndigoChanseyText:
	TX_FAR _ChanseyText
	TX_ASM
	ld a, CHANSEY
	call DisplayPokedex
	jp TextScriptEnd
