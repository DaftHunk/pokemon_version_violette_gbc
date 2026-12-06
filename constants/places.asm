; Place list. Hand-maintained MASTER LIST (06/12): the LINE ORDER
; IS the place order (the generator builds data/places.asm and
; gfx/places.asm in this order). const auto-increments from const_def:
; add or move a line, there is no number to renumber. Every place needs
; its PNG in gfx/places (same name lowercased), every PNG needs its
; line here.
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const PLACE_CELADONCITY
	const PLACE_CINNABARISLAND
	const PLACE_INDIGOPLATEAU
	const PLACE_LAVENDERTOWN
	const PLACE_PALLETTOWN
	const PLACE_ROCKMOUNTAIN
	const PLACE_SEAFOAMISLANDS
	const PLACE_VIRIDIANFOREST
PLACE_COUNT EQU const_value
