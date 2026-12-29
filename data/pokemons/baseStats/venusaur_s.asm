db DEX_VENUSAUR_S ; pokedex id
db 150 ; base hp
db 82 ; base attack
db 83 ; base defense
db 80 ; base speed
db 100 ; base special
db 100 ; base spdef
db GRASS ; species type 1
db DARK ; species type 2
db 45 ; catch rate
db 208 ; base exp yield
INCBIN "gfx/pokemon/front/venusaur.pic",0,1 ; 77, sprite dimensions
dw VenusaurPicFront
dw VenusaurPicBack
; attacks known at lvl 0
db 0
db 0
db 0
db 0
; learnset
; 1 -> 8
	tmlearn 0
; 9 -> 16
	tmlearn 0
; 17 -> 24
	tmlearn 0
; 25 -> 32
	tmlearn 0
; 33 -> 40
	tmlearn 0
; 41 -> 48
	tmlearn 0
; 49 -> 56
	tmlearn 0
; 57 -> 64
	tmlearn 0
;   db 0 ; padding
	db BANK(VenusaurPicFront)
	assert BANK(VenusaurPicFront) == BANK(VenusaurPicBack)

