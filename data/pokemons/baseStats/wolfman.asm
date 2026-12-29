db DEX_WOLFMAN ; pokedex id
db 65 ; base hp
db 45 ; base attack
db 55 ; base defense
db 45 ; base speed
db 70 ; base special
db 55 ; base spdef
db ICE ; species type 1
db ICE ; species type 2
db 190 ; catch rate
db 100 ; base exp yield
INCBIN "gfx/pokemon/front/wolfman.pic",0,1 ; 66, sprite dimensions
dw WolfmanPicFront
dw WolfmanPicBack
; attacks known at lvl 0
db HEADBUTT
db 0
db 0
db 0
; learnset
; 1 -> 8
	tmlearn tm06_TOXIC, tm07_HORN_DRILL, tm08_BODY_SLAM
; 9 -> 16
	tmlearn tm09_TAKE_DOWN, tm10_DOUBLE_EDGE, tm11_BUBBLEBEAM, tm12_WATER_GUN, tm13_ICE_BEAM, tm14_BLIZZARD, tm16_PAY_DAY
; 17 -> 24
	tmlearn 0
; 25 -> 32
	tmlearn tm31_MIMIC, tm32_DOUBLE_TEAM
; 33 -> 40
	tmlearn tm34_BIDE, tm40_SKULL_BASH
; 41 -> 48
	tmlearn tm44_REST
; 49 -> 56
	tmlearn tm50_SUBSTITUTE, hm03_SURF
; 57 -> 64
	tmlearn 0
;   db 0 ; padding
	db BANK(WolfmanPicFront)
	assert BANK(WolfmanPicFront) == BANK(WolfmanPicBack)

