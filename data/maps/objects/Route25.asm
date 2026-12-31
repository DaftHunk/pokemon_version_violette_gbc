Route25Object:
	db $2c ; border block

	db 0 ; warps

	db 0 ; signs

	db 9 ; objects
	object SPRITE_YOUNGSTER,        14,  2, STAY, DOWN,  1, OPP_YOUNGSTER, 4
	object SPRITE_YOUNGSTER,        18,  5, STAY, UP,    2, OPP_YOUNGSTER, 5
	object SPRITE_JR_TRAINER_M,     24,  4, STAY, DOWN,  3, OPP_JR_TRAINER_M, 3
	object SPRITE_LASS,             18,  8, STAY, RIGHT, 4, OPP_LASS, 8
	object SPRITE_YOUNGSTER,        29,  2, STAY, DOWN,  5, OPP_YOUNGSTER, 6
	object SPRITE_HIKER,             8,  4, STAY, RIGHT, 6, OPP_HIKER, 2
	object SPRITE_HIKER,            23,  9, STAY, UP,    7, OPP_HIKER, 3
	object SPRITE_HIKER,            13,  7, STAY, RIGHT, 8, OPP_HIKER, 4
	object SPRITE_BALL,             22,  2, STAY, NONE,  9, TM19_SEISMIC_TOSS

	; warp-to
