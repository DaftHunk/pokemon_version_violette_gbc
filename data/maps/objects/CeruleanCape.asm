CeruleanCapeObject:
	db $2c ; border block

	db 1 ; warps
	warp 11,  3, 0, BILLS_HOUSE

	db 2 ; signs
	sign  9,  3, 5
	sign  9, 19, 6

	db 4 ; objects
	object SPRITE_LASS,  5,  4, STAY, DOWN, 1, OPP_LASS, 9
	object SPRITE_COOL_TRAINER_F,  6, 19, STAY, DOWN, 2
	object SPRITE_COOL_TRAINER_M,  7, 19, STAY, DOWN, 3
	object SPRITE_BALL,  4, 30, STAY, NONE, 4, SOUL_STONE

	; warp-to
	warp_to 11,  3, CERULEAN_CAPE_WIDTH ; BILLS_HOUSE
