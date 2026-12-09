ViridianNicknameHouseObject:
	db $a ; border block

	db 2 ; warps
	warp 2, 7, 3, -1
	warp 3, 7, 3, -1

	db 1 ; signs
	sign 6,  0, 5 ; ViridianNicknameHouseSign_Photo

	db 4 ; objects
	object SPRITE_BALDING_GUY, 5, 3, STAY, NONE, 1 ; person
	object SPRITE_LITTLE_GIRL, 1, 4, WALK, 1, 2 ; person
	object SPRITE_SPEAROW, 5, 5, WALK, 2, 3 ; person
	object SPRITE_CLIPBOARD,  4,  3, STAY, NONE, 4 ; person
	
	; warp-to
	warp_to 2, 7, VIRIDIAN_NICKNAME_HOUSE_WIDTH
	warp_to 3, 7, VIRIDIAN_NICKNAME_HOUSE_WIDTH
