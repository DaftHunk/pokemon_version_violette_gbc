VermilionCityObject:
	db $43 ; border block

	db 9 ; warps
	warp 11,  3, 0, VERMILION_POKECENTER
	warp  9, 13, 0, VERMILION_FAN_CLUB
	warp 23, 13, 0, VERMILION_MART
	warp 12, 19, 0, VERMILION_GYM
	warp 23, 19, 0, VERMILION_PIDGEY_HOUSE
	warp 18, 31, 0, VERMILION_DOCK
	warp 19, 31, 0, VERMILION_DOCK
	warp 15, 13, 0, VERMILION_TRADE_HOUSE
	warp  7,  3, 0, VERMILION_FISHER_HOUSE

	db 8 ; signs
	sign 33, 13,  9 ; VermilionCityText_PoliceAlert
	sign 24, 13, 10 ; MartSignText
	sign 12,  3, 11 ; PokeCenterSignText
	sign 10, 13, 12 ; VermilionCityText_FanClub
	sign  7, 19, 13 ; VermilionCityText_Gym
	sign 29, 17, 14 ; VermilionCityText_Docks
	sign 27,  3, 15 ; VermilionCityText_Town	;joenote - reassigning to text pointer position 14
	sign  8,  3, 16 ; VermilionCityText_Fisher

	db 8 ; objects
	object SPRITE_JENNY,    19, 15, STAY, DOWN, 1 ; Jenny
	object SPRITE_WORKER,   14,  6, STAY, NONE, 2 ; person
	object SPRITE_SAILOR,   19, 30, STAY, UP,   3 ; person
	object SPRITE_WORKER,   30,  7, STAY, NONE, 4 ; person
	object SPRITE_MACHOP,   29,  9, WALK, 1,    5 ; person
	object SPRITE_SAILOR,   25, 27, WALK, 2,    6 ; person
	object SPRITE_SQUIRTLE, 19, 16, STAY, NONE, 7
	object SPRITE_BALL,     36, 22, STAY, NONE, 8, HP_UP

	; warp-to
	warp_to 11,  3, VERMILION_CITY_WIDTH ; VERMILION_POKECENTER
	warp_to  9, 13, VERMILION_CITY_WIDTH ; VERMILION_FAN_CLUB
	warp_to 23, 13, VERMILION_CITY_WIDTH ; VERMILION_MART
	warp_to 12, 19, VERMILION_CITY_WIDTH ; VERMILION_GYM
	warp_to 23, 19, VERMILION_CITY_WIDTH ; VERMILION_PIDGEY_HOUSE
	warp_to 18, 31, VERMILION_CITY_WIDTH ; VERMILION_DOCK
	warp_to 19, 31, VERMILION_CITY_WIDTH ; VERMILION_DOCK
	warp_to 15, 13, VERMILION_CITY_WIDTH ; VERMILION_TRADE_HOUSE
	warp_to  7,  3, VERMILION_CITY_WIDTH ; VERMILION_FISHER_HOUSE
