LavenderFujisHouse_h:
	db HOUSE ; tileset
	db LAVENDER_FUJIS_HOUSE_HEIGHT, LAVENDER_FUJIS_HOUSE_WIDTH ; dimensions (y, x)
	dw LavenderFujisHouseBlocks, LavenderFujisHouseTextPointers, LavenderFujisHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw LavenderFujisHouseObject ; objects
