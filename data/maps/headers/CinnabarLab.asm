CinnabarLab_h:
	db LAB ; tileset
	db CINNABAR_LAB_HEIGHT, CINNABAR_LAB_WIDTH ; dimensions (y, x)
	dw CinnabarLabBlocks, CinnabarLabTextPointers, CinnabarLabScript ; blocks, texts, scripts
	db 0 ; connections
	dw CinnabarLabObject ; objects
