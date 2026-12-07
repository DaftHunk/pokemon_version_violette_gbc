PewterNidoranHouse_h:
	db HOUSE ; tileset
	db PEWTER_NIDORAN_HOUSE_HEIGHT, PEWTER_NIDORAN_HOUSE_WIDTH ; dimensions (y, x)
	dw PewterNidoranHouseBlocks, PewterNidoranHouseTextPointers, PewterNidoranHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw PewterNidoranHouseObject ; objects
