db DEX_LARVITAR ; pokedex id
db 50 ; base hp
db 64 ; base attack
db 50 ; base defense
db 41 ; base speed
db 47 ; base special
db 50 ; base spdef
db ROCK ; species type 1
db GROUND ; species type 2
db 45 ; catch rate
db 67 ; base exp yield
INCBIN "gfx/pokemon/front/larvitar.pic",0,1 ; 55, sprite dimensions
dw LarvitarPicFront
dw LarvitarPicBack
; attacks known at lvl 0
db BITE
db LEER
db 0
db 0
; learnset
; 1 -> 8
	tmlearn tm06_TOXIC, tm07_HORN_DRILL, tm08_BODY_SLAM
; 9 -> 16
	tmlearn tm09_TAKE_DOWN, tm10_DOUBLE_EDGE, tm15_HYPER_BEAM
; 17 -> 24
	tmlearn 0
; 25 -> 32
	tmlearn tm26_EARTHQUAKE, tm27_FISSURE, tm31_MIMIC, tm32_DOUBLE_TEAM
; 33 -> 40
	tmlearn tm34_BIDE, tm40_SKULL_BASH
; 41 -> 48
	tmlearn tm44_REST, tm46_DARK_PULSE, tm48_ROCK_SLIDE
; 49 -> 56
	tmlearn tm50_SUBSTITUTE, hm06_DIG
; 57 -> 64
	tmlearn 0
;   db 0 ; padding
	db BANK(LarvitarPicFront)
	assert BANK(LarvitarPicFront) == BANK(LarvitarPicBack)

