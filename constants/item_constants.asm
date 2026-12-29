const_value = 1

	const MASTER_BALL   ; $01
	const ULTRA_BALL    ; $02
	const GREAT_BALL    ; $03
	const POKE_BALL     ; $04
	const TOWN_MAP      ; $05
	const BICYCLE       ; $06
	const SURFBOARD     ; $07
	const SAFARI_BALL   ; $08
	const POKEDEX       ; $09
	const MOON_STONE    ; $0A
	const ANTIDOTE      ; $0B
	const BURN_HEAL     ; $0C
	const ICE_HEAL      ; $0D
	const AWAKENING     ; $0E
	const PARLYZ_HEAL   ; $0F
	const FULL_RESTORE  ; $10
	const MAX_POTION    ; $11
	const HYPER_POTION  ; $12
	const SUPER_POTION  ; $13
	const POTION        ; $14
	const BOULDERBADGE  ; $15
	const CASCADEBADGE  ; $16
SAFARI_BAIT           EQU $15 ; overload
SAFARI_ROCK           EQU $16 ; overload
	const THUNDERBADGE  ; $17
	const RAINBOWBADGE  ; $18
	const SOULBADGE     ; $19
	const MARSHBADGE    ; $1A
	const VOLCANOBADGE  ; $1B
	const EARTHBADGE    ; $1C
	const ESCAPE_ROPE   ; $1D
	const REPEL         ; $1E
	const OLD_AMBER     ; $1F
	const FIRE_STONE    ; $20
	const THUNDER_STONE ; $21
	const WATER_STONE   ; $22
	const HP_UP         ; $23
	const PROTEIN       ; $24
	const IRON          ; $25
	const CARBOS        ; $26
	const CALCIUM       ; $27
	const ZINC          ; $28
	const RARE_CANDY    ; $29
	const DOME_FOSSIL   ; $2A
	const HELIX_FOSSIL  ; $2B
	const SECRET_KEY    ; $2C
	const BERSERK_ADN   ; $2D
	const BIKE_VOUCHER  ; $2E
	const X_ACCURACY    ; $2F
	const LEAF_STONE    ; $30
	const CARD_KEY      ; $31
	const NUGGET        ; $32
	const M_GENE        ; $33
	const POKE_DOLL     ; $34
	const FULL_HEAL     ; $35
	const REVIVE        ; $36
	const MAX_REVIVE    ; $37
	const GUARD_SPEC    ; $38
	const SUPER_REPEL   ; $39
	const MAX_REPEL     ; $3A
	const DIRE_HIT      ; $3B
	const COIN          ; $3C
	const FRESH_WATER   ; $3D
	const SODA_POP      ; $3E
	const LEMONADE      ; $3F
	const S_S_TICKET    ; $40
	const GOLD_TEETH    ; $41
	const X_ATTACK      ; $42
	const X_DEFEND      ; $43
	const X_SPEED       ; $44
	const X_SP_ATK      ; $45
	const X_SP_DEF      ; $46
	const COIN_CASE     ; $47
	const OAKS_PARCEL   ; $48
	const ITEMFINDER    ; $49
	const SILPH_SCOPE   ; $4A
	const POKE_FLUTE    ; $4B
	const LIFT_KEY      ; $4C
	const EXP_ALL       ; $4D
	const OLD_ROD       ; $4E
	const GOOD_ROD      ; $4F
	const SUPER_ROD     ; $50
	const PP_UP         ; $51
	const ETHER         ; $52
	const MAX_ETHER     ; $53
	const ELIXER        ; $54
	const MAX_ELIXER    ; $55
	const FLOOR_B2F     ; $56
	const FLOOR_B1F     ; $57
	const FLOOR_1F      ; $58
	const FLOOR_2F      ; $59
	const FLOOR_3F      ; $5A
	const FLOOR_4F      ; $5B
	const FLOOR_5F      ; $5C
	const FLOOR_6F      ; $5D
	const FLOOR_7F      ; $5E
	const FLOOR_8F      ; $5F
	const FLOOR_9F      ; $60
	const FLOOR_10F     ; $61
	const FLOOR_11F     ; $62
	const FLOOR_B4F     ; $63
	const METAL_COAT    ; $64 ;dafthunk #19
	const EXP_CATCH_UP  ; $65
	const SOUL_STONE    ; $66
	const MIST_STONE    ; $67
	const PHOTO_ALBUM   ; $68
	const MUSIC_PLAYER  ; $69

DEF NUM_ITEMS EQU const_value - 1

