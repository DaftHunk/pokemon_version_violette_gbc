PewterCityObject:
	db $f ; border block

	db 8 ; warps
	warp 14, 7, 1, PEWTER_MUSEUM_1F
	warp 20,  5, 2, PEWTER_MUSEUM_1F
	warp 16, 17, 0, PEWTER_GYM
	warp 29, 13, 0, PEWTER_NIDORAN_HOUSE
	warp 23, 17, 0, PEWTER_MART
	warp 7, 29, 0, PEWTER_SPEECH_HOUSE
	warp 13, 25, 0, PEWTER_POKECENTER
	warp 13, 7, 0, PEWTER_MUSEUM_1F

	db 7 ; signs
	sign 17, 31, 6 ; PewterCityText6
	sign 34, 16, 7 ; PewterCityText7
	sign 24, 17, 8 ; MartSignText
	sign 14, 25, 9 ; PokeCenterSignText
	sign 16, 10, 10 ; PewterCityText10
	sign 11, 17, 11 ; PewterCityText11
	sign 17, 23, 12 ; PewterCityText12

	db 5 ; objects
	object SPRITE_COOL_TRAINER_F, 8, 15, STAY, NONE, 1 ; person
	object SPRITE_COOL_TRAINER_M, 17, 25, STAY, NONE, 2 ; person
	object SPRITE_BLACK_HAIR_BOY, 27, 17, STAY, NONE, 3 ; person
	object SPRITE_BLACK_HAIR_BOY, 26, 25, WALK, 2, 4 ; person
	object SPRITE_YOUNGSTER, 35, 16, STAY, DOWN, 5 ; person

	; warp-to
	warp_to 14, 7, PEWTER_CITY_WIDTH ; PEWTER_MUSEUM_1F
	warp_to 20,  5, PEWTER_CITY_WIDTH ; PEWTER_MUSEUM_1F
	warp_to 16, 17, PEWTER_CITY_WIDTH ; PEWTER_GYM
	warp_to 29, 13, PEWTER_CITY_WIDTH ; PEWTER_NIDORAN_HOUSE
	warp_to 23, 17, PEWTER_CITY_WIDTH ; PEWTER_MART
	warp_to 7, 29, PEWTER_CITY_WIDTH ; PEWTER_SPEECH_HOUSE
	warp_to 13, 25, PEWTER_CITY_WIDTH ; PEWTER_POKECENTER
	warp_to 13, 7, PEWTER_CITY_WIDTH ; PEWTER_MUSEUM_1F
