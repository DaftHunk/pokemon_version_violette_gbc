CinnabarLabMetronomeRoom_h:
	db LAB ; tileset
	db CINNABAR_LAB_METRONOME_ROOM_HEIGHT, CINNABAR_LAB_METRONOME_ROOM_WIDTH ; dimensions (y, x)
	dw CinnabarLabMetronomeRoomBlocks, CinnabarLabMetronomeRoomTextPointers, CinnabarLabMetronomeRoomScript ; blocks, texts, scripts
	db 0 ; connections
	dw CinnabarLabMetronomeRoomObject ; objects
