Route19Object:
;joenote - add a sign and npc for the drink stand
	db $43 ; border block

	db 1 ; warps
	warp 3, 7, 0, ROUTE_19_BEACH_HOUSE

	db 3 ; signs
	sign 11,  9, 12 ; Route19Text11
	sign  5, 11, 13 ; _TXTDrinkStandSign
	sign  4,  7, 14

	db 11 ; objects
	object SPRITE_COOL_TRAINER_M,  8,  7, STAY, RIGHT,  1, OPP_SWIMMER,  1
	object SPRITE_COOL_TRAINER_M, 14,  7, STAY, LEFT,   2, OPP_SWIMMER,  2
	object SPRITE_SWIMMER,        13, 25, STAY, LEFT,   3, OPP_SWIMMER,  3
	object SPRITE_SWIMMER,         4, 27, STAY, RIGHT,  4, OPP_SWIMMER,  4
	object SPRITE_SWIMMER,        16, 31, STAY, UP,     5, OPP_SWIMMER,  5
	object SPRITE_SWIMMER,         9, 11, STAY, DOWN,   6, OPP_SWIMMER,  6
	object SPRITE_SWIMMER_F,       9, 43, STAY, LEFT,   7, OPP_BEAUTY,  11
	object SPRITE_SWIMMER_F,      12, 42, STAY, RIGHT,  8, OPP_BEAUTY,  12
	object SPRITE_SWIMMER,        10, 41, STAY, UP,     9, OPP_SWIMMER,  7
	object SPRITE_SWIMMER_F,      11, 44, STAY, DOWN,  10, OPP_BEAUTY,  13
	object SPRITE_FAT_GUY,         1, 10, STAY, RIGHT, 11 ; person
	
	; warp-to	
	warp_to 3, 7, ROUTE_19_WIDTH
