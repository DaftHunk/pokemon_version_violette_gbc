SaffronPidgeyHouse_h:
	db HOUSE ; tileset
	db SAFFRON_PIDGEY_HOUSE_HEIGHT, SAFFRON_PIDGEY_HOUSE_WIDTH ; dimensions (y, x)
	dw SaffronPidgeyHouseBlocks, SaffronPidgeyHouseTextPointers, SaffronPidgeyHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw SaffronPidgeyHouseObject ; objects
