Route12FisherHouse_h:
	db SHIP ; tileset
	db ROUTE_12_FISHER_HOUSE_HEIGHT, ROUTE_12_FISHER_HOUSE_WIDTH ; dimensions (y, x)
	dw Route12FisherHouseBlocks, Route12FisherHouseTextPointers, Route12FisherHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw Route12FisherHouseObject ; objects
