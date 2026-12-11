CeladonDinerObject:
	db $f ; border block

	db 2 ; warps
	warp 3, 7, 9, -1
	warp 4, 7, 9, -1

	db 2 ; signs
	sign 3,  0, 8 ; CeladonDinerSign_Photo
	sign 6,  1, 9 ; CeladonDinerSign_Growlith

	db 7 ; objects
	object SPRITE_COOK,         8, 5, WALK, 2,     1 ; person
	object SPRITE_MOM_GEISHA,   7, 2, STAY, NONE,  2 ; person
	object SPRITE_FAT_BALD_GUY, 1, 4, STAY, DOWN,  3 ; person
	object SPRITE_FISHER2,      5, 3, STAY, RIGHT, 4 ; person
	object SPRITE_GYM_HELPER,   0, 1, STAY, DOWN,  5 ; person
	object SPRITE_OAK_AIDE,     5, 5, STAY, RIGHT, 6 ;person
	object SPRITE_GROWLITH,     6, 1, STAY, UP,    7
	
	; warp-to
	warp_to 3, 7, CELADON_DINER_WIDTH
	warp_to 4, 7, CELADON_DINER_WIDTH
