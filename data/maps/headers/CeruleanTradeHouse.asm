CeruleanTradeHouse_h:
	db HOUSE ; tileset
	db CERULEAN_TRADE_HOUSE_HEIGHT, CERULEAN_TRADE_HOUSE_WIDTH ; dimensions (y, x)
	dw CeruleanTradeHouseBlocks, CeruleanTradeHouseTextPointers, CeruleanTradeHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw CeruleanTradeHouseObject ; objects
