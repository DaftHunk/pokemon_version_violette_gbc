ViridianNicknameHouse_h:
	db HOUSE ; tileset
	db VIRIDIAN_NICKNAME_HOUSE_HEIGHT, VIRIDIAN_NICKNAME_HOUSE_WIDTH ; dimensions (y, x)
	dw ViridianNicknameHouseBlocks, ViridianNicknameHouseTextPointers, ViridianNicknameHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw ViridianNicknameHouseObject ; objects

	db $0
