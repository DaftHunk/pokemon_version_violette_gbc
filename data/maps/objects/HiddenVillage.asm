HiddenVillageObject:
	db $2c ; border block
	
	db 1 ; warps
	warp 51, 4, 0, HIDDEN_VILLAGE_MELANIE_HOUSE

	db 1 ; signs
	sign 51,  9, 4 ; HiddenVillageMelanieHouseSign_Photo

	db 3 ; objects
	object SPRITE_BULBASAUR, 44,  8, STAY, LEFT, 1 ; HiddenVillageText_Bulbasaur
	object SPRITE_BALL,      39,  6, STAY, NONE, 2, RARE_CANDY
	object SPRITE_BALL, 35, 14, STAY, NONE, 3, SOUL_STONE

	; warp-to
	warp_to 51, 4, HIDDEN_VILLAGE_WIDTH ; HIDDEN_VILLAGE_MELANIE_HOUSE
