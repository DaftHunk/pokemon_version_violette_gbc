Route9Object:
	db $2c ; border block

	db 0 ; warps

	db 1 ; signs
	sign 25,  9, 13 ; Route9Text11

	db 12 ; objects
	;joenote - added a construction worker to replace the blocking cut shrub
	object SPRITE_JR_TRAINER_F,   13, 12, STAY, LEFT,  1, OPP_JR_TRAINER_F, 3
	object SPRITE_JR_TRAINER_M,   22,  4, STAY, DOWN,  2, OPP_JR_TRAINER_M, 6 ; Albert
	object SPRITE_JR_TRAINER_M,   31,  9, STAY, RIGHT, 3, OPP_JR_TRAINER_M, 7
	object SPRITE_JR_TRAINER_F,   48, 10, STAY, RIGHT, 4, OPP_JR_TRAINER_F, 4
	object SPRITE_HIKER,          16, 17, STAY, LEFT,  5, OPP_HIKER,        5
	object SPRITE_HIKER,          43,  5, STAY, LEFT,  6, OPP_HIKER,        6
	object SPRITE_BUG_CATCHER,    24,  9, STAY, LEFT,  7, OPP_BUG_CATCHER, 12
	object SPRITE_HIKER,          45, 17, STAY, RIGHT, 8, OPP_HIKER,        7
	object SPRITE_BUG_CATCHER,    40, 10, STAY, RIGHT, 9, OPP_BUG_CATCHER, 11
	object SPRITE_BALL,           10, 17, STAY, NONE, 10, TM30_WHIRLWIND
	object SPRITE_WORKER,          5, 10, STAY, NONE, 11  ; non-trainer person
	object SPRITE_SANDSHREW,      23,  4, STAY, DOWN, 12  ; Albert Sandshrew
