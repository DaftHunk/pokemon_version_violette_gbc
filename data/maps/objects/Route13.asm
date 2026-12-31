Route13Object:
	db $43 ; border block

	db 0 ; warps

	db 3 ; signs
	sign 15, 13, 11 ; Route13Text11
	sign 33, 5, 12 ; Route13Text12
	sign 31, 11, 13 ; Route13Text13

	db 10 ; objects
	object SPRITE_BIRD_KEEPER,    49, 10, STAY, RIGHT, 1, OPP_BIRD_KEEPER,   1
	object SPRITE_COOL_TRAINER_F, 48, 10, STAY, DOWN,  2, OPP_COOLTRAINER_F, 5
	object SPRITE_COOL_TRAINER_F, 27,  9, STAY, DOWN,  3, OPP_COOLTRAINER_F, 6
	object SPRITE_COOL_TRAINER_F, 23, 10, STAY, LEFT,  4, OPP_COOLTRAINER_F, 7
	object SPRITE_COOL_TRAINER_F, 50,  5, STAY, DOWN,  5, OPP_COOLTRAINER_F, 8
	object SPRITE_BIRD_KEEPER,    12,  4, STAY, RIGHT, 6, OPP_BIRD_KEEPER,   2
	object SPRITE_FOULARD_WOMAN,  33,  6, STAY, DOWN,  7, OPP_BEAUTY,        7
	object SPRITE_FOULARD_WOMAN,  32,  6, STAY, DOWN,  8, OPP_BEAUTY,        8
	object SPRITE_BIKER,          10,  7, STAY, UP,    9, OPP_BIKER,         1
	object SPRITE_BIRD_KEEPER,     7, 13, STAY, UP,   10, OPP_BIRD_KEEPER,   3
