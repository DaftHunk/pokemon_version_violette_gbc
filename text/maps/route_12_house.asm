_Route12FisherHouseText_Greeting::
	text "Mon frère,"
	line "j'suis le maître"
	cont "pêcheur!"

	para "Moi, dans la vie,"
	line "j'suis pêcheur!"

	para "T'aimes la pêche,"
	line "mon frère?"
	done

_Route12FisherHouseText_Agreed::
	text "Trop cool!"
	line "J't'aime bien!"

	para "Prends cette"
	line "Canne à pêche!"
	prompt

_Route12FisherHouseText_ReceivedRod::
	text "<PLAYER> obtient:"
	line "@"
	text_ram wStringBuffer
	text "!@"
	text_end

_Route12FisherHouseText_Received::
;joenote - add hotkey info
	text "Appuie sur SELECT"
	line "pour l'utiliser"
	cont "rapidement."

	para "La pêche c'est"
	line "comme la vie!"

	para "Quand ça mord,"
	line "ça va! "
	cont "Quand ça mord"
	cont "pas, ça va pas!"
	done

_Route12FisherHouseText_Refused::
	text "Oh... Je suis"
	line "très déçu..."
	done

_Route12FisherHouseText_After::
	text "Salut,"
	line "<PLAYER>!"

	para "Avec cette Mega"
	line "Canne, tu vas"
	cont "vider les océans"
	cont "de tous les"
	cont "#mon."

	para "Pêche, pêche,"
	line "et pêche encore!"
	done
