FuchsiaMeetingRoomObject:
	db $17 ; border block

	db 2 ; warps
	warp 4, 7, 6, -1
	warp 5, 7, 6, -1

	db 0 ; signs

	db 3 ; objects
	object SPRITE_WHITE_PLAYER,  6,  2, WALK, 0,    1 ; person
	object SPRITE_WHITE_PLAYER,  0,  3, STAY, DOWN, 2 ; person
	object SPRITE_WHITE_PLAYER, 11,  4, STAY, NONE, 3 ; person

	; warp-to
	warp_to 4, 7, FUCHSIA_MEETING_ROOM_WIDTH
	warp_to 5, 7, FUCHSIA_MEETING_ROOM_WIDTH
