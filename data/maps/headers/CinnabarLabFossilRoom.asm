CinnabarLabFossilRoom_h:
	db LAB ; tileset
	db CINNABAR_LAB_FOSSIL_ROOM_HEIGHT, CINNABAR_LAB_FOSSIL_ROOM_WIDTH ; dimensions (y, x)
	dw CinnabarLabFossilRoomBlocks, CinnabarLabFossilRoomTextPointers, CinnabarLabFossilRoomScript ; blocks, texts, scripts
	db 0 ; connections
	dw CinnabarLabFossilRoomObject ; objects
