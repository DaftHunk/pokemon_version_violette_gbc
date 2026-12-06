; TCG card list. Hand-maintained MASTER LIST (06/12): the LINE ORDER IS the
; card order (the generator builds data/tcg_cards.asm and gfx/tcg.asm in
; this order). const auto-increments from const_def: add or move a line,
; there is no number to renumber. Every card needs its PNG in gfx/tcg
; (same name lowercased), every PNG needs its line here.
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const TCG_CARD_ABRA_LV8
	const TCG_CARD_ARTICUNO_LV34
	const TCG_CARD_BULBASAUR_LV12
	const TCG_CARD_CHARMANDER_LV10
	const TCG_CARD_CUBONE_LV13
	const TCG_CARD_DRATINI_LV12
	const TCG_CARD_EEVEE_LV5
	const TCG_CARD_FOSSIL_EXCAVATION ; Museum1FSign_TCG
	const TCG_CARD_GOLDUCK_LV28
	const TCG_CARD_GRIMER_LV10
	const TCG_CARD_GROWLITHE_LV12
	const TCG_CARD_HITMONCHAN_LV33
	const TCG_CARD_HITMONLEE_LV30
	const TCG_CARD_MAGNETON_LV30
	const TCG_CARD_MEW_LV8
	const TCG_CARD_MOLTRES_LV37
	const TCG_CARD_MOON_STONE
	const TCG_CARD_MR_FUJI
	const TCG_CARD_NIDORANF_LV12 ; PewterHouse1Sign_TCG
	const TCG_CARD_PIDGEY_LV10
	const TCG_CARD_PIKACHU_LV12
	const TCG_CARD_PIKACHU_LV5
	const TCG_CARD_PORYGON_LV12
	const TCG_CARD_RAPIDASH_LV33
	const TCG_CARD_RATTATA_LV15
	const TCG_CARD_SPEAROW_LV12 ; ViridianHouseSign_TCG
	const TCG_CARD_SQUIRTLE_LV15
	const TCG_CARD_SURFING_PIKACHU_LV13
	const TCG_CARD_TAUROS_LV32
	const TCG_CARD_ZAPDOS_LV28
TCG_CARD_COUNT EQU const_value
