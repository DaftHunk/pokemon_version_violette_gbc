CinnabarMansionB1F_h:
	db FACILITY ; tileset
	db CINNABAR_MANSION_B1F_HEIGHT, CINNABAR_MANSION_B1F_WIDTH ; dimensions (y, x)
	dw CinnabarMansionB1FBlocks, CinnabarMansionB1FTextPointers, CinnabarMansionB1FScript ; blocks, texts, scripts
	db 0 ; connections
	dw CinnabarMansionB1FObject ; objects
