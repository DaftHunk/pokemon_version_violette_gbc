; TCG card list. Hand-maintained MASTER LIST (06/12): the LINE ORDER IS the
; card order (the generator builds data/tcg_cards.asm and gfx/tcg.asm in
; this order). const auto-increments from const_def: add or move a line,
; there is no number to renumber. Every card needs its PNG in gfx/tcg
; (same name lowercased), every PNG needs its line here.
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const TCG_CARD_ABRA
	const TCG_CARD_ARTICUNO
	const TCG_CARD_BULBASAUR
	const TCG_CARD_CHARMANDER
	const TCG_CARD_CUBONE
	const TCG_CARD_DRATINI
	const TCG_CARD_EEVEE
	const TCG_CARD_FOSSIL ; Museum1FSign_TCG
	const TCG_CARD_MEWTWO
	const TCG_CARD_GRIMER
	const TCG_CARD_GROWLITHE
	const TCG_CARD_HITMONCHAN
	const TCG_CARD_HITMONLEE
	const TCG_CARD_MAGNETON
	const TCG_CARD_MEW
	const TCG_CARD_MOLTRES
	const TCG_CARD_MOON_STONE
	const TCG_CARD_MR_FUJI
	const TCG_CARD_NIDORANF ; PewterHouse1Sign_TCG
	const TCG_CARD_PIDGEY
	const TCG_CARD_PIKACHU_FAT
	const TCG_CARD_PIKACHU
	const TCG_CARD_PORYGON
	const TCG_CARD_RAPIDASH
	const TCG_CARD_RATTATA
	const TCG_CARD_SPEAROW ; ViridianHouseSign_TCG
	const TCG_CARD_SQUIRTLE
	const TCG_CARD_PIKACHU_SURFER
	const TCG_CARD_TAUROS
	const TCG_CARD_ZAPDOS
TCG_CARD_COUNT EQU const_value
