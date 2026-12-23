CeruleanCape_h:
	db OVERWORLD ; tileset
	db CERULEAN_CAPE_HEIGHT, CERULEAN_CAPE_WIDTH ; dimensions (y, x)
	dw CeruleanCapeBlocks, CeruleanCapeTextPointers, CeruleanCapeScript ; blocks, texts, scripts
	db NORTH | WEST ; connections
	NORTH_MAP_CONNECTION CERULEAN_CAPE, BILLS_GARDEN, 1, 0, BillsGardenBlocks
	WEST_MAP_CONNECTION CERULEAN_CAPE, ROUTE_25, 0, 0, Route25Blocks
	dw CeruleanCapeObject ; objects
