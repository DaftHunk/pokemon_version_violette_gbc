SaffronMrPsyHouse_h:
	db HOUSE ; tileset
	db SAFFRON_MR_PSYCHICS_HOUSE_HEIGHT, SAFFRON_MR_PSYCHICS_HOUSE_WIDTH ; dimensions (y, x)
	dw SaffronMrPsyHouseBlocks, SaffronMrPsyHouseTextPointers, SaffronMrPsyHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw SaffronMrPsyHouseObject ; objects
