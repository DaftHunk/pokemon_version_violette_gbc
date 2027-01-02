SetDebugNewGameParty: ; unreferenced except in _DEBUG
	ld de, DebugNewGameParty
.loop
	ld a, [de]
	cp -1
	ret z
	ld [wcf91], a
	inc de
	ld a, [de]
	ld [wCurEnemyLVL], a
	inc de
	call AddPartyMon
	jr .loop

DebugNewGameParty: ; unreferenced except in _DEBUG
	; Exeggutor is the only debug party member shared with Red, Green, and Japanese Blue.
	; "Tsunekazu Ishihara: Exeggutor is my favorite. That's because I was
	; always using this character while I was debugging the program."
	; From https://web.archive.org/web/20000607152840/http://pocket.ign.com/news/14973.html
	db MAGNETON, 100
	db MEWTWO_ARMOR, 100
	db EXEGGUTOR, 100
;	db EEVEE, 1
	db SPEAROW, 10
	db ZAPDOS, 100
	db MEW, 100

	; Test for trade
;	db KAKUNA, 30
;	db RAICHU, 100
;	db NIDORAN_F, 30
;	db POLIWAG, 50
;	db SPEAROW, 30
;	db SEEL, 30

	; Test for tutor
;	db OMASTAR, 90
;	db AERODACTYL, 90
;	db SCYTHER, 90
;	db KABUTOPS, 90
;	db BLASTOISE, 90
;	db ELECTABUZZ, 90
;	db VENUSAUR, 90
;	db NINETALES, 90
;	db CHARIZARD, 90
	db -1 ; end

PrepareNewGameDebug: ; dummy except in _DEBUG
IF DEF(_DEBUG)
	xor a ; PLAYER_PARTY_DATA
	ld [wMonDataLocation], a

	; Fly anywhere.
	dec a ; $ff (all bits)
	ld [wTownVisitedFlag], a
	ld [wTownVisitedFlag + 1], a

	; Debug opponent's stats during battle
	SetEvent EVENT_DEBUG_STATS

	call .unlockBadges

	call SetDebugNewGameParty

;	ld a, [wGraphicOptions]
;	res BIT_GRAPHIC_FOLLOWER, a ; follower mon displayed (default on)
;	ld [wGraphicOptions], a

;	call .makeTeamShiny

	; MAGNETON gets Thunderbolt.
	ld hl, wPartyMon1Moves
	ld a, THUNDER
	ld [hli], a
	ld a, TRI_ATTACK
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 15
	ld [hl], a

	; EEVEE gets PURSUIT.
	ld hl, wPartyMon3Moves
	ld a, HYPNOSIS
	ld [hli], a
	ld a, FISSURE
	ld [hli], a
	ld a, SLAM
	ld [hli], a
	ld a, SLEEP_POWDER
	ld [hl], a
	ld hl, wPartyMon5PP
	ld a, 30
	ld [hl], a

	; ONIX new attack test
;	ld hl, wPartyMon4Moves
;	ld a, SLUDGE_BOMB
;	ld [hli], a
;	ld a, METAL_CLAW
;	ld [hli], a
;	ld a, CRUNCH
;	ld [hli], a
;	ld a, IRON_TAIL
;	ld [hl], a

	; ZAPDOS gets Fly.
	ld hl, wPartyMon5Moves
	ld a, FLY
	ld [hli], a
	ld a, BIDE
	ld [hli], a
	ld a, PSYCHIC_M
	ld [hli], a
	ld a, ICE_BEAM
	ld [hl], a
	ld hl, wPartyMon5PP
	ld a, 15
	ld [hl], a

	; MEW gets four HM moves.
	ld hl, wPartyMon6Moves
	ld a, MIMIC
	ld [hli], a
	ld a, CUT
	ld [hli], a
	ld a, SURF
	ld [hli], a
	ld a, STRENGTH
	ld [hl], a
	ld hl, wPartyMon1PP
	ld a, 15
	ld [hli], a
	ld a, 30
	ld [hli], a
	ld a, 15
	ld [hli], a
	ld [hl], a

	; Get some debug items.
	ld hl, wNumBagItems
	ld de, DebugItemsList
.items_loop
	ld a, [de]
	cp -1
	jr z, .items_end
	ld [wcf91], a
	inc de
	ld a, [de]
	inc de
	ld [wItemQuantity], a
	call AddItemToInventory
	jr .items_loop

