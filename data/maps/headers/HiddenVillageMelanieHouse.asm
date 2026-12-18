HiddenVillageMelanieHouse_h:
	db HOUSE ; tileset
	db HIDDEN_VILLAGE_MELANIE_HOUSE_HEIGHT, HIDDEN_VILLAGE_MELANIE_HOUSE_WIDTH ; dimensions (y, x)
	dw HiddenVillageMelanieHouseBlocks, HiddenVillageMelanieHouseTextPointers, HiddenVillageMelanieHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw HiddenVillageMelanieHouseObject ; objects
