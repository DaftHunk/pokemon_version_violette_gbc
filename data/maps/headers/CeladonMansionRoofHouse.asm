CeladonMansionRoofHouse_h:
	db HOUSE ; tileset
	db CELADON_MANSION_ROOF_HOUSE_HEIGHT, CELADON_MANSION_ROOF_HOUSE_WIDTH ; dimensions (y, x)
	dw CeladonMansionRoofHouseBlocks, CeladonMansionRoofHouseTextPointers, CeladonMansionRoofHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw CeladonMansionRoofHouseObject ; objects
