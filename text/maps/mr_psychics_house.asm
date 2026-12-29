_HM07PreReceiveText::
	text "...Chut! Pas un"
	line "mot!"

	para "Tu veux ça?"
	prompt

_ReceivedHM07Text::
	text "<PLAYER> obtient:"
	line "@"
	text_ram wStringBuffer
	text "!@"
	text_end

_HM07ExplanationText::
	text "CS07: Téléport!"

	para "Cette capacité"
	line "permet de revenir"
	cont "au dernier Centre"
	cont "#mon visité!"

	para "Dis adieu aux"
	line "Cordes Sortie!"
	done

