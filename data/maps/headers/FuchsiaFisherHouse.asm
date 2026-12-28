FuchsiaFisherHouse_h:
	db SHIP ; tileset
	db FUCHSIA_FISHER_HOUSE_HEIGHT, FUCHSIA_FISHER_HOUSE_WIDTH ; dimensions (y, x)
	dw FuchsiaFisherHouseBlocks, FuchsiaFisherHouseTextPointers, FuchsiaFisherHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw FuchsiaFisherHouseObject ; objects
