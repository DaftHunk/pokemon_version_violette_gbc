Route12Object:
	db $43 ; border block

	db 4 ; warps
	warp 10, 15, 0, ROUTE_12_GATE_1F
	warp 11, 15, 1, ROUTE_12_GATE_1F
	warp 10, 21, 2, ROUTE_12_GATE_1F
	warp  9, 77, 0, ROUTE_12_FISHER_HOUSE

	db 3 ; signs
	sign 13, 13, 11 ; Route12Sign_Route12
	sign 11, 63, 12 ; Route12Sign_FishArea
	sign 10, 77, 13 ; Route12Sign_Fisher

	db 10 ; objects
	object SPRITE_SNORLAX,          10, 62, STAY, DOWN,  1 ; person
	object SPRITE_FISHER,           14, 31, STAY, LEFT,  2, OPP_FISHER, 3
	object SPRITE_FISHER,            5, 39, STAY, UP,    3, OPP_FISHER, 4
	object SPRITE_COOL_TRAINER_M,   11, 92, STAY, LEFT,  4, OPP_COOLTRAINER_M, 4
	object SPRITE_BLACK_HAIR_BOY,   14, 76, STAY, UP,    5, OPP_ROCKER, 2
	object SPRITE_FISHER,           12, 40, STAY, LEFT,  6, OPP_FISHER, 5
	object SPRITE_FISHER,            9, 52, STAY, RIGHT, 7, OPP_FISHER, 6
	object SPRITE_FISHER,            6, 87, STAY, DOWN,  8, OPP_FISHER, 7
	object SPRITE_BALL,             14, 35, STAY, NONE,  9, TM16_PAY_DAY
	object SPRITE_BALL,              5, 89, STAY, NONE, 10, IRON

	; warp-to
	warp_to 10, 15, ROUTE_12_WIDTH ; ROUTE_12_GATE_1F
	warp_to 11, 15, ROUTE_12_WIDTH ; ROUTE_12_GATE_1F
	warp_to 10, 21, ROUTE_12_WIDTH ; ROUTE_12_GATE_1F
	warp_to  9, 77, ROUTE_12_WIDTH ; ROUTE_12_FISHER_HOUSE