.items_end
	call .unlockPokedex
	call .unlockTutoBlocks
	call .unlockPostGameEvents
;	call .unlockGymEvents
;	call .unlockGymRematchEvents
;	call .unlockSpecial4
;	call .unlockRematchGym
	
	; Force Shiny apparition
;	ld [wFontLoaded], a
;	ld a, [wFontLoaded]
;	set BIT_FORCE_SHINY, a

;	SetEvent EVENT_NEW_GAME_PLUS
;	SetEvent EVENT_ENABLE_WILD_RANDOM_TIERS
;	SetEvent EVENT_ENABLE_WILD_RANDOM
;	SetEvent EVENT_ENABLE_NORMAL_TRAINER_RANDOMIZATION

	; Disable Level Cap by default
	ld a, [wGameplayOptions]
	res BIT_GAMEPLAY_LEVEL_CAP, a ; level cap mode
	ld [wGameplayOptions], a

	; Rival chose Squirtle,
	; Player chose Charmander.
	ld hl, wRivalStarter
	ld a, STARTER2
	ld [hli], a
	inc hl ; hl = wPlayerStarter
	ld a, STARTER1
	ld [hl], a

	ret

.unlockBadges
	ld a, [wObtainedBadges]
	set BIT_BOULDERBADGE, a ; Boulder Badge
	set BIT_CASCADEBADGE, a ; Cascade Badge
	set BIT_THUNDERBADGE, a ; Thunder Badge
	set BIT_RAINBOWBADGE, a ; Rainbow Badge
	set BIT_SOULBADGE, a ; Soul Badge
	set BIT_MARSHBADGE, a ; Marsh Badge
	set BIT_VOLCANOBADGE, a ; Volcano Badge
	set BIT_EARTHBADGE, a ; Earth Badge
	ld [wObtainedBadges], a
	ret

.unlockPokedex
	; Complete the Pokédex and Movedex
	ld hl, wPokedexOwned
	ld b, wPokedexOwnedEnd - wPokedexOwned - 1
	call DebugSetPokedexEntries
	ld [hl], %00111111
	ld hl, wPokedexSeen
	ld b, wPokedexSeenEnd - wPokedexSeen - 1
	call DebugSetPokedexEntries
	ld [hl], %00111111
	ld hl, wMovedexSeen
	ld b, wMovedexSeenEnd - wMovedexSeen - 1
	call DebugSetPokedexEntries
	ld [hl], %00000001 ; last byte: only bit 0 is valid (move 177)
	ret

.unlockTutoBlocks
	; Set tutorial events
	SetEvent EVENT_BATTLED_RIVAL_IN_PALLET_OAKS_LAB
	SetEvent EVENT_GOT_POKEDEX
	SetEvent EVENT_GOT_TOWN_MAP
	SetEvent EVENT_GENDER_CAUGHT_INDICATOR
	SetEvent EVENT_PALLET_AFTER_GETTING_POKEBALLS
	SetEvent EVENT_GOT_SS_TICKET
	SetEvent EVENT_GOT_MUSIC_PLAYER

	; Unlock OldMan
	ld a, HS_LYING_OLD_MAN
	ld [wMissableObjectIndex], a
	predef HideObject
	ld a, HS_OLD_MAN
	ld [wMissableObjectIndex], a
	predef ShowObject
	ret

.unlockPostGameEvents
	; Uncomment to start in post game
;	SetEvent EVENT_ELITE_4_BEATEN
;	SetEvent EVENT_TRAINER_LVL_SCALING
;	SetEvent EVENT_ELITE_4_REMATCH_BEATEN
;	SetEvent EVENT_SS_ANNE_TOURNAMENT_BEATEN
;	SetEvent EVENT_GOT_BERSERK_ADN
;	SetEvent EVENT_MASTER_POKEMON
;	SetEvent EVENT_GOT_DIPLOMA
;	SetEvent EVENT_MEWTWO_ARMOR_KNOWLEDGE
;	SetEvent EVENT_GOT_HELIX_FOSSIL
;	SetEvent EVENT_BEAT_SAFFRON_SILPH_CO_GIOVANNI
;	SetEvent EVENT_SAFFRON_SILPH_CO_11_UNLOCKED_DOOR
;	SetEvent EVENT_COMPLETED_PHOTO_ALBUM
;	SetEvent EVENT_SS_ANNE_LEFT
	ret

