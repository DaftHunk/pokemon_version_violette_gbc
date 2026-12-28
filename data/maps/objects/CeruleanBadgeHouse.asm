CeruleanBadgeHouseObject:
	db $c ; border block

	db 3 ; warps
	warp  3,  0, 9, -1
	warp  2,  7, 8, -1
	warp  3,  7, 8, -1

	db 3 ; signs
	sign  1,  1,  3 ; CeruleanBadgeHouseSign_CurrentCap
	sign  0,  1,  4 ; CeruleanBadgeHouseText_Magazines
	sign  7,  1,  4 ; CeruleanBadgeHouseText_Magazines

	db 2 ; objects
	object SPRITE_FAT_BALD_GUY,  6,  4, STAY, DOWN, 1 ; CeruleanBadgeHouseMainText
	object SPRITE_CLIPBOARD,     5,  0, STAY, NONE, 2 ; CeruleanBadgeHouseText_LevelCap
	

	; warp-to
	warp_to  3,  0, CERULEAN_BADGE_HOUSE_WIDTH
	warp_to  2,  7, CERULEAN_BADGE_HOUSE_WIDTH
	warp_to  3,  7, CERULEAN_BADGE_HOUSE_WIDTH
