db DEX_MEWTWO_ARMOR ; pokedex id
db 106 ; base hp
db 190 ; base attack
db 100 ; base defense
db 130 ; base speed
db 154 ; base special
db 100 ; base spdef
db PSYCHIC ; species type 1
db STEEL ; species type 2
db 3 ; catch rate
db 220 ; base exp yield
INCBIN "gfx/pokemon/front/mewtwo_armor.pic",0,1 ; 77, sprite dimensions
dw MewtwoArmorPicFront
dw MewtwoArmorPicBack
; attacks known at lvl 0
db CONFUSION
db DISABLE
db 0
db 0
; learnset
; 1 -> 8
	tmlearn tm01_MEGA_PUNCH, tm04_FLAMETHROWER, tm05_MEGA_KICK, tm06_TOXIC, tm08_BODY_SLAM
; 9 -> 16
	tmlearn tm09_TAKE_DOWN, tm10_DOUBLE_EDGE, tm11_BUBBLEBEAM, tm12_WATER_GUN, tm13_ICE_BEAM, tm14_BLIZZARD, tm15_HYPER_BEAM, tm16_PAY_DAY
; 17 -> 24
	tmlearn tm17_SUBMISSION, tm18_COUNTER, tm19_SEISMIC_TOSS, tm22_SOLARBEAM, tm24_THUNDERBOLT
; 25 -> 32
	tmlearn tm25_THUNDER, tm26_EARTHQUAKE, tm28_SHOCK_WAVE, tm29_PSYCHIC_M, tm31_MIMIC, tm32_DOUBLE_TEAM
; 33 -> 40
	tmlearn tm33_REFLECT, tm34_BIDE, tm35_METRONOME, tm36_SELFDESTRUCT, tm38_FIRE_BLAST, tm39_SWIFT, tm40_SKULL_BASH
; 41 -> 48
	tmlearn tm44_REST, tm45_THUNDER_WAVE, tm48_ROCK_SLIDE
; 49 -> 56
	tmlearn tm49_TRI_ATTACK, tm50_SUBSTITUTE, hm04_STRENGTH, hm05_FLASH
; 57 -> 64
	tmlearn hm07_TELEPORT
;   db 0 ; padding
	db BANK(MewtwoArmorPicFront)
	assert BANK(MewtwoArmorPicFront) == BANK(MewtwoArmorPicBack)

