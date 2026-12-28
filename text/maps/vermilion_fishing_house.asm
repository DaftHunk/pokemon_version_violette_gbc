_VermilionFisherHouseText_Greeting::
	text "Je suis le..."
	line "Maître Pêcheur!"

	para "La pêche...moi..."
	line "J'adore ça!"

	para "Et toi, p'tite"
	line "tête?"
	done

_VermilionFisherHouseText_Agreed::
	text "Terrib'! Toi,"
	line "j't'aime bien!"

	para "Prends ça et..."
	line "Pêche! Pêche!"
	prompt

_VermilionFisherHouseText_ReceivedRod::
	text "<PLAYER> reçoit"
	line "@"
	text_ram wStringBuffer
	text "!@"
	text_end

_VermilionFisherHouseText_Received::
;joenote - add hotkey info
	text "Appuie sur SELECT"
	line "pour l'utiliser"
	cont "rapidement."

	para "Pêcher, c'est la"
	line "vie! Et la vie,"
	cont "c'est la pêche!"

	para "Du ruisseau"
	line "jusqu'aux océans,"
	cont "pêche, pêche et"
	cont "pêche encore!"
	done

_VermilionFisherHouseText_Refused::
	text "Oh...ben..."
	line "C'est dommage..."
	done

_VermilionFisherHouseText_After::
	text "B'jour à toi,"
	line "<PLAYER>!"

	para "Ça mord?"
	line "Hein? Hein?"
	done