const_value = $C4

	const HM01_CUT          ; $C4
	const HM02_FLY          ; $C5
	const HM03_SURF         ; $C6
	const HM04_STRENGTH     ; $C7
	const HM05_FLASH        ; $C8
	const HM06_DIG          ; $C9
	const HM07_TELEPORT     ; $CA
	const TM01_MEGA_PUNCH   ; $CB
	const TM02_RAZOR_WIND   ; $CC
	const TM03_SWORDS_DANCE ; $CD
	const TM04_FLAMETHROWER ; $CE
	const TM05_MEGA_KICK    ; $CF
	const TM06_TOXIC        ; $D0
	const TM07_HORN_DRILL   ; $D1
	const TM08_BODY_SLAM    ; $D2
	const TM09_TAKE_DOWN    ; $D3
	const TM10_DOUBLE_EDGE  ; $D4
	const TM11_BUBBLEBEAM   ; $D5
	const TM12_WATER_GUN    ; $D6
	const TM13_ICE_BEAM     ; $D7
	const TM14_BLIZZARD     ; $D8
	const TM15_HYPER_BEAM   ; $D9
	const TM16_PAY_DAY      ; $DA
	const TM17_SUBMISSION   ; $DB
	const TM18_COUNTER      ; $DC
	const TM19_SEISMIC_TOSS ; $DD
	const TM20_X_SCISSOR    ; $DE
	const TM21_MEGA_DRAIN   ; $DF
	const TM22_SOLARBEAM    ; $E0
	const TM23_DRAGON_RAGE  ; $E1
	const TM24_THUNDERBOLT  ; $E2
	const TM25_THUNDER      ; $E3
	const TM26_EARTHQUAKE   ; $E4
	const TM27_FISSURE      ; $E5
	const TM28_SHOCK_WAVE   ; $E6
	const TM29_PSYCHIC_M    ; $E7
	const TM30_WHIRLWIND    ; $E8
	const TM31_MIMIC        ; $E9
	const TM32_DOUBLE_TEAM  ; $EA
	const TM33_REFLECT      ; $EB
	const TM34_BIDE         ; $EC
	const TM35_METRONOME    ; $ED
	const TM36_SELFDESTRUCT ; $EE
	const TM37_SLUDGE_BOMB  ; $EF
	const TM38_FIRE_BLAST   ; $F0
	const TM39_SWIFT        ; $F1
	const TM40_SKULL_BASH   ; $F2
	const TM41_GIGA_DRAIN   ; $F3
	const TM42_SHADOW_BALL  ; $F4
	const TM43_SKY_ATTACK   ; $F5
	const TM44_REST         ; $F6
	const TM45_THUNDER_WAVE ; $F7
	const TM46_DARK_PULSE   ; $F8
	const TM47_EXPLOSION    ; $F9
	const TM48_ROCK_SLIDE   ; $FA
	const TM49_TRI_ATTACK   ; $FB
	const TM50_SUBSTITUTE   ; $FC

; dafthunk : to increase readability in base_stats
tm01_MEGA_PUNCH   EQU 01 ; $CB
tm02_RAZOR_WIND   EQU 02 ; $CC
tm03_SWORDS_DANCE EQU 03 ; $CD
tm04_FLAMETHROWER EQU 04 ; $CE
tm05_MEGA_KICK    EQU 05 ; $CF
tm06_TOXIC        EQU 06 ; $D0
tm07_HORN_DRILL   EQU 07 ; $D1
tm08_BODY_SLAM    EQU 08 ; $D2
tm09_TAKE_DOWN    EQU 09 ; $D3
tm10_DOUBLE_EDGE  EQU 10 ; $D4
tm11_BUBBLEBEAM   EQU 11 ; $D5
tm12_WATER_GUN    EQU 12 ; $D6
tm13_ICE_BEAM     EQU 13 ; $D7
tm14_BLIZZARD     EQU 14 ; $D8
tm15_HYPER_BEAM   EQU 15 ; $D9
tm16_PAY_DAY      EQU 16 ; $DA
tm17_SUBMISSION   EQU 17 ; $DB
tm18_COUNTER      EQU 18 ; $DC
tm19_SEISMIC_TOSS EQU 19 ; $DD
tm20_X_SCISSOR    EQU 20 ; $DE
tm21_MEGA_DRAIN   EQU 21 ; $DF
tm22_SOLARBEAM    EQU 22 ; $E0
tm23_DRAGON_RAGE  EQU 23 ; $E1
tm24_THUNDERBOLT  EQU 24 ; $E2
tm25_THUNDER      EQU 25 ; $E3
tm26_EARTHQUAKE   EQU 26 ; $E4
tm27_FISSURE      EQU 27 ; $E5
tm28_SHOCK_WAVE   EQU 28 ; $E6
tm29_PSYCHIC_M    EQU 29 ; $E7
tm30_WHIRLWIND    EQU 30 ; $E8
tm31_MIMIC        EQU 31 ; $E9
tm32_DOUBLE_TEAM  EQU 32 ; $EA
tm33_REFLECT      EQU 33 ; $EB
tm34_BIDE         EQU 34 ; $EC
tm35_METRONOME    EQU 35 ; $ED
tm36_SELFDESTRUCT EQU 36 ; $EE
tm37_SLUDGE_BOMB  EQU 37 ; $EF
tm38_FIRE_BLAST   EQU 38 ; $F0
tm39_SWIFT        EQU 39 ; $F1
tm40_SKULL_BASH   EQU 40 ; $F2
tm41_GIGA_DRAIN   EQU 41 ; $F3
tm42_SHADOW_BALL  EQU 42 ; $F4
tm43_SKY_ATTACK   EQU 43 ; $F5
tm44_REST         EQU 44 ; $F6
tm45_THUNDER_WAVE EQU 45 ; $F7
tm46_DARK_PULSE   EQU 46 ; $F8
tm47_EXPLOSION    EQU 47 ; $F9
tm48_ROCK_SLIDE   EQU 48 ; $FA
tm49_TRI_ATTACK   EQU 49 ; $FB
tm50_SUBSTITUTE   EQU 50 ; $FC

hm01_CUT          EQU 51 ; $C4
hm02_FLY          EQU 52 ; $C5
hm03_SURF         EQU 53 ; $C6
hm04_STRENGTH     EQU 54 ; $C7
hm05_FLASH        EQU 55 ; $C8
hm06_DIG          EQU 56 ; $C9
hm07_TELEPORT     EQU 57 ; $CA
