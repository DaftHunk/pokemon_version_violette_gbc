Route24Object:
	db $2c ; border block

	db 0 ; warps

	db 0 ; signs

	db 10 ; objects
	object SPRITE_BLACK_HAIR_BOY_1, 11, 15, STAY, LEFT,  1, OPP_ROCKET, 6
	object SPRITE_BLACK_HAIR_BOY_1,  5, 20, STAY, UP,    2, OPP_COOLTRAINER_M, 1
	object SPRITE_BLACK_HAIR_BOY_1, 11, 19, STAY, LEFT,  3, OPP_COOLTRAINER_M, 2
	object SPRITE_LASS,             10, 22, STAY, RIGHT, 4, OPP_COOLTRAINER_F, 1
	object SPRITE_BUG_CATCHER,      11, 25, STAY, LEFT,  5, OPP_COOLTRAINER_M, 3
	object SPRITE_LASS,             10, 28, STAY, RIGHT, 6, OPP_COOLTRAINER_F, 2
	object SPRITE_BUG_CATCHER,      11, 31, STAY, LEFT,  7, OPP_COOLTRAINER_M, 4
	object SPRITE_BALL,             10,  5, STAY, NONE,  8, TM45_THUNDER_WAVE
	object SPRITE_BLACK_HAIR_BOY_1,  6,  4, STAY, DOWN,  9  ; Damien
	object SPRITE_CHARMANDER,        7,  4, STAY, DOWN,  10 ; Damien's Charmander