.unlockGymEvents
	SetEvent EVENT_BEAT_BROCK
	SetEvent EVENT_BEAT_MISTY
	SetEvent EVENT_BEAT_LT_SURGE
	SetEvent EVENT_BEAT_ERIKA
	SetEvent EVENT_BEAT_KOGA
	SetEvent EVENT_BEAT_SABRINA
	SetEvent EVENT_BEAT_BLAINE
	SetEvent EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI
	ret

.unlockGymRematchEvents
	SetEvent EVENT_BEAT_BROCK_REMATCH
	SetEvent EVENT_BEAT_MISTY_REMATCH
	SetEvent EVENT_BEAT_LT_SURGE_REMATCH
	SetEvent EVENT_BEAT_ERIKA_REMATCH
	SetEvent EVENT_BEAT_KOGA_REMATCH
	SetEvent EVENT_BEAT_SABRINA_REMATCH
	SetEvent EVENT_BEAT_BLAINE_REMATCH
	SetEvent EVENT_BEAT_GIOVANNI_REMATCH
	ret

.unlockSpecial4
	; Set special flags
	ld a, [wBeatSpecial4Flags]
	set 0, a
	ld [wBeatSpecial4Flags], a
	ld a, [wBeatSpecial4Flags]
	set 1, a
	ld [wBeatSpecial4Flags], a
	ld a, [wBeatSpecial4Flags]
	set 3, a
	ld [wBeatSpecial4Flags], a
	ld a, [wBeatSpecial4Flags]
	set 4, a
	ld [wBeatSpecial4Flags], a
	ret

.unlockRematchGym
	; Set Gym Rematch flags
	ld a, [wBeatGymLeadersRematch]
	set 0, a
	ld [wBeatGymLeadersRematch], a
	ld a, [wBeatGymLeadersRematch]
	set 1, a
	ld [wBeatGymLeadersRematch], a
	ld a, [wBeatGymLeadersRematch]
	set 2, a
	ld [wBeatGymLeadersRematch], a
	ld a, [wBeatGymLeadersRematch]
	set 3, a
	ld [wBeatGymLeadersRematch], a
	ld a, [wBeatGymLeadersRematch]
	set 4, a
	ld [wBeatGymLeadersRematch], a
	ld [wBeatGymLeadersRematch], a
	ld a, [wBeatGymLeadersRematch]
	set 5, a
	ld [wBeatGymLeadersRematch], a
	ld a, [wBeatGymLeadersRematch]
	set 6, a
	ret

; Beware, make fixed stats that reset on PC, vitamins etc
.makeTeamShiny
	ld a, [wPartyCount]
	ld b, a
	ld hl, wPartyMon1DVs
	ld de, (wPartyMon2 - wPartyMon1) - 2
	ld a, $AA
.shinyDVsLoop
	ld [hli], a
	ld [hli], a
	add hl, de
	dec b
	jr nz, .shinyDVsLoop
	ret

DebugSetPokedexEntries:
	ld a, %11111111
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

DebugItemsList:
; Important
	; Usable
	db BICYCLE, 1
	db ITEMFINDER, 1
	db POKE_FLUTE, 1
	db OLD_ROD, 1
	db GOOD_ROD, 1
	db SUPER_ROD, 1
	db PHOTO_ALBUM, 1
	db MUSIC_PLAYER, 1
	db TOWN_MAP, 1
	; Passive
	db EXP_ALL, 1
	db EXP_CATCH_UP, 1
	db SURFBOARD, 1
	db COIN_CASE, 1
	db SILPH_SCOPE, 1
	; To give
	db OLD_AMBER, 1
	db DOME_FOSSIL, 1
	db HELIX_FOSSIL, 1
	; Quest
	db SECRET_KEY, 1
	db CARD_KEY, 1
	db LIFT_KEY, 1
	db S_S_TICKET, 1
	db GOLD_TEETH, 1
	db OAKS_PARCEL, 1
	db BIKE_VOUCHER, 1
