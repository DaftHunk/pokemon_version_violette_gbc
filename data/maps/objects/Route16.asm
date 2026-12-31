Route16Object:
	db $f ; border block
	
	db 9 ; warps
	warp 17, 12, 0, ROUTE_16_GATE_1F
	warp 17, 13, 1, ROUTE_16_GATE_1F
	warp 24, 12, 2, ROUTE_16_GATE_1F
	warp 24, 13, 3, ROUTE_16_GATE_1F
	warp 17,  6, 4, ROUTE_16_GATE_1F
	warp 17,  7, 5, ROUTE_16_GATE_1F
	warp 24,  6, 6, ROUTE_16_GATE_1F
	warp 24,  7, 7, ROUTE_16_GATE_1F
	warp  7,  7, 0, ROUTE_16_FLY_HOUSE

	db 2 ; signs
	sign 27, 13, 8 ; Route16Text8
	sign  5, 19, 9 ; Route16Text9

	db 7 ; objects
	object SPRITE_BIKER,    17, 14, STAY, LEFT,  1, OPP_BIKER,     8
	object SPRITE_CUE_BALL, 14, 15, STAY, RIGHT, 2, OPP_CUE_BALL,  1
	object SPRITE_CUE_BALL, 11, 14, STAY, UP,    3, OPP_CUE_BALL,  2
	object SPRITE_BIKER,     9, 13, STAY, LEFT,  4, OPP_BIKER,     9
	object SPRITE_CUE_BALL,  6, 12, STAY, RIGHT, 5, OPP_CUE_BALL,  3
	object SPRITE_BIKER,     3, 14, STAY, RIGHT, 6, OPP_BIKER,    10
	object SPRITE_SNORLAX,  26, 12, STAY, DOWN,  7 ; person

	; warp-to
	warp_to 17, 12, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 17, 13, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 24, 12, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 24, 13, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 17,  6, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 17,  7, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 24,  6, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to 24,  7, ROUTE_16_WIDTH ; ROUTE_16_GATE_1F
	warp_to  7,  7, ROUTE_16_WIDTH ; ROUTE_16_FLY_HOUSE
