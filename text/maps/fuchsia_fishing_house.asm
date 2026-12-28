_FuchsiaFisherHouseText_Greeting::
	text "Je suis le grand"
	line "frère du Maître"
	cont "Pêcheur!"

	para "Moi, mon truc,"
	line "c'est la pêche!"

	para "T'aimes la"
	line "pêche, petit?"
	done

_FuchsiaFisherHouseText_Agreed::
	text "Cool! T'as l'air"
	line "d'un bon gars!"

	para "Prends ça!"
	line "Que la Grand'"
	cont "Pêche soit avec"
	cont "toi, p'tit!"
	prompt

_FuchsiaFisherHouseText_ReceivedRod::
	text "<PLAYER> reçoit"
	line "la @"
	text_ram wStringBuffer
	text "!@"
	text_end

;joenote - add hotkey info
_FuchsiaFisherHouseText_RodHotkey::
	text "Appuie sur SELECT"
	line "pour l'utiliser"
	cont "rapidement!"
	done

_FuchsiaFisherHouseText_Refused::
	text "Oh...Pas cool!"
	line "Pas cool du tout!"
	done

;joenote - swap super and good rod locations
_FuchsiaFisherHouseText_AfterRod::
	text "Salut,"
	line "<PLAYER>!"

	para "Utilise la Mega"
	line "Canne dans n'im-"
	cont "porte quelle eau!"
	cont "Tu peux attraper"
	cont "pleins de #mon"
	cont "différents."

	para "Appuie sur SELECT"
	line "pour l'utiliser"
	cont "rapidement."

	para "Essaie de pêcher"
	line "quand tu le peux!"
	done
