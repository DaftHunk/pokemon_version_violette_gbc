; item ball indexes
; item balls are the item sprites picked up from the ground
; they are never (de)activated in a map's script,
; so they have their own flags (wItemBallFlags) and list (wItemBallList)
; add new item balls at the end of this list (max $7F)

const_value = 0

	const HS_ROUTE_2_ITEM_1                    ; 00
	const HS_ROUTE_2_ITEM_2                    ; 01
	const HS_ROUTE_4_ITEM                      ; 02
	const HS_ROUTE_9_ITEM                      ; 03
	const HS_ROUTE_12_ITEM_1                   ; 04
	const HS_ROUTE_12_ITEM_2                   ; 05
	const HS_ROUTE_15_ITEM                     ; 06
	const HS_ROUTE_24_ITEM                     ; 07
	const HS_ROUTE_25_ITEM                     ; 08
	const HS_VIRIDIAN_GYM_ITEM                 ; 09
	const HS_CERULEAN_CAVE_1F_ITEM_1           ; 0A
	const HS_CERULEAN_CAVE_1F_ITEM_2           ; 0B
	const HS_CERULEAN_CAVE_1F_ITEM_3           ; 0C
	const HS_LAVENDER_POKEMON_TOWER_3F_ITEM    ; 0D
	const HS_LAVENDER_POKEMON_TOWER_4F_ITEM_1  ; 0E
	const HS_LAVENDER_POKEMON_TOWER_4F_ITEM_2  ; 0F
	const HS_LAVENDER_POKEMON_TOWER_4F_ITEM_3  ; 10
	const HS_LAVENDER_POKEMON_TOWER_5F_ITEM    ; 11
	const HS_LAVENDER_POKEMON_TOWER_6F_ITEM_1  ; 12
	const HS_LAVENDER_POKEMON_TOWER_6F_ITEM_2  ; 13
	const HS_FUCHSIA_WARDENS_HOUSE_ITEM        ; 14
	const HS_CINNABAR_MANSION_1F_ITEM_1        ; 15
	const HS_CINNABAR_MANSION_1F_ITEM_2        ; 16
	const HS_POWER_PLANT_1F_ITEM_1             ; 17
	const HS_POWER_PLANT_1F_ITEM_2             ; 18
	const HS_POWER_PLANT_1F_ITEM_3             ; 19
	const HS_POWER_PLANT_1F_ITEM_4             ; 1A
	const HS_POWER_PLANT_1F_ITEM_5             ; 1B
	const HS_POWER_PLANT_1F_ITEM_6             ; 1C
	const HS_VICTORY_ROAD_2F_ITEM_1            ; 1D
	const HS_VICTORY_ROAD_2F_ITEM_2            ; 1E
	const HS_VICTORY_ROAD_2F_ITEM_3            ; 1F
	const HS_VICTORY_ROAD_2F_ITEM_4            ; 20
	const HS_VIRIDIAN_FOREST_ITEM_1            ; 21
	const HS_VIRIDIAN_FOREST_ITEM_2            ; 22
	const HS_VIRIDIAN_FOREST_ITEM_3            ; 23
	const HS_MT_MOON_1F_ITEM_1                 ; 24
	const HS_MT_MOON_1F_ITEM_2                 ; 25
	const HS_MT_MOON_1F_ITEM_3                 ; 26
	const HS_MT_MOON_1F_ITEM_4                 ; 27
	const HS_MT_MOON_1F_ITEM_5                 ; 28
	const HS_MT_MOON_1F_ITEM_6                 ; 29
	const HS_MT_MOON_B2F_ITEM_1                ; 2A
	const HS_MT_MOON_B2F_ITEM_2                ; 2B
	const HS_SS_ANNE_1F_ROOMS_ITEM             ; 2C
	const HS_SS_ANNE_2F_ROOMS_ITEM_1           ; 2D
	const HS_SS_ANNE_2F_ROOMS_ITEM_2           ; 2E
	const HS_SS_ANNE_B1F_ROOMS_ITEM_1          ; 2F
	const HS_SS_ANNE_B1F_ROOMS_ITEM_2          ; 30
	const HS_SS_ANNE_B1F_ROOMS_ITEM_3          ; 31
	const HS_VICTORY_ROAD_3F_ITEM_1            ; 32
	const HS_VICTORY_ROAD_3F_ITEM_2            ; 33
	const HS_ROCKET_HIDEOUT_B1F_ITEM_1         ; 34
	const HS_ROCKET_HIDEOUT_B1F_ITEM_2         ; 35
	const HS_ROCKET_HIDEOUT_B2F_ITEM_1         ; 36
	const HS_ROCKET_HIDEOUT_B2F_ITEM_2         ; 37
	const HS_ROCKET_HIDEOUT_B2F_ITEM_3         ; 38
	const HS_ROCKET_HIDEOUT_B2F_ITEM_4         ; 39
	const HS_ROCKET_HIDEOUT_B3F_ITEM_1         ; 3A
	const HS_ROCKET_HIDEOUT_B3F_ITEM_2         ; 3B
	const HS_ROCKET_HIDEOUT_B4F_ITEM_1         ; 3C
	const HS_ROCKET_HIDEOUT_B4F_ITEM_2         ; 3D
	const HS_ROCKET_HIDEOUT_B4F_ITEM_3         ; 3E
	const HS_SAFFRON_SILPH_CO_3F_ITEM          ; 3F
	const HS_SAFFRON_SILPH_CO_4F_ITEM_1        ; 40
	const HS_SAFFRON_SILPH_CO_4F_ITEM_2        ; 41
	const HS_SAFFRON_SILPH_CO_4F_ITEM_3        ; 42
	const HS_SAFFRON_SILPH_CO_5F_ITEM_1        ; 43
	const HS_SAFFRON_SILPH_CO_5F_ITEM_2        ; 44
	const HS_SAFFRON_SILPH_CO_5F_ITEM_3        ; 45
	const HS_SAFFRON_SILPH_CO_6F_ITEM_1        ; 46
	const HS_SAFFRON_SILPH_CO_6F_ITEM_2        ; 47
	const HS_SAFFRON_SILPH_CO_7F_ITEM_1        ; 48
	const HS_SAFFRON_SILPH_CO_7F_ITEM_2        ; 49
	const HS_SAFFRON_SILPH_CO_10F_ITEM_1       ; 4A
	const HS_SAFFRON_SILPH_CO_10F_ITEM_2       ; 4B
	const HS_SAFFRON_SILPH_CO_10F_ITEM_3       ; 4C
	const HS_CINNABAR_MANSION_2F_ITEM          ; 4D
	const HS_CINNABAR_MANSION_3F_ITEM_1        ; 4E
	const HS_CINNABAR_MANSION_3F_ITEM_2        ; 4F
	const HS_CINNABAR_MANSION_B1F_ITEM_1       ; 50
	const HS_CINNABAR_MANSION_B1F_ITEM_2       ; 51
	const HS_CINNABAR_MANSION_B1F_ITEM_3       ; 52
	const HS_CINNABAR_MANSION_B1F_ITEM_4       ; 53
	const HS_CINNABAR_MANSION_B1F_ITEM_5       ; 54
	const HS_SAFARI_ZONE_EAST_ITEM_1           ; 55
	const HS_SAFARI_ZONE_EAST_ITEM_2           ; 56
	const HS_SAFARI_ZONE_EAST_ITEM_3           ; 57
	const HS_SAFARI_ZONE_EAST_ITEM_4           ; 58
	const HS_SAFARI_ZONE_NORTH_ITEM_1          ; 59
	const HS_SAFARI_ZONE_NORTH_ITEM_2          ; 5A
	const HS_SAFARI_ZONE_WEST_ITEM_1           ; 5B
	const HS_SAFARI_ZONE_WEST_ITEM_2           ; 5C
	const HS_SAFARI_ZONE_WEST_ITEM_3           ; 5D
	const HS_SAFARI_ZONE_WEST_ITEM_4           ; 5E
	const HS_SAFARI_ZONE_CENTER_ITEM           ; 5F
	const HS_CERULEAN_CAVE_2F_ITEM_1           ; 60
	const HS_CERULEAN_CAVE_2F_ITEM_2           ; 61
	const HS_CERULEAN_CAVE_2F_ITEM_3           ; 62
	const HS_CERULEAN_CAVE_B1F_ITEM_1          ; 63
	const HS_CERULEAN_CAVE_B1F_ITEM_2          ; 64
	const HS_VICTORY_ROAD_1F_ITEM_1            ; 65
	const HS_VICTORY_ROAD_1F_ITEM_2            ; 66
	const HS_MUSEUM_TM12                       ; 67 ;joenote - moving water gun here
	const HS_VOLCANO_1F_ITEM_1                 ; 68
	const HS_VOLCANO_1F_ITEM_2                 ; 69
	const HS_VOLCANO_B1F_ITEM_1                ; 6A
	const HS_VOLCANO_B1F_ITEM_2                ; 6B
	const HS_VOLCANO_B1F_ITEM_3                ; 6C
	const HS_SEAFOAM_ISLANDS_B3F_ITEM_1        ; 6D
	const HS_MT_MOON_SQUARE_ITEM_1             ; 6E
	const HS_CINNABAR_MANSION_B1F_ITEM_6       ; 6F
	const HS_HIDDEN_VILLAGE_ITEM_1             ; 70
	const HS_HIDDEN_VILLAGE_ITEM_2             ; 71
	const HS_CERULEAN_CAPE                     ; 72
	                                           ; 73
	                                           ; 74
	                                           ; 75
	                                           ; 76
	                                           ; 77
	                                           ; 78
	                                           ; 79
	                                           ; 7A
	                                           ; 7B
	                                           ; 7C
	                                           ; 7D
	                                           ; 7E
	                                           ; 7F
