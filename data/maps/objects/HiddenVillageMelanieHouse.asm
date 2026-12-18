HiddenVillageMelanieHouseObject:
	db $a ; border block

	db 2 ; warps
	warp 2, 7, 0, -1
	warp 3, 7, 0, -1

	db 1 ; signs
	sign 6,  0, 5 ; HiddenVillageMelanieHouseSign_Photo

	db 4 ; objects
	object SPRITE_MOM_GEISHA,       3, 1, STAY, DOWN, 1 ; HiddenVillageMelanieHouseText_Melanie
	object SPRITE_STARYU,           4, 1, STAY, DOWN, 2 ; HiddenVillageMelanieHouseText_Staryu
	object SPRITE_ODDISH,           1, 4, STAY, NONE, 3 ; HiddenVillageMelanieHouseText_Oddish
	object SPRITE_PARAS,            5, 3, WALK, 0,    4 ; HiddenVillageMelanieHouseText_Paras

	; warp-to
	warp_to 2, 7, HIDDEN_VILLAGE_MELANIE_HOUSE_WIDTH
	warp_to 3, 7, HIDDEN_VILLAGE_MELANIE_HOUSE_WIDTH
