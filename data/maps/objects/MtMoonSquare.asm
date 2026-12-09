MtMoonSquareObject:
	db $2c ; border block

	db 1 ; warps
	warp 16, 5, 3, ROUTE_4

	db 2 ; signs
	sign 14,  6, 4 ; MtMoonSquareSign_Panel
	sign  9, 11, 5 ; MtMoonSquareSign_Photo

	db 3 ; objects
	object SPRITE_CLEFAIRY,  6,  8, WALK, 0,    1
	object SPRITE_CLEFAIRY,  8,  8, WALK, 0,    2
	object SPRITE_BALL,     24,  5, STAY, NONE, 3, SOUL_STONE

	; warp-to
	warp_to 16, 5, MT_MOON_SQUARE_WIDTH
