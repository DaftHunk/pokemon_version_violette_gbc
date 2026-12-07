LavenderCuboneHouse_h:
	db HOUSE ; tileset
	db LAVENDER_CUBONE_HOUSE_HEIGHT, LAVENDER_CUBONE_HOUSE_WIDTH ; dimensions (y, x)
	dw LavenderCuboneHouseBlocks, LavenderCuboneHouseTextPointers, LavenderCuboneHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw LavenderCuboneHouseObject ; objects