; Utility
	db ESCAPE_ROPE, 99
	db REPEL, 99
	db SUPER_REPEL, 99
	db MAX_REPEL, 99
	db RARE_CANDY, 99
	db PP_UP, 99
	db HP_UP, 99
	db PROTEIN, 99
	db IRON, 99
	db CARBOS, 99
	db CALCIUM, 99
	db ZINC, 99
	db BERSERK_ADN, 99
	db M_GENE, 99
	db LEAF_STONE, 99
	db FIRE_STONE, 99
	db THUNDER_STONE, 99
	db WATER_STONE, 99
	db MOON_STONE, 99
	db SOUL_STONE, 99
	db MIST_STONE, 99
	db METAL_COAT, 99
	db NUGGET, 99
; Medic
	db POKE_BALL, 99
	db GREAT_BALL, 99
	db ULTRA_BALL, 99
	db MASTER_BALL, 99
	db POTION, 99
	db SUPER_POTION, 99
	db HYPER_POTION, 99
	db MAX_POTION, 99
	db FULL_RESTORE, 99
	db FRESH_WATER, 99
	db SODA_POP, 99
	db LEMONADE, 99
	db REVIVE, 99
	db MAX_REVIVE, 99
	db ANTIDOTE, 99
	db BURN_HEAL, 99
	db ICE_HEAL, 99
	db AWAKENING, 99
	db PARLYZ_HEAL, 99
	db FULL_HEAL, 99
	db ETHER, 99
	db MAX_ETHER, 99
	db ELIXER, 99
	db MAX_ELIXER, 99
	db X_ACCURACY, 99
	db X_ATTACK, 99
	db X_DEFEND, 99
	db X_SPEED, 99
	db X_SP_ATK, 99
	db X_SP_DEF, 99
	db GUARD_SPEC, 99
	db DIRE_HIT, 99
	db POKE_DOLL, 99
; HM/TM
	db HM01_CUT, 1
	db HM02_FLY, 1
	db HM03_SURF, 1
	db HM04_STRENGTH, 1
	db HM05_FLASH, 1
	db HM06_DIG, 1
	db HM07_TELEPORT, 1
	db TM01_MEGA_PUNCH, 99
	db TM02_RAZOR_WIND, 99
	db TM03_SWORDS_DANCE, 99
	db TM04_FLAMETHROWER, 99
	db TM05_MEGA_KICK, 99
	db TM06_TOXIC, 99
	db TM07_HORN_DRILL, 99
	db TM08_BODY_SLAM, 99
	db TM09_TAKE_DOWN, 99
	db TM10_DOUBLE_EDGE, 99
	db TM11_BUBBLEBEAM, 99
	db TM12_WATER_GUN, 99
	db TM13_ICE_BEAM, 99
	db TM14_BLIZZARD, 99
	db TM15_HYPER_BEAM, 99
	db TM16_PAY_DAY, 99
	db TM17_SUBMISSION, 99
	db TM18_COUNTER, 99
	db TM19_SEISMIC_TOSS, 99
	db TM20_X_SCISSOR, 99
	db TM21_MEGA_DRAIN, 99
	db TM22_SOLARBEAM, 99
	db TM23_DRAGON_RAGE, 99
	db TM24_THUNDERBOLT, 99
	db TM25_THUNDER, 99
	db TM26_EARTHQUAKE, 99
	db TM27_FISSURE, 99
	db TM28_SHOCK_WAVE, 99
	db TM29_PSYCHIC_M, 99
	db TM30_WHIRLWIND, 99
	db TM31_MIMIC, 99
	db TM32_DOUBLE_TEAM, 99
	db TM33_REFLECT, 99
	db TM34_BIDE, 99
	db TM35_METRONOME, 99
	db TM36_SELFDESTRUCT, 99
	db TM37_SLUDGE_BOMB, 99
	db TM38_FIRE_BLAST, 99
	db TM39_SWIFT, 99
	db TM40_SKULL_BASH, 99
	db TM41_GIGA_DRAIN, 99
	db TM42_SHADOW_BALL, 99
	db TM43_SKY_ATTACK, 99
	db TM44_REST, 99
	db TM45_THUNDER_WAVE, 99
	db TM46_DARK_PULSE, 99
	db TM47_EXPLOSION, 99
	db TM48_ROCK_SLIDE, 99
	db TM49_TRI_ATTACK, 99
	db TM50_SUBSTITUTE, 99
	db -1 ; end

DebugUnusedList:
	db -1 ; end
ELSE
	ret
ENDC
