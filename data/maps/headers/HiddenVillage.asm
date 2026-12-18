HiddenVillage_h:
	db ALPHA ; tileset
	db HIDDEN_VILLAGE_HEIGHT, HIDDEN_VILLAGE_WIDTH ; dimensions (y, x)
	dw HiddenVillageBlocks, HiddenVillageTextPointers, HiddenVillageScript ; blocks, texts, scripts
	db SOUTH ; connections
	SOUTH_MAP_CONNECTION HIDDEN_VILLAGE, PEWTER_CITY, 0, 12, PewterCityBlocks
	dw HiddenVillageObject ; objects
