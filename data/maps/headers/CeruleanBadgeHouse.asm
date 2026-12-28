CeruleanBadgeHouse_h:
	db SHIP ; tileset
	db CERULEAN_BADGE_HOUSE_HEIGHT, CERULEAN_BADGE_HOUSE_WIDTH ; dimensions (y, x)
	dw CeruleanBadgeHouseBlocks, CeruleanBadgeHouseTextPointers, CeruleanBadgeHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw CeruleanBadgeHouseObject ; objects
