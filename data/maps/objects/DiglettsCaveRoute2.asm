DiglettsCaveRoute2Object:
	db $03 ; border block

	db 3 ; warps
	warp 2, 7, 0, -1
	warp 3, 7, 0, -1
	warp 4, 4, 0, DIGLETTS_CAVE

	db 0 ; signs

	db 1 ; objects
	object SPRITE_FISHER_MASTER, 3, 3, STAY, NONE, 1 ; person

	; warp-to
	warp_to 2, 7, DIGLETTS_CAVE_ROUTE_2_WIDTH
	warp_to 3, 7, DIGLETTS_CAVE_ROUTE_2_WIDTH
	warp_to 4, 4, DIGLETTS_CAVE_ROUTE_2_WIDTH ; DIGLETTS_CAVE
