; Pinball place list. Hand-maintained MASTER LIST (06/12): the LINE ORDER
; IS the place order (the generator builds data/pinball_places.asm and
; gfx/pinball.asm in this order). const auto-increments from const_def:
; add or move a line, there is no number to renumber. Every place needs
; its PNG in gfx/pinball (same name lowercased), every PNG needs its
; line here.
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const PINBALL_PLACE_CELADONCITY
	const PINBALL_PLACE_CINNABARISLAND
	const PINBALL_PLACE_INDIGOPLATEAU
	const PINBALL_PLACE_LAVENDERTOWN
	const PINBALL_PLACE_PALLETTOWN
	const PINBALL_PLACE_ROCKMOUNTAIN
	const PINBALL_PLACE_SEAFOAMISLANDS
PINBALL_PLACE_COUNT EQU const_value
