; Hand-maintained Place list
; the generator builds data/places.asm and gfx/places.asm in this order
; Every place needs its PNG in gfx/places (same name lowercased)
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const PLACE_CELADONCITY    ; Route16GateUpstairsText_Place
	const PLACE_CINNABARISLAND ; TODO Celadon Academia (Science)
	const PLACE_INDIGOPLATEAU  ; Route22GateUpstairsText_Place
	const PLACE_LAVENDERTOWN   ; Route12GateUpstairsText_Place
	const PLACE_PALLETTOWN     ; Route18GateUpstairsText_Place
	const PLACE_ROCKMOUNTAIN   ; Route11GateUpstairsText_Place
	const PLACE_SEAFOAMISLANDS ; Route15GateUpstairsText_Place
	const PLACE_VIRIDIANFOREST ; ViridianForestExitSign_Place, ViridianForestEntranceSign_Place
	const PLACE_SAFFRONCITY    ; CeladonMartRoofSign_Place
	const PLACE_VERMILIONDOCK  ; VermilionCityText_SSAnneStatusHint
PLACE_COUNT EQU const_value
