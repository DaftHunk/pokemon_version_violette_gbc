FuchsiaFisherHouseObject:
	db $c ; border block

	db 3 ; warps
	warp 2, 0, 8, -1
	warp 2, 7, 7, -1
	warp 3, 7, 7, -1

	db 0 ; signs

	db 1 ; objects
	object SPRITE_FISHER_MASTER, 5, 3, STAY, RIGHT, 1 ; person

	; warp-to
	warp_to 2, 0, FUCHSIA_FISHER_HOUSE_WIDTH
	warp_to 2, 7, FUCHSIA_FISHER_HOUSE_WIDTH
	warp_to 3, 7, FUCHSIA_FISHER_HOUSE_WIDTH
