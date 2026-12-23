Route25_h:
	db OVERWORLD ; tileset
	db ROUTE_25_HEIGHT, ROUTE_25_WIDTH ; dimensions (y, x)
	dw Route25Blocks, Route25TextPointers, Route25Script ; blocks, texts, scripts
	db WEST | EAST ; connections
	WEST_MAP_CONNECTION ROUTE_25, ROUTE_24, 1, 0, Route24Blocks
	EAST_MAP_CONNECTION ROUTE_25, CERULEAN_CAPE, 0, 0, CeruleanCapeBlocks, 1
	dw Route25Object ; objects
