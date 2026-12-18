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

	call .unlockBadges

	call SetDebugNewGameParty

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
	call .unlockGymEvents
	call .unlockGymRematchEvents
	call .unlockSpecial4
	call .unlockRematchGym
	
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
	ld b, wMovedexSeenEnd - wMovedexSeen
	call DebugSetPokedexEntries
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
	SetEvent EVENT_BEAT_SABRINA
	SetEvent EVENT_BEAT_ERIKA
	SetEvent EVENT_BEAT_KOGA
	SetEvent EVENT_BEAT_BLAINE
	SetEvent EVENT_BEAT_VIRIDIAN_GYM_GIOVANNI
	ret

.unlockGymRematchEvents
	SetEvent EVENT_BEAT_BROCK_REMATCH
	SetEvent EVENT_BEAT_MISTY_REMATCH
	SetEvent EVENT_BEAT_LT_SURGE_REMATCH
	SetEvent EVENT_BEAT_SABRINA_REMATCH
	SetEvent EVENT_BEAT_ERIKA_REMATCH
	SetEvent EVENT_BEAT_KOGA_REMATCH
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
	db PHOTO_ALBUM, 1
	db SURFBOARD, 1
	db ITEMFINDER, 1
	db MAX_REVIVE, 99
	db MAX_ELIXER, 99
	db BICYCLE, 1
	db FULL_RESTORE, 99
	db FULL_HEAL, 99
	db ESCAPE_ROPE, 99
	db RARE_CANDY, 99
	db MASTER_BALL, 99
	db FIRE_STONE, 1
	db LEAF_STONE, 1
	db WATER_STONE, 1
	db THUNDER_STONE, 1
	db MOON_STONE, 1
	db MIST_STONE, 1
	db METAL_COAT, 1
	db SECRET_KEY, 1
	db CARD_KEY, 1
	db S_S_TICKET, 1
	db LIFT_KEY, 1
	db SILPH_SCOPE, 1
	db POKE_DOLL, 1
	db POKE_FLUTE, 1
	db -1 ; end

DebugUnusedList:
	db -1 ; end
ELSE
	ret
ENDC
