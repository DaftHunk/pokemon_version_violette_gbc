CinnabarMansionB1FObject:
	db $1 ; border block

	db 1 ; warps
	warp 23, 22, 5, CINNABAR_MANSION_1F

	db 4 ; signs
	sign  7, 23, 12 ; CinnabarMansionB1FSign_PC
	sign  6, 23, 12 ; CinnabarMansionB1FSign_PC
	sign  3, 23, 12 ; CinnabarMansionB1FSign_PC
	sign  2, 23, 12 ; CinnabarMansionB1FSign_PC

	db 11 ; objects
	object SPRITE_BURGLAR, 	16, 23, STAY, NONE, 1,  OPP_BURGLAR, 3
	object SPRITE_OAK_AIDE, 27, 11, STAY, DOWN, 2,  OPP_SCIENTIST, 12
	object SPRITE_BALL,     10,  2, STAY, NONE, 3,  RARE_CANDY
	object SPRITE_BALL,      1, 26, STAY, NONE, 4,  FULL_RESTORE
	object SPRITE_BALL,     19, 25, STAY, NONE, 5,  TM50_SUBSTITUTE
	object SPRITE_BALL,      5,  4, STAY, NONE, 6,  TM22_SOLARBEAM
	object SPRITE_BOOK,     16, 20, STAY, NONE, 7   ; CinnabarMansionB1FText_Diary1
	object SPRITE_BALL,      5, 13, STAY, NONE, 8,  SECRET_KEY
	object SPRITE_BALL,     27, 22, STAY, NONE, 9,  HP_UP
	object SPRITE_BOOK,     23, 11, STAY, NONE, 10  ; CinnabarMansionB1FText_Diary2
	object SPRITE_BOOK,      4, 18, STAY, NONE, 11  ; CinnabarMansionB1FText_Diary3

	; warp-to
	warp_to 23, 22, CINNABAR_MANSION_B1F_WIDTH ; CINNABAR_MANSION_1F
