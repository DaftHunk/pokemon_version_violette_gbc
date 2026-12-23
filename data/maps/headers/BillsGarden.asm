BillsGarden_h:
	db OVERWORLD ; tileset
	db BILLS_GARDEN_HEIGHT, BILLS_GARDEN_WIDTH ; dimensions (y, x)
	dw BillsGardenBlocks, BillsGardenTextPointers, BillsGardenScript ; blocks, texts, scripts
	db SOUTH ; connections
	SOUTH_MAP_CONNECTION BILLS_GARDEN, CERULEAN_CAPE, 0, 1, CeruleanCapeBlocks
	dw BillsGardenObject ; objects
