Route20Object:
	db $43 ; border block

	db 3 ; warps
	warp 48,  7, 0, SEAFOAM_ISLANDS_1F
	warp 58, 15, 2, SEAFOAM_ISLANDS_1F
	warp 41,  7, 0, LIGHTHOUSE


	db 3 ; signs
	sign 46,  8, 11 ; Route20Text_Sign
	sign 60, 16, 11 ; Route20Text_Sign
	sign 42,  7, 12 ; Route20Text_Lighthouse

	db 10 ; objects
	object SPRITE_SWIMMER,          87, 10, STAY, UP,    1, OPP_SWIMMER,       8
	object SPRITE_SWIMMER_F,        68, 13, STAY, UP,    2, OPP_BEAUTY,       14
	object SPRITE_SWIMMER_F,        46, 17, STAY, UP,    3, OPP_BEAUTY,       15
	object SPRITE_SWIMMER_F,        59,  7, STAY, RIGHT, 4, OPP_COOLTRAINER_F, 13
	object SPRITE_SWIMMER,          38, 15, STAY, DOWN,  5, OPP_SWIMMER,      9
	object SPRITE_SWIMMER,          87, 15, STAY, UP,    6, OPP_SWIMMER,      10
	object SPRITE_BIRD_KEEPER,      79,  8, STAY, UP,    7, OPP_BIRD_KEEPER,  15
	object SPRITE_SWIMMER_F,        25,  9, STAY, UP,    8, OPP_BEAUTY,       16
	object SPRITE_SWIMMER_F,        24, 14, STAY, DOWN,  9, OPP_COOLTRAINER_F, 14
	object SPRITE_SWIMMER_F,        15, 10, STAY, UP,   10, OPP_BEAUTY,       17

	; warp-to
	warp_to 48,  7, ROUTE_20_WIDTH ; SEAFOAM_ISLANDS_1F
	warp_to 58, 15, ROUTE_20_WIDTH ; SEAFOAM_ISLANDS_1F
	warp_to 41,  7, ROUTE_20_WIDTH ; LIGHTHOUSE
