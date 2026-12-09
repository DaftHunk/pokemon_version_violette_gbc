VermilionPidgeyHouse_h:
	db HOUSE ; tileset
	db VERMILION_PIDGEY_HOUSE_HEIGHT, VERMILION_PIDGEY_HOUSE_WIDTH ; dimensions (y, x)
	dw VermilionPidgeyHouseBlocks, VermilionPidgeyHouseTextPointers, VermilionPidgeyHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw VermilionPidgeyHouseObject ; objects
