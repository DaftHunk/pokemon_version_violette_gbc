Route17Object:
	db $43 ; border block

	db 0 ; warps

	db 7 ; signs
	sign 9, 51, 11 ; Route17Text11
	sign 9, 63, 12 ; Route17Text12
	sign 9, 75, 13 ; Route17Text13
	sign  9, 97, 14 ; Route17Text14
	sign  9, 109, 15 ; Route17Text15
	sign 9, 141, 16 ; Route17Text16
;joenote - get the other side of the sign from route 16
	sign 5, -1 , 17 ; Route17Text17 which is a repeat of Route16Text9

	db 10 ; objects
	object SPRITE_CUE_BALL, 12,  19, STAY, LEFT,  1, OPP_CUE_BALL,  4
	object SPRITE_CUE_BALL, 11,  16, STAY, RIGHT, 2, OPP_CUE_BALL,  5
	object SPRITE_BIKER,     4,  18, STAY, UP,    3, OPP_BIKER,    11
	object SPRITE_BIKER,     7,  32, STAY, LEFT,  4, OPP_BIKER,    12
	object SPRITE_BIKER,    14,  34, STAY, RIGHT, 5, OPP_BIKER,    13
	object SPRITE_CUE_BALL, 17,  58, STAY, LEFT,  6, OPP_CUE_BALL,  6
	object SPRITE_CUE_BALL,  2,  68, STAY, RIGHT, 7, OPP_CUE_BALL,  7
	object SPRITE_CUE_BALL, 14,  87, STAY, RIGHT, 8, OPP_CUE_BALL,  8
	object SPRITE_BIKER,     5,  98, STAY, LEFT,  9, OPP_BIKER,    14
	object SPRITE_BIKER,    10, 120, STAY, DOWN, 10, OPP_BIKER,    15
