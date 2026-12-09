CinnabarLabMetronomeRoomObject:
	db $17 ; border block

	db 2 ; warps
	warp 2, 7, 3, CINNABAR_LAB
	warp 3, 7, 3, CINNABAR_LAB

	db 7 ; signs
	sign 0, 4, 3 ; CinnabarLabMetronomeRoomText3
	sign 1, 4, 4 ; CinnabarLabMetronomeRoomText4
	sign 0, 1, 5 ; CinnabarLabMetronomeRoomText5
	sign 1, 1, 5 ; CinnabarLabMetronomeRoomText5
	sign 2, 1, 5 ; CinnabarLabMetronomeRoomText5
	sign 3, 1, 5 ; CinnabarLabMetronomeRoomText5
	sign 4, 1, 5 ; CinnabarLabMetronomeRoomText5

	db 2 ; objects
	object SPRITE_OAK_AIDE, 7, 2, STAY, DOWN, 1 ; person
	object SPRITE_OAK_AIDE, 2, 3, WALK, 2, 2 ; person

	; warp-to
	warp_to 2, 7, CINNABAR_LAB_METRONOME_ROOM_WIDTH ; CINNABAR_LAB
	warp_to 3, 7, CINNABAR_LAB_METRONOME_ROOM_WIDTH ; CINNABAR_LAB
