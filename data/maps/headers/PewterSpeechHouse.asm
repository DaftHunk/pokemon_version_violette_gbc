PewterSpeechHouse_h:
	db HOUSE ; tileset
	db PEWTER_SPEECH_HOUSE_HEIGHT, PEWTER_SPEECH_HOUSE_WIDTH ; dimensions (y, x)
	dw PewterSpeechHouseBlocks, PewterSpeechHouseTextPointers, PewterSpeechHouseScript ; blocks, texts, scripts
	db 0 ; connections
	dw PewterSpeechHouseObject ; objects
