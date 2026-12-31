Route12FisherHouseObject:
	db $c ; border block

	db 2 ; warps
	warp 2, 7, 3, -1
	warp 3, 7, 3, -1

	db 0 ; signs

	db 1 ; objects
	object SPRITE_FISHER_MASTER,  6,  4, STAY, DOWN, 1 ; person

	; warp-to
	warp_to 2, 7, ROUTE_12_FISHER_HOUSE_WIDTH
	warp_to 3, 7, ROUTE_12_FISHER_HOUSE_WIDTH
