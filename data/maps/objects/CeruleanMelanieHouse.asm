CeruleanMelanieHouseObject:
	db $a ; border block

	db 2 ; warps
	warp 2, 7, 11, -1
	warp 3, 7, 11, -1

	db 1 ; signs
	sign 6,  0, 5 ; CeruleanMelanieHouseSign_Photo

	db 4 ; objects
	object SPRITE_MOM_GEISHA,       3, 1, STAY, DOWN, 1 ; CeruleanMelanieHouseText_Melanie
	object SPRITE_BULBASAUR,        4, 1, STAY, DOWN, 2 ; CeruleanMelanieHouseText_Bulbasaur
	object SPRITE_ODDISH,           1, 4, STAY, NONE, 3 ; CeruleanMelanieHouseText_Oddish
	object SPRITE_PARAS,            5, 3, WALK, 0,    4 ; CeruleanMelanieHouseText_Paras

	; warp-to
	warp_to 2, 7, CERULEAN_MELANIE_HOUSE_WIDTH
	warp_to 3, 7, CERULEAN_MELANIE_HOUSE_WIDTH
