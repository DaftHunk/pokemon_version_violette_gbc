CinnabarLabTradeRoom_h:
	db LAB ; tileset
	db CINNABAR_LAB_TRADE_ROOM_HEIGHT, CINNABAR_LAB_TRADE_ROOM_WIDTH ; dimensions (y, x)
	dw CinnabarLabTradeRoomBlocks, CinnabarLabTradeRoomTextPointers, CinnabarLabTradeRoomScript ; blocks, texts, scripts
	db 0 ; connections
	dw CinnabarLabTradeRoomObject ; objects
