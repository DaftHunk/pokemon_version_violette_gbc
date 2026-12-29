db DEX_ELECTABUZZ_S ; pokedex id
db 150 ; base hp
db 93 ; base attack
db 57 ; base defense
db 105 ; base speed
db 95 ; base special
db 85 ; base spdef
db ELECTRIC ; species type 1
db FIGHTING ; species type 2
db 45 ; catch rate
db 156 ; base exp yield
INCBIN "gfx/pokemon/front/electabuzz.pic",0,1 ; 66, sprite dimensions
dw ElectabuzzPicFront
dw ElectabuzzPicBack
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
	db BANK(ElectabuzzPicFront)
	assert BANK(ElectabuzzPicFront) == BANK(ElectabuzzPicBack)

