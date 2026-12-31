CeladonMansionRoofHouseObject:
	db $a ; border block

	db 2 ; warps
	warp 2, 7, 2, CELADON_MANSION_ROOF
	warp 3, 7, 2, CELADON_MANSION_ROOF

	db 1 ; signs
	sign 6,  0, 3 ; CeladonMansionRoofHouseSign_Photo

	db 2 ; objects
	object SPRITE_WORKER, 2, 2, STAY, DOWN, 1 ; person
	object SPRITE_POKEBALL,  4,  3, STAY, NONE, 2 ; person

	; warp-to
	warp_to 2, 7, CELADON_MANSION_ROOF_HOUSE_WIDTH ; CELADON_MANSION_ROOF
	warp_to 3, 7, CELADON_MANSION_ROOF_HOUSE_WIDTH ; CELADON_MANSION_ROOF
