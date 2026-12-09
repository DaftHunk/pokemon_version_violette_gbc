_CinnabarLabFossilRoomText_75dc6::
	text "Salut!"

	para "Je suis un"
	line "scientifique très"
	cont "sérieux!"

	para "J'étudie les"
	line "fossiles anciens"
	cont "de #mon!"

	para "Toi! Là!"
	line "T'aurais pas un"
	cont "fossile pour moi?"
	prompt

_CinnabarLabFossilRoomText_75dcb::
	text "Non? C'est bien"
	line "dommage!"
	done

_CinnabarLabFossilRoomText_75dd0::
	text "Ça va prendre du"
	line "temps!"

	para "Va te promener"
	line "pendant que je"
	cont "bosse!"
	done

_CinnabarLabFossilRoomText_75dd5::
	text "Ben alors! Où"
	line "étais-tu passé?"

	para "Ton fossile est"
	line "VIVANT!"

	para "Il ressemble à un"
	line "@"
	text_ram wStringBuffer
	text "!"
	prompt

_CinnabarLabFossilRoomText_610ae::
	text "Oh! C'est un"
	line "@"
	text_ram wcd6d
	text "!"

	para "C'est un fossile"
	line "de @"
	text_ram wStringBuffer
	text ","
	cont "un #mon qui a"
	cont "disparu!"

	para "Ma machine à"
	line "réanimer va faire"
	cont "revivre cet"
	cont "ancien #mon!"
	done

_CinnabarLabFossilRoomText_610b3::
	text "Tu te grouilles,"
	line "file-moi ça!"

	para "<PLAYER> donne:"
	line "@"
	text_ram wcd6d
	text "!"
	prompt

_CinnabarLabFossilRoomText_610b8::
	text "Ça va prendre un"
	line "peu de temps!"

	para "Traîne pas dans"
	line "mes pattes, va"
	cont "faire un tour!"
	done

_CinnabarLabFossilRoomText_610bd::
	text "Argayahhaha!"
	line "Tu reviendras!"
	done

;joenote - text for cloning guy
_CinnabarLabFossilRoomText_Clone0::
	text "Une analyse du"
	line "carré de Punnett"
	cont "pour 200¥, ça"
	cont "t'intéresse?"
	done
	
_CinnabarLabFossilRoomText_Clone1::
	text "Séquence du gene:"
	line "@"
;	TX_NUM hDexRatingNumMonsOwned, 1, 3
;	text " #mon owned"
	TX_NUM wBuffer, 1, 2
	text " @"
	TX_NUM wBuffer+1, 1, 2
	text " @"
	TX_NUM wBuffer+2, 1, 2
	text " @"
	TX_NUM wBuffer+3, 1, 2
	text " Okay?" 
	done

_CinnabarLabFossilRoomText_Clone2::
	text "C'est 10000¥ pour"
	line "cloner ces gènes."
	cont "Toujours"
	cont "intéressé?"
	done

_CinnabarLabFossilRoomText_Clone3::
	text "Reviens plus tard"
	line "pendant que nous"
	cont "travaillons sur"
	cont "la gestation."
	done

_CinnabarLabFossilRoomText_Clone4::
	text "Ton tout nouveau"
	line "#mon est prêt!"
	prompt

_CinnabarLabFossilRoomText_MachineUsed::
	text "Nos machines sont"
	line "déjà en cours"
	cont "d'opération."
	done

_CinnabarLabFossilRoomText_Bye::
	text "A plus tard."
	done

_CinnabarLabFossilRoomText_NoMoney::
	text "Tu n'as pas assez"
	line "d'argent."
	done	

_CinnabarLabFossilRoomText_Party::
	text "Tu es intéressé"
	line "par le clonage?"

	para "Reviens quand ton"
	line "équipe contiendra"
	cont "2 à 5 #mon."
	done	

_CinnabarLabFossilRoomText_Legend::
	text "Nos ordinateurs"
	line "ne peuvent"
	cont "analyser ton"
	cont "premier #mon."
	
	para "C'est au-delà de"
	line "leurs capacités."
	done	

_CinnabarLabFossilRoomText_Book0::
	text "Le lire?"
	done
	
_CinnabarLabFossilRoomText_Book1A::
	text "Clones modifiés"
	prompt
_CinnabarLabFossilRoomText_Book1B::
	text "Créé un clone du"
	line "premier #mon"
	cont "avec l'ADN du"
	cont "second #mon."

	para "Une analyse du"
	line "carré de Punnet"
	cont "sur chaque gène"
	cont "et permet de"
	cont "prédire et"
	cont "d'approuver la"
	cont "séquence avant"
	cont "la gestation."
	done
 
_CinnabarLabFossilRoomText_Book2A::
	text "Gènes #mon"
	prompt
_CinnabarLabFossilRoomText_Book2B::
	text "Tous les #mon"
	line "ont des Valeurs"
	cont "Determinées qui"
	cont "agissent comme"
	cont "des gènes."

	para "Tous les #mon"
	line "ont 2 gènes:"
	cont "A et B."
	cont "Chaque gène a 2"
	cont "allèles: Hi / Lo."
	cont "Cela forme une"
	cont "séquence de gène"
	cont "des #mon."

	para "Les séquences de"
	line "gène sont dans"
	cont "cet ordre:"

	para "Gène-A Hi allèle,"
	line "Gène-A Lo allèle,"
	cont "Gène-B Hi allèle,"
	cont "Gène-B Lo allèle."

	para "Ils affectent"
	line "respectivement:" 
	cont "Attaque, Défense,"
	cont "Vitesse et"
	cont "Spécial."
	done

_CinnabarLabFossilRoomText_Book3A::
	text "Mêler ADN #mon"
	prompt
_CinnabarLabFossilRoomText_Book3B::
	text "Le carré de Pun-"
	line "net mêle 2 gènes"
	cont "A et 2 gènes B."

	para "Les allèles Hi"
	line "sont toujours av-"
	cont "ant une allèle Lo"
	cont "dans un quadrant."
	cont "2 allèles Hi ou 2"
	cont "allèles Lo dans" 
	cont "un quadrant ont"
	cont "1 chance sur 2"
	cont "de changer de"
	cont "position."

	para "Ainsi vous pouvez"
	line "prédire tous les"
	cont "résultats possi-"
	cont "les de combiner"
	cont "les gènes."
	done