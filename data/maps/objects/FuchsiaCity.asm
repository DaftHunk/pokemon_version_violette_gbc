FuchsiaCityObject:
	db $f ; border block

	db 9 ; warps
	warp  5, 13, 0, FUCHSIA_MART
	warp 11, 27, 0, FUCHSIA_BILLS_GRANDPAS_HOUSE
	warp 19, 27, 0, FUCHSIA_POKECENTER
	warp 29, 29, 0, FUCHSIA_WARDENS_HOUSE
	warp 18,  3, 0, SAFARI_ZONE_GATE
	warp  5, 27, 0, FUCHSIA_GYM
	warp 22, 13, 0, FUCHSIA_MEETING_ROOM
	warp 33, 29, 1, FUCHSIA_FISHER_HOUSE
	warp 33, 26, 0, FUCHSIA_FISHER_HOUSE

	db 15 ; signs
	sign 20, 19, 11 ; FuchsiaCityText_Town
	sign 21, 13, 12 ; FuchsiaCityText_Museum
	sign 17,  3, 13 ; FuchsiaCityText_Safari
	sign  6, 13, 14 ; MartSignText
	sign 20, 27, 15 ; PokeCenterSignText
	sign 28, 31, 16 ; FuchsiaCityText_Warden
	sign 21, 16, 17 ; FuchsiaCityText_Zoo
	sign  5, 29, 18 ; FuchsiaCityText_Gym
	sign 33,  7, 19 ; FuchsiaCityText_DisplayChansey
	sign 27,  7, 20 ; FuchsiaCityText_DisplayVoltorb
	sign 13,  7, 21 ; FuchsiaCityText_DisplayKangaskhan
	sign 31, 13, 22 ; FuchsiaCityText_DisplaySlowpoke
	sign 13, 15, 23 ; FuchsiaCityText_DisplayLapras
	sign  7,  7, 24 ; FuchsiaCityText_DisplayFossile
	sign 32, 31, 25 ; FuchsiaCityText_Fisher

	db 10 ; objects
	object SPRITE_YOUNGSTER,  10, 12, WALK, 2, 1 ; person
	object SPRITE_WORKER,     28, 17, WALK, 2, 2 ; person
	object SPRITE_FAT_GUY,    30, 14, STAY, DOWN, 3 ; Nico
	object SPRITE_YOUNGSTER,  24,  8, STAY, UP, 4 ; person
	object SPRITE_CHANSEY,    31,  5, WALK, 0, 5 ; person
	object SPRITE_BALL,       25,  6, STAY, NONE, 6 ; person
	object SPRITE_KANGASKHAN, 12,  6, WALK, 2, 7 ; person
	object SPRITE_SLOWPOKE,   30, 12, WALK, 2, 8 ; person
	object SPRITE_LAPRAS,      8, 17, WALK, 0, 9 ; person
	object SPRITE_OMANYTE,     6,  5, STAY, NONE, 10 ; person

	; warp-to
	warp_to 5, 13, FUCHSIA_CITY_WIDTH ; FUCHSIA_MART
	warp_to 11, 27, FUCHSIA_CITY_WIDTH ; FUCHSIA_BILLS_GRANDPAS_HOUSE
	warp_to 19, 27, FUCHSIA_CITY_WIDTH ; FUCHSIA_POKECENTER
	warp_to 29, 29, FUCHSIA_CITY_WIDTH ; FUCHSIA_WARDENS_HOUSE
	warp_to 18, 3, FUCHSIA_CITY_WIDTH ; SAFARI_ZONE_GATE
	warp_to 5, 27, FUCHSIA_CITY_WIDTH ; FUCHSIA_GYM
	warp_to 22, 13, FUCHSIA_CITY_WIDTH ; FUCHSIA_MEETING_ROOM
	warp_to 33, 29, FUCHSIA_CITY_WIDTH ; FUCHSIA_FISHER_HOUSE
	warp_to 33, 26, FUCHSIA_CITY_WIDTH ; FUCHSIA_FISHER_HOUSE
