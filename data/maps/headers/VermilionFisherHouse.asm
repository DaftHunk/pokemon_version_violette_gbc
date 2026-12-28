VermilionFisherHouse_h:
	db HOUSE ; tileset
	db VERMILION_FISHER_HOUSE_HEIGHT, VERMILION_FISHER_HOUSE_WIDTH ; dimensions (y, x)
	dw VermilionFisherHouseBlocks, VermilionFisherHouseTextPointers, VermilionFisherHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw VermilionFisherHouseObject ; objects
