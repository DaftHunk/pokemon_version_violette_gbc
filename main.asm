INCLUDE "constants.asm"

NPC_SPRITES_1 EQU $4
NPC_SPRITES_2 EQU $5

GFX EQU $4

PICS_1 EQU $2F
PICS_2 EQU $A
PICS_3 EQU $B
PICS_4 EQU $C
PICS_5 EQU $D
PICS_6 EQU $30
PICS_7 EQU $31

INCLUDE "home.asm"


SECTION "bank1",ROMX,BANK[$1]

INCLUDE "data/maps/facing.asm"

INCLUDE "engine/black_out.asm"

INCLUDE "engine/battle/safari_zone.asm"

INCLUDE "engine/titlescreen.asm"
INCLUDE "engine/load_mon_data.asm"

INCLUDE "engine/overworld/oam.asm"
INCLUDE "engine/oam_dma.asm"

INCLUDE "engine/print_waiting_text.asm"

INCLUDE "engine/overworld/map_sprite_functions1.asm"

INCLUDE "engine/overworld/item.asm"
INCLUDE "engine/overworld/movement.asm"

INCLUDE "engine/cable_club.asm"

INCLUDE "engine/menu/main_menu.asm"

INCLUDE "engine/oak_speech.asm"

INCLUDE "engine/special_warps.asm"

INCLUDE "engine/menu/naming_screen.asm"

INCLUDE "engine/oak_speech2.asm"

INCLUDE "engine/subtract_paid_money.asm"

INCLUDE "engine/menu/swap_items.asm"

INCLUDE "engine/overworld/pokemart.asm"

INCLUDE "engine/overworld/pokecenter.asm"

INCLUDE "engine/overworld/set_blackout_map.asm"

INCLUDE "engine/display_text_id_init.asm"
INCLUDE "engine/menu/draw_start_menu.asm"

INCLUDE "engine/overworld/cable_club_npc.asm"

INCLUDE "engine/menu/text_box.asm"

INCLUDE "engine/battle/moveEffects/drain_hp_effect.asm"

INCLUDE "engine/menu/players_pc.asm"

INCLUDE "engine/remove_pokemon.asm"

INCLUDE "engine/display_pokedex.asm"

SECTION "bank3",ROMX,BANK[$3]

INCLUDE "engine/joypad.asm"

INCLUDE "data/maps/map_songs.asm"

INCLUDE "data/maps/map_header_banks.asm"

INCLUDE "engine/overworld/clear_variables.asm"
INCLUDE "engine/overworld/player_state.asm"
INCLUDE "engine/overworld/poison.asm"
INCLUDE "engine/overworld/tileset_header.asm"
INCLUDE "engine/overworld/daycare_exp.asm"

INCLUDE "data/maps/hide_show_data.asm"
INCLUDE "data/maps/item_ball_data.asm"

INCLUDE "engine/overworld/field_move_messages.asm"

INCLUDE "engine/items/inventory.asm"

INCLUDE "engine/overworld/wild_mons.asm"

INCLUDE "engine/items/items.asm"

INCLUDE "engine/overworld/update_map.asm"
INCLUDE "engine/overworld/cut.asm"
INCLUDE "engine/overworld/missable_objects.asm"
INCLUDE "engine/overworld/push_boulder.asm"

INCLUDE "engine/add_mon.asm"
INCLUDE "engine/flag_action.asm"
INCLUDE "engine/heal_party.asm"
INCLUDE "engine/bcd.asm"
INCLUDE "engine/init_player_data.asm"
INCLUDE "engine/get_bag_item_quantity.asm"
INCLUDE "engine/pathfinding.asm"
INCLUDE "engine/hp_bar.asm"
INCLUDE "engine/hidden_object_functions3.asm"

SECTION "NPC Sprites 1", ROMX, BANK[NPC_SPRITES_1]

OakAideSprite:         INCBIN "gfx/sprites/oak_aide.2bpp"
RockerSprite:          INCBIN "gfx/sprites/rocker.2bpp"
SwimmerSprite:         INCBIN "gfx/sprites/swimmer.2bpp"
WhitePlayerSprite:     INCBIN "gfx/sprites/white_player.2bpp"
GymHelperSprite:       INCBIN "gfx/sprites/gym_helper.2bpp"
OldPersonSprite:       INCBIN "gfx/sprites/old_person.2bpp"
MartGuySprite:         INCBIN "gfx/sprites/mart_guy.2bpp"
FisherSprite:          INCBIN "gfx/sprites/fisher.2bpp"
OldMediumWomanSprite:  INCBIN "gfx/sprites/old_medium_woman.2bpp"
NurseSprite:           INCBIN "gfx/sprites/nurse.2bpp"
CableClubWomanSprite:  INCBIN "gfx/sprites/cable_club_woman.2bpp"
MrMasterballSprite:    INCBIN "gfx/sprites/mr_masterball.2bpp"
LaprasGiverSprite:     INCBIN "gfx/sprites/lapras_giver.2bpp"
WardenSprite:          INCBIN "gfx/sprites/warden.2bpp"
SsCaptainSprite:       INCBIN "gfx/sprites/ss_captain.2bpp"
Fisher2Sprite:         INCBIN "gfx/sprites/fisher2.2bpp"
BlackbeltSprite:       INCBIN "gfx/sprites/blackbelt.2bpp"
GuardSprite:           INCBIN "gfx/sprites/guard.2bpp"
BallSprite:            INCBIN "gfx/sprites/static_objects/ball.2bpp"
BoulderSprite:         INCBIN "gfx/sprites/static_objects/boulder.2bpp"
PaperSheetSprite:      INCBIN "gfx/sprites/static_objects/paper_sheet.2bpp"
BookMapDexSprite:      INCBIN "gfx/sprites/static_objects/book_map_dex.2bpp"
ClipboardSprite:       INCBIN "gfx/sprites/static_objects/clipboard.2bpp"
LyingOldManSprite:     INCBIN "gfx/sprites/static_objects/lying_old_man.2bpp"
RhyhornSprite:         INCBIN "gfx/sprites/static_objects/rhyhorn.2bpp"


SECTION "Graphics", ROMX, BANK[GFX]
PokemonLogoGraphics:            INCBIN "gfx/mainmenu/pokemon_logo.2bpp"
FontGraphics:                   INCBIN "gfx/tiles/font.1bpp"
FontGraphicsEnd:
ABTiles:                        INCBIN "gfx/tiles/AB.2bpp"
HpBarAndStatusGraphics:         INCBIN "gfx/tiles/hp_bar_and_status.2bpp"
HpBarAndStatusGraphicsEnd:
BattleHudTiles1:                INCBIN "gfx/tiles/battle_hud1.1bpp"
BattleHudTiles1End:
BattleHudTiles2:                INCBIN "gfx/tiles/battle_hud2.1bpp"
BattleHudTiles3:                INCBIN "gfx/tiles/battle_hud3.1bpp"
BattleHudTiles3End:

NintendoCopyrightLogoGraphics:  INCBIN "gfx/mainmenu/copyright.2bpp"

GamefreakLogoGraphics:          INCBIN "gfx/mainmenu/gamefreak.2bpp"
GamefreakLogoGraphicsEnd:
Unk9Graphic:                    INCBIN "gfx/tiles/unk_9.2bpp"
Unk9GraphicEnd:
TextBoxGraphics:                INCBIN "gfx/tiles/text_box.2bpp"
TextBoxGraphicsEnd:
PokedexTileGraphics:            INCBIN "gfx/tiles/pokedex.2bpp"
PokedexTileGraphicsEnd:
WorldMapTileGraphics:           INCBIN "gfx/tilemaps/town_map.2bpp"
WorldMapTileGraphicsEnd:
PlayerCharacterTitleGraphics:   INCBIN "gfx/mainmenu/player_title.2bpp"
PlayerCharacterTitleGraphicsEnd:


SECTION "Battle (bank 4)", ROMX, BANK[$4]

INCLUDE "engine/overworld/is_player_just_outside_map.asm"
INCLUDE "engine/menu/status_screen.asm"
INCLUDE "engine/menu/party_menu.asm"

INCLUDE "engine/turn_sprite.asm"
INCLUDE "engine/menu/start_sub_menus.asm"
INCLUDE "engine/items/tms.asm"
INCLUDE "engine/battle/end_of_battle.asm"
INCLUDE "engine/battle/wild_encounters.asm"
INCLUDE "engine/battle/moveEffects/recoil_effect.asm"
INCLUDE "engine/battle/moveEffects/conversion_effect.asm"
INCLUDE "engine/battle/moveEffects/haze_effect.asm"
INCLUDE "engine/battle/moveEffects/tri_attack_effect.asm"

INCLUDE "engine/battle/get_trainer_name.asm"
INCLUDE "engine/random.asm"


SECTION "NPC Sprites 2", ROMX, BANK[NPC_SPRITES_2]

RedCyclingSprite:     INCBIN "gfx/sprites/cycling.2bpp"
RedSprite:            INCBIN "gfx/sprites/red.2bpp"
BlueSprite:           INCBIN "gfx/sprites/blue.2bpp"
OakSprite:            INCBIN "gfx/sprites/oak.2bpp"
BugCatcherSprite:     INCBIN "gfx/sprites/bug_catcher.2bpp"
LassSprite:           INCBIN "gfx/sprites/lass.2bpp"
BlackHairBoy1Sprite:  INCBIN "gfx/sprites/black_hair_boy_1.2bpp"
LittleGirlSprite:     INCBIN "gfx/sprites/little_girl.2bpp"
FatBaldGuySprite:     INCBIN "gfx/sprites/fat_bald_guy.2bpp"
GamblerSprite:        INCBIN "gfx/sprites/gambler.2bpp"
BlackHairBoy2Sprite:  INCBIN "gfx/sprites/black_hair_boy_2.2bpp"
GirlSprite:           INCBIN "gfx/sprites/girl.2bpp"
HikerSprite:          INCBIN "gfx/sprites/hiker.2bpp"
FoulardWomanSprite:   INCBIN "gfx/sprites/foulard_woman.2bpp"
GentlemanSprite:      INCBIN "gfx/sprites/gentleman.2bpp"
DaisySprite:          INCBIN "gfx/sprites/daisy.2bpp"
BikerSprite:          INCBIN "gfx/sprites/biker.2bpp"
SailorSprite:         INCBIN "gfx/sprites/sailor.2bpp"
CookSprite:           INCBIN "gfx/sprites/cook.2bpp"
BikeShopGuySprite:    INCBIN "gfx/sprites/bike_shop_guy.2bpp"
MrFujiSprite:         INCBIN "gfx/sprites/mr_fuji.2bpp"
GiovanniSprite:       INCBIN "gfx/sprites/giovanni.2bpp"
RocketSprite:         INCBIN "gfx/sprites/rocket.2bpp"
MediumSprite:         INCBIN "gfx/sprites/medium.2bpp"
WaiterSprite:         INCBIN "gfx/sprites/waiter.2bpp"
MomGeishaSprite:      INCBIN "gfx/sprites/mom_geisha.2bpp"
BrunetteGirlSprite:   INCBIN "gfx/sprites/brunette_girl.2bpp"
LanceSprite:          INCBIN "gfx/sprites/lance.2bpp"
MomSprite:            INCBIN "gfx/sprites/mom.2bpp"
BaldingGuySprite:     INCBIN "gfx/sprites/balding_guy.2bpp"
YoungBoySprite:       INCBIN "gfx/sprites/young_boy.2bpp"
GameboyKidSprite:     INCBIN "gfx/sprites/gameboy_kid.2bpp"
AgathaSprite:         INCBIN "gfx/sprites/agatha.2bpp"
BrunoSprite:          INCBIN "gfx/sprites/bruno.2bpp"
LoreleiSprite:        INCBIN "gfx/sprites/lorelei.2bpp"
SurfingSprite:        INCBIN "gfx/sprites/surfing.2bpp"
DomeSprite:           INCBIN "gfx/sprites/static_objects/dome.2bpp"
PokedexSprite:        INCBIN "gfx/sprites/static_objects/pokedex.2bpp"
PokeballSprite:       INCBIN "gfx/sprites/static_objects/pokeball.2bpp"
MapSprite:            INCBIN "gfx/sprites/static_objects/map.2bpp"
CupSprite:            INCBIN "gfx/sprites/static_objects/cup.2bpp"
KoichiSprite:         INCBIN "gfx/sprites/koichi.2bpp"
FireFighterSprite:    INCBIN "gfx/sprites/firefighter.2bpp"
KeeperSprite:         INCBIN "gfx/sprites/keeper.2bpp"


SECTION "Battle (bank 5)", ROMX, BANK[$5]

INCLUDE "engine/load_pokedex_tiles.asm"
INCLUDE "engine/overworld/emotion_bubbles.asm"
INCLUDE "engine/evolve_trade.asm"
INCLUDE "engine/battle/moveEffects/substitute_effect.asm"
INCLUDE "engine/menu/pc.asm"


SECTION "bank6",ROMX,BANK[$6]

INCLUDE "data/maps/headers/Celadoncity.asm"
INCLUDE "data/maps/objects/Celadoncity.asm"
CeladonCityBlocks: INCBIN "maps/CeladonCity.blk"

INCLUDE "data/maps/headers/PalletTown.asm"
INCLUDE "data/maps/objects/PalletTown.asm"
PalletTownBlocks: INCBIN "maps/PalletTown.blk"

INCLUDE "data/maps/headers/ViridianCity.asm"
INCLUDE "data/maps/objects/ViridianCity.asm"
ViridianCityBlocks: INCBIN "maps/ViridianCity.blk"

INCLUDE "data/maps/headers/PewterCity.asm"
INCLUDE "data/maps/objects/PewterCity.asm"
PewterCityBlocks: INCBIN "maps/PewterCity.blk"

INCLUDE "data/maps/headers/CeruleanCity.asm"
INCLUDE "data/maps/objects/CeruleanCity.asm"
CeruleanCityBlocks: INCBIN "maps/CeruleanCity.blk"

INCLUDE "data/maps/headers/VermilionCity.asm"
INCLUDE "data/maps/objects/VermilionCity.asm"
VermilionCityBlocks: INCBIN "maps/VermilionCity.blk"

INCLUDE "data/maps/headers/FuchsiaCity.asm"
INCLUDE "data/maps/objects/FuchsiaCity.asm"
FuchsiaCityBlocks: INCBIN "maps/FuchsiaCity.blk"

INCLUDE "engine/play_time.asm"

INCLUDE "scripts/PalletTown.asm"
INCLUDE "scripts/ViridianCity.asm"
INCLUDE "scripts/PewterCity.asm"
INCLUDE "scripts/CeruleanCity.asm"
INCLUDE "scripts/VermilionCity.asm"
INCLUDE "scripts/CeladonCity.asm"
INCLUDE "scripts/FuchsiaCity.asm"

INCLUDE "data/maps/headers/PalletBluesHouse.asm"
INCLUDE "scripts/PalletBluesHouse.asm"
INCLUDE "data/maps/objects/PalletBluesHouse.asm"
BluesHouseBlocks: INCBIN "maps/PalletBluesHouse.blk"

INCLUDE "data/maps/headers/VermilionTradeHouse.asm"
INCLUDE "scripts/VermilionTradeHouse.asm"
INCLUDE "data/maps/objects/VermilionTradeHouse.asm"
VermilionHouse3Blocks: INCBIN "maps/VermilionTradeHouse.blk"

INCLUDE "data/maps/headers/IndigoPlateauLobby.asm"
INCLUDE "scripts/IndigoPlateauLobby.asm"
INCLUDE "data/maps/objects/IndigoPlateauLobby.asm"
IndigoPlateauLobbyBlocks: INCBIN "maps/IndigoPlateauLobby.blk"

INCLUDE "data/maps/headers/SaffronSilphCo4F.asm"
INCLUDE "scripts/SaffronSilphCo4F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo4F.asm"
SilphCo4Blocks: INCBIN "maps/SaffronSilphCo4F.blk"

INCLUDE "data/maps/headers/SaffronSilphCo5F.asm"
INCLUDE "scripts/SaffronSilphCo5F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo5F.asm"
SilphCo5Blocks: INCBIN "maps/SaffronSilphCo5F.blk"

INCLUDE "data/maps/headers/SaffronSilphCo6F.asm"
INCLUDE "scripts/SaffronSilphCo6F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo6F.asm"
SilphCo6Blocks: INCBIN "maps/SaffronSilphCo6F.blk"

INCLUDE "engine/overworld/npc_movement.asm"
INCLUDE "engine/overworld/doors.asm"
INCLUDE "engine/overworld/ledges.asm"

INCLUDE "data/maps/headers/CinnabarIsland.asm"
INCLUDE "scripts/CinnabarIsland.asm"
INCLUDE "data/maps/objects/CinnabarIsland.asm"
CinnabarIslandBlocks: INCBIN "maps/CinnabarIsland.blk"

INCLUDE "data/maps/headers/Lighthouse.asm"
INCLUDE "scripts/Lighthouse.asm"
INCLUDE "data/maps/objects/Lighthouse.asm"
LighthouseBlocks: INCBIN "maps/Lighthouse.blk"


SECTION "bank7",ROMX,BANK[$7]

INCLUDE "data/maps/headers/Route1.asm"
INCLUDE "data/maps/objects/Route1.asm"
Route1Blocks: INCBIN "maps/Route1.blk"

UndergroundPathEntranceRoute8Blocks: INCBIN "maps/UndergroundPathRoute8.blk"

OaksLabBlocks: INCBIN "maps/PalletOaksLab.blk"

; Houses with default layout
Route16HouseBlocks:
Route2HouseBlocks:
SaffronPidgeyHouseBlocks:
SaffronMrPsyHouseBlocks:
LavenderNameRaterBlocks:
CeruleanTradeHouseBlocks:
PewterSpeechHouseBlocks: INCBIN "maps/Route16FlyHouse.blk"

; Houses with Photo Frame
LavenderFujisHouseBlocks:
LavenderCuboneHouseBlocks:
ViridianNicknameHouseBlocks:
VermilionPidgeyHouseBlocks:
PewterNidoranHouseBlocks: INCBIN "maps/PewterNidoranHouse.blk"

CeladonMansionRoofHouseBlocks: INCBIN "maps/CeladonMansionRoofHouse.blk"

CeladonSchoolBlocks:
ViridianSchoolBlocks: INCBIN "maps/CeladonSchool.blk"

CeruleanHouseTrashedBlocks: INCBIN "maps/CeruleanTrashedHouse.blk"

DiglettsCaveEntranceRoute11Blocks:
DiglettsCaveRoute2Blocks: INCBIN "maps/DiglettsCaveRoute11.blk"

INCLUDE "text/monster_names.asm"

INCLUDE "engine/clear_save.asm"

INCLUDE "engine/predefs7.asm"

INCLUDE "scripts/Route1.asm"

INCLUDE "data/maps/headers/PalletOaksLab.asm"
INCLUDE "scripts/PalletOaksLab.asm"
INCLUDE "data/maps/objects/PalletOaksLab.asm"

INCLUDE "data/maps/headers/ViridianMart.asm"
INCLUDE "scripts/ViridianMart.asm"
INCLUDE "data/maps/objects/ViridianMart.asm"
ViridianMartBlocks: INCBIN "maps/ViridianMart.blk"

INCLUDE "data/maps/headers/ViridianSchool.asm"
INCLUDE "scripts/ViridianSchool.asm"
INCLUDE "data/maps/objects/ViridianSchool.asm"

INCLUDE "data/maps/headers/CeladonSchool.asm"
INCLUDE "scripts/CeladonSchool.asm"
INCLUDE "data/maps/objects/CeladonSchool.asm"

INCLUDE "data/maps/headers/ViridianNicknameHouse.asm"
INCLUDE "scripts/ViridianNicknameHouse.asm"
INCLUDE "data/maps/objects/ViridianNicknameHouse.asm"

INCLUDE "data/maps/headers/PewterNidoranHouse.asm"
INCLUDE "scripts/PewterNidoranHouse.asm"
INCLUDE "data/maps/objects/PewterNidoranHouse.asm"

INCLUDE "data/maps/headers/PewterSpeechHouse.asm"
INCLUDE "scripts/PewterSpeechHouse.asm"
INCLUDE "data/maps/objects/PewterSpeechHouse.asm"

INCLUDE "data/maps/headers/CeruleanTrashedHouse.asm"
INCLUDE "scripts/CeruleanTrashedHouse.asm"
INCLUDE "data/maps/objects/CeruleanTrashedHouse.asm"

INCLUDE "data/maps/headers/CeruleanTradeHouse.asm"
INCLUDE "scripts/CeruleanTradeHouse.asm"
INCLUDE "data/maps/objects/CeruleanTradeHouse.asm"

INCLUDE "data/maps/headers/CeruleanBikeShop.asm"
INCLUDE "scripts/CeruleanBikeShop.asm"
INCLUDE "data/maps/objects/CeruleanBikeShop.asm"
BikeShopBlocks: INCBIN "maps/CeruleanBikeShop.blk"

INCLUDE "data/maps/headers/LavenderFujisHouse.asm"
INCLUDE "scripts/LavenderFujisHouse.asm"
INCLUDE "data/maps/objects/LavenderFujisHouse.asm"

INCLUDE "data/maps/headers/LavenderCuboneHouse.asm"
INCLUDE "scripts/LavenderCuboneHouse.asm"
INCLUDE "data/maps/objects/LavenderCuboneHouse.asm"

INCLUDE "data/maps/headers/LavenderNameRatersHouse.asm"
INCLUDE "scripts/LavenderNameRatersHouse.asm"
INCLUDE "data/maps/objects/LavenderNameRatersHouse.asm"

INCLUDE "data/maps/headers/VermilionPidgeyHouse.asm"
INCLUDE "scripts/VermilionPidgeyHouse.asm"
INCLUDE "data/maps/objects/VermilionPidgeyHouse.asm"

INCLUDE "data/maps/headers/VermilionDock.asm"
INCLUDE "scripts/VermilionDock.asm"
INCLUDE "data/maps/objects/VermilionDock.asm"
VermilionDockBlocks: INCBIN "maps/VermilionDock.blk"

INCLUDE "data/maps/headers/CeladonMansionRoofHouse.asm"
INCLUDE "scripts/CeladonMansionRoofHouse.asm"
INCLUDE "data/maps/objects/CeladonMansionRoofHouse.asm"

INCLUDE "data/maps/headers/FuchsiaMart.asm"
INCLUDE "scripts/FuchsiaMart.asm"
INCLUDE "data/maps/objects/FuchsiaMart.asm"
FuchsiaMartBlocks: INCBIN "maps/FuchsiaMart.blk"

INCLUDE "data/maps/headers/SaffronPidgeyHouse.asm"
INCLUDE "scripts/SaffronPidgeyHouse.asm"
INCLUDE "data/maps/objects/SaffronPidgeyHouse.asm"

;joenote - adding Mateo's move relearner/deleter files
INCLUDE "scripts/move_deleter.asm"
INCLUDE "scripts/move_relearner.asm"

INCLUDE "data/maps/headers/SaffronMrPsychicsHouse.asm"
INCLUDE "scripts/SaffronMrPsychicsHouse.asm"
INCLUDE "data/maps/objects/SaffronMrPsychicsHouse.asm"

INCLUDE "data/maps/headers/DiglettsCaveRoute2.asm"
INCLUDE "scripts/DiglettsCaveRoute2.asm"
INCLUDE "data/maps/objects/DiglettsCaveRoute2.asm"

INCLUDE "data/maps/headers/Route2TradeHouse.asm"
INCLUDE "scripts/Route2TradeHouse.asm"
INCLUDE "data/maps/objects/Route2TradeHouse.asm"

INCLUDE "data/maps/headers/Route5Gate.asm"
INCLUDE "scripts/Route5Gate.asm"
INCLUDE "data/maps/objects/Route5Gate.asm"
Route5GateBlocks: INCBIN "maps/Route5Gate.blk"

INCLUDE "data/maps/headers/Route6Gate.asm"
INCLUDE "scripts/Route6Gate.asm"
INCLUDE "data/maps/objects/Route6Gate.asm"
Route6GateBlocks: INCBIN "maps/Route6Gate.blk"

INCLUDE "data/maps/headers/Route7Gate.asm"
INCLUDE "scripts/Route7Gate.asm"
INCLUDE "data/maps/objects/Route7Gate.asm"
Route7GateBlocks: INCBIN "maps/Route7Gate.blk"

INCLUDE "data/maps/headers/Route8Gate.asm"
INCLUDE "scripts/Route8Gate.asm"
INCLUDE "data/maps/objects/Route8Gate.asm"
Route8GateBlocks: INCBIN "maps/Route8Gate.blk"

INCLUDE "data/maps/headers/UndergroundPathRoute8.asm"
INCLUDE "scripts/UndergroundPathRoute8.asm"
INCLUDE "data/maps/objects/UndergroundPathRoute8.asm"

INCLUDE "data/maps/headers/PowerPlant1F.asm"
INCLUDE "scripts/PowerPlant1F.asm"
INCLUDE "data/maps/objects/PowerPlant1F.asm"
PowerPlantBlocks: INCBIN "maps/PowerPlant1F.blk"

INCLUDE "data/maps/headers/PowerPlant2F.asm"
INCLUDE "scripts/PowerPlant2F.asm"
INCLUDE "data/maps/objects/PowerPlant2F.asm"
PowerPlant1FBlocks: INCBIN "maps/PowerPlant2F.blk"

INCLUDE "data/maps/headers/DiglettsCaveRoute11.asm"
INCLUDE "scripts/DiglettsCaveRoute11.asm"
INCLUDE "data/maps/objects/DiglettsCaveRoute11.asm"

INCLUDE "data/maps/headers/Route16FlyHouse.asm"
INCLUDE "scripts/Route16FlyHouse.asm"
INCLUDE "data/maps/objects/Route16FlyHouse.asm"

INCLUDE "data/maps/headers/BillsHouse.asm"
INCLUDE "scripts/BillsHouse.asm"
INCLUDE "data/maps/objects/BillsHouse.asm"
BillsHouseBlocks: INCBIN "maps/BillsHouse.blk"

INCLUDE "data/maps/headers/BillsGarden.asm"
INCLUDE "scripts/BillsGarden.asm"
INCLUDE "data/maps/objects/BillsGarden.asm"
BillsGardenBlocks: INCBIN "maps/BillsGarden.blk"

INCLUDE "data/maps/headers/ForgottenPassage.asm"
INCLUDE "data/maps/headers/RuggedRoad.asm"
INCLUDE "data/maps/headers/UndergroundPathWestEastCasino.asm"
INCLUDE "data/maps/headers/ForgottenTownHouses.asm"
INCLUDE "data/maps/headers/SaffronUniversity.asm"
INCLUDE "data/maps/headers/ForgottenDungeon1F.asm"
INCLUDE "data/maps/headers/ForgottenDungeonB1F.asm"
INCLUDE "data/maps/headers/ForgottenDungeonRoof.asm"
INCLUDE "data/maps/headers/NoisyForest.asm"

INCLUDE "engine/menu/oaks_pc.asm"

INCLUDE "engine/hidden_object_functions7.asm"

INCLUDE "engine/debug/debug_menu.asm"
INCLUDE "engine/debug/debug_party.asm"

SECTION "Battle (bank 9)", ROMX, BANK[$9]
INCLUDE "engine/battle/print_type.asm"
INCLUDE "engine/battle/moveEffects/focus_energy_effect.asm"

;bank A stuff
INCLUDE "engine/battle/moveEffects/leech_seed_effect.asm"

;bank B stuff
INCLUDE "engine/battle/moveEffects/mist_effect.asm"
INCLUDE "engine/battle/moveEffects/one_hit_ko_effect.asm"

;moved out of bankF (bank was full)
INCLUDE "engine/battle/moveEffects/bide_effect.asm"
INCLUDE "engine/battle/moveEffects/thrash_petal_dance_effect.asm"
INCLUDE "engine/battle/moveEffects/two_to_five_attacks_effect.asm"
INCLUDE "engine/battle/moveEffects/charge_effect.asm"

;bank C stuff
INCLUDE "engine/battle/display_effectiveness.asm"
TrainerInfoTextBoxTileGraphics:  INCBIN "gfx/tiles/trainer_info.2bpp"
TrainerInfoTextBoxTileGraphicsEnd:
CircleTile:                      INCBIN "gfx/tiles/circle_tile.2bpp"
BadgeNumbersTileGraphics:        INCBIN "gfx/tiles/badge_numbers.2bpp"
INCLUDE "engine/items/tmhm.asm"
INCLUDE "engine/battle/scale_sprites.asm"
INCLUDE "engine/battle/moveEffects/pay_day_effect.asm"
INCLUDE "engine/game_corner_slots2.asm"

;bank D stuff
INCLUDE "engine/titlescreen2.asm"
INCLUDE "engine/battle/link_battle_versus_text.asm"
INCLUDE "engine/slot_machine.asm"
INCLUDE "engine/overworld/pewter_guys.asm"
INCLUDE "engine/multiply_divide.asm"
INCLUDE "engine/game_corner_slots.asm"


SECTION "bankE",ROMX,BANK[$E]

INCLUDE "data/moves/moves.asm"
BaseStats: INCLUDE "data/pokemons/base_stats.asm"
INCLUDE "engine/battle/scroll_draw_trainer_pic.asm"
INCLUDE "engine/battle/trainer_ai.asm"
INCLUDE "engine/battle/moveEffects/heal_effect.asm"
INCLUDE "engine/battle/moveEffects/transform_effect.asm"
INCLUDE "engine/battle/moveEffects/reflect_light_screen_effect.asm"
INCLUDE "engine/battle/moveEffects/trapping_effect.asm"
INCLUDE "engine/intro.asm"


SECTION "bankF",ROMX,BANK[$F]

INCLUDE "engine/battle/core.asm"
INCLUDE "engine/battle/effects.asm"


SECTION "bank10",ROMX,BANK[$10]

INCLUDE "engine/menu/pokedex.asm"
INCLUDE "engine/trade.asm"
INCLUDE "engine/trade2.asm"
INCLUDE "engine/menu/movedex.asm"
INCLUDE "data/moves/movedex_type_palettes.asm"
INCLUDE "data/pokemons/cries.asm"


SECTION "bank11",ROMX,BANK[$11]

INCLUDE "data/maps/headers/LavenderTown.asm"
INCLUDE "data/maps/objects/LavenderTown.asm"
LavenderTownBlocks: INCBIN "maps/LavenderTown.blk"

INCLUDE "data/maps/headers/ForgottenTown.asm"
INCLUDE "scripts/ForgottenTown.asm"
INCLUDE "data/maps/objects/ForgottenTown.asm"
ForgottenTownBlocks: INCBIN "maps/ForgottenTown.blk"

ViridianPokecenterBlocks: INCBIN "maps/ViridianPokecenter.blk"

SafariZoneRestHouse1Blocks:
SafariZoneRestHouse2Blocks:
SafariZoneRestHouse3Blocks:
SafariZoneRestHouse4Blocks: INCBIN "maps/SafariZoneCenterRestHouse.blk"

INCLUDE "scripts/LavenderTown.asm"

INCLUDE "engine/pokedex_rating.asm"

INCLUDE "data/maps/headers/ViridianPokecenter.asm"
INCLUDE "scripts/ViridianPokecenter.asm"
INCLUDE "data/maps/objects/ViridianPokecenter.asm"

INCLUDE "data/maps/headers/CinnabarMansion1F.asm"
INCLUDE "scripts/CinnabarMansion1F.asm"
INCLUDE "data/maps/objects/CinnabarMansion1F.asm"
Mansion1Blocks: INCBIN "maps/CinnabarMansion1F.blk"

INCLUDE "data/maps/headers/RockTunnel1F.asm"
INCLUDE "scripts/RockTunnel1F.asm"
INCLUDE "data/maps/objects/RockTunnel1F.asm"
RockTunnel1Blocks: INCBIN "maps/RockTunnel1F.blk"

INCLUDE "data/maps/headers/SeafoamIslands1F.asm"
INCLUDE "scripts/SeafoamIslands1F.asm"
INCLUDE "data/maps/objects/SeafoamIslands1F.asm"
SeafoamIslands1Blocks: INCBIN "maps/SeafoamIslands1F.blk"

INCLUDE "data/maps/headers/SSAnne3F.asm"
INCLUDE "scripts/SSAnne3F.asm"
INCLUDE "data/maps/objects/SSAnne3F.asm"
SSAnne3Blocks: INCBIN "maps/SSAnne3F.blk"

INCLUDE "data/maps/headers/VictoryRoad3F.asm"
INCLUDE "scripts/VictoryRoad3F.asm"
INCLUDE "data/maps/objects/VictoryRoad3F.asm"
VictoryRoad3Blocks: INCBIN "maps/VictoryRoad3F.blk"

INCLUDE "data/maps/headers/RocketHideoutB1F.asm"
INCLUDE "scripts/RocketHideoutB1F.asm"
INCLUDE "data/maps/objects/RocketHideoutB1F.asm"
RocketHideout1Blocks: INCBIN "maps/RocketHideoutB1F.blk"

INCLUDE "data/maps/headers/RocketHideoutB2F.asm"
INCLUDE "scripts/RocketHideoutB2F.asm"
INCLUDE "data/maps/objects/RocketHideoutB2F.asm"
RocketHideout2Blocks: INCBIN "maps/RocketHideoutB2F.blk"

INCLUDE "data/maps/headers/RocketHideoutB3F.asm"
INCLUDE "scripts/RocketHideoutB3F.asm"
INCLUDE "data/maps/objects/RocketHideoutB3F.asm"
RocketHideout3Blocks: INCBIN "maps/RocketHideoutB3F.blk"

INCLUDE "data/maps/headers/RocketHideoutB4F.asm"
INCLUDE "scripts/RocketHideoutB4F.asm"
INCLUDE "data/maps/objects/RocketHideoutB4F.asm"
RocketHideout4Blocks: INCBIN "maps/RocketHideoutB4F.blk"

INCLUDE "data/maps/headers/RocketHideoutElevator.asm"
INCLUDE "scripts/RocketHideoutElevator.asm"
INCLUDE "data/maps/objects/RocketHideoutElevator.asm"
RocketHideoutElevatorBlocks: INCBIN "maps/RocketHideoutElevator.blk"

INCLUDE "data/maps/headers/SaffronSilphCoElevator.asm"
INCLUDE "scripts/SaffronSilphCoElevator.asm"
INCLUDE "data/maps/objects/SaffronSilphCoElevator.asm"
SilphCoElevatorBlocks: INCBIN "maps/SaffronSilphCoElevator.blk"

INCLUDE "data/maps/headers/SafariZoneEast.asm"
INCLUDE "scripts/SafariZoneEast.asm"
INCLUDE "data/maps/objects/SafariZoneEast.asm"
SafariZoneEastBlocks: INCBIN "maps/SafariZoneEast.blk"

INCLUDE "data/maps/headers/SafariZoneNorth.asm"
INCLUDE "scripts/SafariZoneNorth.asm"
INCLUDE "data/maps/objects/SafariZoneNorth.asm"
SafariZoneNorthBlocks: INCBIN "maps/SafariZoneNorth.blk"

INCLUDE "data/maps/headers/SafariZoneCenter.asm"
INCLUDE "scripts/SafariZoneCenter.asm"
INCLUDE "data/maps/objects/SafariZoneCenter.asm"
SafariZoneCenterBlocks: INCBIN "maps/SafariZoneCenter.blk"

INCLUDE "data/maps/headers/SafariZoneCenterRestHouse.asm"
INCLUDE "scripts/SafariZoneCenterRestHouse.asm"
INCLUDE "data/maps/objects/SafariZoneCenterRestHouse.asm"

INCLUDE "data/maps/headers/SafariZoneWestRestHouse.asm"
INCLUDE "scripts/SafariZoneWestRestHouse.asm"
INCLUDE "data/maps/objects/SafariZoneWestRestHouse.asm"

INCLUDE "data/maps/headers/SafariZoneEastRestHouse.asm"
INCLUDE "scripts/SafariZoneEastRestHouse.asm"
INCLUDE "data/maps/objects/SafariZoneEastRestHouse.asm"

INCLUDE "data/maps/headers/SafariZoneNorthRestHouse.asm"
INCLUDE "scripts/SafariZoneNorthRestHouse.asm"
INCLUDE "data/maps/objects/SafariZoneNorthRestHouse.asm"

INCLUDE "data/maps/headers/CeruleanCave2F.asm"
INCLUDE "scripts/CeruleanCave2F.asm"
INCLUDE "data/maps/objects/CeruleanCave2F.asm"
UnknownDungeon2Blocks: INCBIN "maps/CeruleanCave2F.blk"

INCLUDE "data/maps/headers/CeruleanCaveB1F.asm"
INCLUDE "scripts/CeruleanCaveB1F.asm"
INCLUDE "data/maps/objects/CeruleanCaveB1F.asm"
UnknownDungeon3Blocks: INCBIN "maps/CeruleanCaveB1F.blk"

INCLUDE "data/maps/headers/RockTunnelB1F.asm"
INCLUDE "scripts/RockTunnelB1F.asm"
INCLUDE "data/maps/objects/RockTunnelB1F.asm"
RockTunnel2Blocks: INCBIN "maps/RockTunnelB1F.blk"

INCLUDE "data/maps/headers/SeafoamIslandsB1F.asm"
INCLUDE "scripts/SeafoamIslandsB1F.asm"
INCLUDE "data/maps/objects/SeafoamIslandsB1F.asm"
SeafoamIslands2Blocks: INCBIN "maps/SeafoamIslandsB1F.blk"

INCLUDE "data/maps/headers/SeafoamIslandsB2F.asm"
INCLUDE "scripts/SeafoamIslandsB2F.asm"
INCLUDE "data/maps/objects/SeafoamIslandsB2F.asm"
SeafoamIslands3Blocks: INCBIN "maps/SeafoamIslandsB2F.blk"

INCLUDE "data/maps/headers/SeafoamIslandsB3F.asm"
INCLUDE "scripts/SeafoamIslandsB3F.asm"
INCLUDE "data/maps/objects/SeafoamIslandsB3F.asm"
SeafoamIslands4Blocks: INCBIN "maps/SeafoamIslandsB3F.blk"

INCLUDE "data/maps/headers/SeafoamIslandsB4F.asm"
INCLUDE "scripts/SeafoamIslandsB4F.asm"
INCLUDE "data/maps/objects/SeafoamIslandsB4F.asm"
SeafoamIslands5Blocks: INCBIN "maps/SeafoamIslandsB4F.blk"

INCLUDE "data/maps/headers/Volcano1F.asm"
INCLUDE "scripts/Volcano1F.asm"
INCLUDE "data/maps/objects/Volcano1F.asm"
Volcano1FBlocks: INCBIN "maps/Volcano1F.blk"

INCLUDE "data/maps/headers/VolcanoB1F.asm"
INCLUDE "scripts/VolcanoB1F.asm"
INCLUDE "data/maps/objects/VolcanoB1F.asm"
VolcanoB1FBlocks: INCBIN "maps/VolcanoB1F.blk"

INCLUDE "data/maps/headers/VolcanoB2F.asm"
INCLUDE "scripts/VolcanoB2F.asm"
INCLUDE "data/maps/objects/VolcanoB2F.asm"
VolcanoB2FBlocks: INCBIN "maps/VolcanoB2F.blk"

INCLUDE "engine/overworld/hidden_objects.asm"


SECTION "GrowthRates",ROMX,BANK[$11]
INCLUDE "data/pokemons/growth_rates.asm"


SECTION "bank12",ROMX,BANK[$12]

INCLUDE "data/maps/headers/Route7.asm"
INCLUDE "data/maps/objects/Route7.asm"
Route7Blocks: INCBIN "maps/Route7.blk"

INCLUDE "data/maps/headers/CeruleanPrinter.asm"
INCLUDE "scripts/CeruleanPrinter.asm"
INCLUDE "data/maps/objects/CeruleanPrinter.asm"
CeruleanPrinterBlocks: INCBIN "maps/CeruleanPrinter.blk"

INCLUDE "data/maps/headers/CeruleanMelanieHouse.asm"
INCLUDE "scripts/CeruleanMelanieHouse.asm"
INCLUDE "data/maps/objects/CeruleanMelanieHouse.asm"
CeruleanMelanieHouseBlocks: INCBIN "maps/CeruleanMelanieHouse.blk"

CeladonPokecenterBlocks:
RockTunnelPokecenterBlocks:
MtMoonPokecenterBlocks: INCBIN "maps/CeladonPokecenter.blk"

Route18GateBlocks:
Route15GateBlocks:
Route11GateBlocks: INCBIN "maps/Route18Gate1F.blk"

Route18GateUpstairsBlocks:
Route16GateUpstairsBlocks:
Route12GateUpstairsBlocks:
Route15GateUpstairsBlocks:
Route11GateUpstairsBlocks: INCBIN "maps/Route18Gate2F.blk"

INCLUDE "data/maps/headers/Route22Gate1F.asm"
INCLUDE "scripts/Route22Gate1F.asm"
INCLUDE "data/maps/objects/Route22Gate1F.asm"
Route22GateBlocks: INCBIN "maps/Route22Gate1F.blk"

INCLUDE "data/maps/headers/Route22Gate2F.asm"
INCLUDE "scripts/Route22Gate2F.asm"
INCLUDE "data/maps/objects/Route22Gate2F.asm"
Route22GateUpstairsBlocks: INCBIN "maps/Route22Gate2F.blk"

INCLUDE "engine/predefs12.asm"

INCLUDE "scripts/Route7.asm"

INCLUDE "data/maps/headers/PalletRedsHouse1F.asm"
INCLUDE "scripts/PalletRedsHouse1F.asm"
INCLUDE "data/maps/objects/PalletRedsHouse1F.asm"
RedsHouse1FBlocks: INCBIN "maps/PalletRedsHouse1F.blk"

INCLUDE "data/maps/headers/CeladonMart3F.asm"
INCLUDE "scripts/CeladonMart3F.asm"
INCLUDE "data/maps/objects/CeladonMart3F.asm"
CeladonMart3Blocks: INCBIN "maps/CeladonMart3F.blk"

INCLUDE "data/maps/headers/CeladonMart4F.asm"
INCLUDE "scripts/CeladonMart4F.asm"
INCLUDE "data/maps/objects/CeladonMart4F.asm"
CeladonMart4Blocks: INCBIN "maps/CeladonMart4F.blk"

INCLUDE "data/maps/headers/CeladonMartRoof.asm"
INCLUDE "scripts/CeladonMartRoof.asm"
INCLUDE "data/maps/objects/CeladonMartRoof.asm"
CeladonMartRoofBlocks: INCBIN "maps/CeladonMartRoof.blk"

INCLUDE "data/maps/headers/CeladonMartElevator.asm"
INCLUDE "scripts/CeladonMartElevator.asm"
INCLUDE "data/maps/objects/CeladonMartElevator.asm"
CeladonMartElevatorBlocks: INCBIN "maps/CeladonMartElevator.blk"

INCLUDE "data/maps/headers/CeladonMansion1F.asm"
INCLUDE "scripts/CeladonMansion1F.asm"
INCLUDE "data/maps/objects/CeladonMansion1F.asm"
CeladonMansion1Blocks: INCBIN "maps/CeladonMansion1F.blk"

INCLUDE "data/maps/headers/CeladonMansion2F.asm"
INCLUDE "scripts/CeladonMansion2F.asm"
INCLUDE "data/maps/objects/CeladonMansion2F.asm"
CeladonMansion2FBlocks: INCBIN "maps/CeladonMansion2F.blk"

INCLUDE "data/maps/headers/CeladonMansion3F.asm"
INCLUDE "scripts/CeladonMansion3F.asm"
INCLUDE "data/maps/objects/CeladonMansion3F.asm"
CeladonMansion3FBlocks: INCBIN "maps/CeladonMansion3F.blk"

INCLUDE "data/maps/headers/CeladonMansionRoof.asm"
INCLUDE "scripts/CeladonMansionRoof.asm"
INCLUDE "data/maps/objects/CeladonMansionRoof.asm"
CeladonMansionRoofBlocks: INCBIN "maps/CeladonMansionRoof.blk"

INCLUDE "data/maps/headers/CeladonPokecenter.asm"
INCLUDE "scripts/CeladonPokecenter.asm"
INCLUDE "data/maps/objects/CeladonPokecenter.asm"

INCLUDE "data/maps/headers/CeladonGym.asm"
INCLUDE "scripts/CeladonGym.asm"
INCLUDE "data/maps/objects/CeladonGym.asm"
CeladonGymBlocks: INCBIN "maps/CeladonGym.blk"

INCLUDE "data/maps/headers/CeladonGameCorner.asm"
INCLUDE "scripts/CeladonGameCorner.asm"
INCLUDE "data/maps/objects/CeladonGameCorner.asm"
CeladonGameCornerBlocks: INCBIN "maps/CeladonGameCorner.blk"

INCLUDE "data/maps/headers/CeladonMart5F.asm"
INCLUDE "scripts/CeladonMart5F.asm"
INCLUDE "data/maps/objects/CeladonMart5F.asm"
CeladonMart5Blocks: INCBIN "maps/CeladonMart5F.blk"

INCLUDE "data/maps/headers/CeladonGameCornerPrizeRoom.asm"
INCLUDE "scripts/CeladonGameCornerPrizeRoom.asm"
INCLUDE "data/maps/objects/CeladonGameCornerPrizeRoom.asm"
CeladonPrizeRoomBlocks: INCBIN "maps/CeladonGameCornerPrizeRoom.blk"

INCLUDE "data/maps/headers/CeladonDiner.asm"
INCLUDE "scripts/CeladonDiner.asm"
INCLUDE "data/maps/objects/CeladonDiner.asm"
CeladonDinerBlocks: INCBIN "maps/CeladonDiner.blk"

INCLUDE "data/maps/headers/CeladonChiefHouse.asm"
INCLUDE "scripts/CeladonChiefHouse.asm"
INCLUDE "data/maps/objects/CeladonChiefHouse.asm"
CeladonHouseBlocks: INCBIN "maps/CeladonChiefHouse.blk"

INCLUDE "data/maps/headers/CeladonHotel.asm"
INCLUDE "scripts/CeladonHotel.asm"
INCLUDE "data/maps/objects/CeladonHotel.asm"
CeladonHotelBlocks: INCBIN "maps/CeladonHotel.blk"

INCLUDE "data/maps/headers/MtMoonPokecenter.asm"
INCLUDE "scripts/MtMoonPokecenter.asm"
INCLUDE "data/maps/objects/MtMoonPokecenter.asm"

INCLUDE "data/maps/headers/RockTunnelPokecenter.asm"
INCLUDE "scripts/RockTunnelPokecenter.asm"
INCLUDE "data/maps/objects/RockTunnelPokecenter.asm"

INCLUDE "data/maps/headers/Route11Gate1F.asm"
INCLUDE "scripts/Route11Gate1F.asm"
INCLUDE "data/maps/objects/Route11Gate1F.asm"

INCLUDE "data/maps/headers/Route11Gate2F.asm"
INCLUDE "scripts/Route11Gate2F.asm"
INCLUDE "data/maps/objects/Route11Gate2F.asm"

INCLUDE "data/maps/headers/Route12Gate1F.asm"
INCLUDE "scripts/Route12Gate1F.asm"
INCLUDE "data/maps/objects/Route12Gate1F.asm"
Route12GateBlocks: INCBIN "maps/Route12Gate1F.blk"

INCLUDE "data/maps/headers/Route12Gate2F.asm"
INCLUDE "scripts/Route12Gate2F.asm"
INCLUDE "data/maps/objects/Route12Gate2F.asm"

INCLUDE "data/maps/headers/Route15Gate1F.asm"
INCLUDE "scripts/Route15Gate1F.asm"
INCLUDE "data/maps/objects/Route15Gate1F.asm"

INCLUDE "data/maps/headers/Route15Gate2F.asm"
INCLUDE "scripts/Route15Gate2F.asm"
INCLUDE "data/maps/objects/Route15Gate2F.asm"

INCLUDE "data/maps/headers/Route16Gate1F.asm"
INCLUDE "scripts/Route16Gate1F.asm"
INCLUDE "data/maps/objects/Route16Gate1F.asm"
Route16GateBlocks: INCBIN "maps/Route16Gate1F.blk"

INCLUDE "data/maps/headers/Route16Gate2F.asm"
INCLUDE "scripts/Route16Gate2F.asm"
INCLUDE "data/maps/objects/Route16Gate2F.asm"

INCLUDE "data/maps/headers/Route18Gate1F.asm"
INCLUDE "scripts/Route18Gate1F.asm"
INCLUDE "data/maps/objects/Route18Gate1F.asm"

INCLUDE "data/maps/headers/Route18Gate2F.asm"
INCLUDE "scripts/Route18Gate2F.asm"
INCLUDE "data/maps/objects/Route18Gate2F.asm"

INCLUDE "data/maps/headers/MtMoon1F.asm"
INCLUDE "scripts/MtMoon1F.asm"
INCLUDE "data/maps/objects/MtMoon1F.asm"
MtMoon1FBlocks: INCBIN "maps/MtMoon1F.blk"

INCLUDE "data/maps/headers/MtMoonB2F.asm"
INCLUDE "scripts/MtMoonB2F.asm"
INCLUDE "data/maps/objects/MtMoonB2F.asm"
MtMoonB2FBlocks: INCBIN "maps/MtMoonB2F.blk"

INCLUDE "data/maps/headers/MtMoonSquare.asm"
INCLUDE "scripts/MtMoonSquare.asm"
INCLUDE "data/maps/objects/MtMoonSquare.asm"
MtMoonSquareBlocks: INCBIN "maps/MtMoonSquare.blk"

INCLUDE "data/maps/headers/SafariZoneWest.asm"
INCLUDE "scripts/SafariZoneWest.asm"
INCLUDE "data/maps/objects/SafariZoneWest.asm"
SafariZoneWestBlocks: INCBIN "maps/SafariZoneWest.blk"

INCLUDE "data/maps/headers/SafariZoneSecretHouse.asm"
INCLUDE "scripts/SafariZoneSecretHouse.asm"
INCLUDE "data/maps/objects/SafariZoneSecretHouse.asm"
SafariZoneSecretHouseBlocks: INCBIN "maps/SafariZoneSecretHouse.blk"


SECTION "bank13",ROMX,BANK[$13]

INCLUDE "engine/animated_objects.asm"
INCLUDE "engine/pikachus_beach.asm"
INCLUDE "gfx/pikachus_beach.asm"
INCLUDE "gfx/pikachus_beach_mons.asm"


SECTION "Trainer Pics 1", ROMX
YoungsterPic::     INCBIN "gfx/trainer/youngster.pic"
BugCatcherPic::    INCBIN "gfx/trainer/bugcatcher.pic"
LassPic::          INCBIN "gfx/trainer/lass.pic"
SailorPic::        INCBIN "gfx/trainer/sailor.pic"
JrTrainerMPic::    INCBIN "gfx/trainer/jr.trainerm.pic"
JrTrainerFPic::    INCBIN "gfx/trainer/jr.trainerf.pic"
PokemaniacPic::    INCBIN "gfx/trainer/pokemaniac.pic"
SuperNerdPic::     INCBIN "gfx/trainer/supernerd.pic"
HikerPic::         INCBIN "gfx/trainer/hiker.pic"
BikerPic::         INCBIN "gfx/trainer/biker.pic"
BurglarPic::       INCBIN "gfx/trainer/burglar.pic"
EngineerPic::      INCBIN "gfx/trainer/engineer.pic"
FisherPic::        INCBIN "gfx/trainer/fisher.pic"
SwimmerPic::       INCBIN "gfx/trainer/swimmer.pic"
CueBallPic::       INCBIN "gfx/trainer/cueball.pic"
GamblerPic::       INCBIN "gfx/trainer/gambler.pic"
BeautyPic::        INCBIN "gfx/trainer/beauty.pic"
PsychicPic::       INCBIN "gfx/trainer/psychic.pic"
RockerPic::        INCBIN "gfx/trainer/rocker.pic"
JugglerPic::       INCBIN "gfx/trainer/juggler.pic"
TamerPic::         INCBIN "gfx/trainer/tamer.pic"
BirdKeeperPic::    INCBIN "gfx/trainer/birdkeeper.pic"
BlackbeltPic::     INCBIN "gfx/trainer/blackbelt.pic"
Rival1Pic::        INCBIN "gfx/trainer/rival1.pic"


SECTION "bank14",ROMX,BANK[$14]

INCLUDE "data/maps/headers/Route22.asm"
INCLUDE "data/maps/objects/Route22.asm"
Route22Blocks: INCBIN "maps/Route22.blk"

INCLUDE "data/maps/headers/Route20.asm"
INCLUDE "data/maps/objects/Route20.asm"
Route20Blocks: INCBIN "maps/Route20.blk"

INCLUDE "data/maps/headers/Route23.asm"
INCLUDE "data/maps/objects/Route23.asm"
Route23Blocks: INCBIN "maps/Route23.blk"

INCLUDE "data/maps/headers/Route24.asm"
INCLUDE "data/maps/objects/Route24.asm"
Route24Blocks: INCBIN "maps/Route24.blk"

INCLUDE "data/maps/headers/Route25.asm"
INCLUDE "data/maps/objects/Route25.asm"
Route25Blocks: INCBIN "maps/Route25.blk"

INCLUDE "data/maps/headers/IndigoPlateau.asm"
INCLUDE "scripts/IndigoPlateau.asm"
INCLUDE "data/maps/objects/IndigoPlateau.asm"
IndigoPlateauBlocks: INCBIN "maps/IndigoPlateau.blk"

INCLUDE "data/maps/headers/Saffroncity.asm"
INCLUDE "data/maps/objects/Saffroncity.asm"
SaffronCityBlocks: INCBIN "maps/SaffronCity.blk"
INCLUDE "scripts/Saffroncity.asm"

INCLUDE "scripts/Route20.asm"
INCLUDE "scripts/Route22.asm"
INCLUDE "scripts/Route23.asm"
INCLUDE "scripts/Route24.asm"
INCLUDE "scripts/Route25.asm"

INCLUDE "data/maps/headers/VictoryRoad2F.asm"
INCLUDE "scripts/VictoryRoad2F.asm"
INCLUDE "data/maps/objects/VictoryRoad2F.asm"
VictoryRoad2Blocks: INCBIN "maps/VictoryRoad2F.blk"

INCLUDE "data/maps/headers/MtMoonB1F.asm"
INCLUDE "scripts/MtMoonB1F.asm"
INCLUDE "data/maps/objects/MtMoonB1F.asm"
MtMoonB1FBlocks: INCBIN "maps/MtMoonB1F.blk"

INCLUDE "data/maps/headers/SaffronSilphCo7F.asm"
INCLUDE "scripts/SaffronSilphCo7F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo7F.asm"
SilphCo7Blocks: INCBIN "maps/SaffronSilphCo7F.blk"

INCLUDE "data/maps/headers/CinnabarMansion2F.asm"
INCLUDE "scripts/CinnabarMansion2F.asm"
INCLUDE "data/maps/objects/CinnabarMansion2F.asm"
Mansion2FBlocks: INCBIN "maps/CinnabarMansion2F.blk"

INCLUDE "data/maps/headers/CinnabarMansion3F.asm"
INCLUDE "scripts/CinnabarMansion3F.asm"
INCLUDE "data/maps/objects/CinnabarMansion3F.asm"
Mansion3FBlocks: INCBIN "maps/CinnabarMansion3F.blk"

INCLUDE "data/maps/headers/CinnabarMansionB1F.asm"
INCLUDE "scripts/CinnabarMansionB1F.asm"
INCLUDE "data/maps/objects/CinnabarMansionB1F.asm"
CinnabarMansionB1FBlocks: INCBIN "maps/CinnabarMansionB1F.blk"

INCLUDE "engine/battle/init_battle_variables.asm"
INCLUDE "engine/battle/moveEffects/paralyze_effect.asm"

INCLUDE "engine/overworld/card_key.asm"

INCLUDE "engine/menu/prize_menu.asm"

INCLUDE "engine/hidden_object_functions14.asm"

SECTION "Trainer Pics 2", ROMX
ProfOakPic::       INCBIN "gfx/trainer/prof.oak.pic"
ChiefPic::		   INCBIN "gfx/trainer/chief.pic"	;joenote - not enough rom space
ScientistPic::     INCBIN "gfx/trainer/scientist.pic"
GiovanniPic::      INCBIN "gfx/trainer/giovanni.pic"
RocketPic::        INCBIN "gfx/trainer/rocket.pic"
CooltrainerMPic::  INCBIN "gfx/trainer/cooltrainerm.pic"
CooltrainerFPic::  INCBIN "gfx/trainer/cooltrainerf.pic"
BrunoPic::         INCBIN "gfx/trainer/bruno.pic"
BrockPic::         INCBIN "gfx/trainer/brock.pic"
MistyPic::         INCBIN "gfx/trainer/misty.pic"
LtSurgePic::       INCBIN "gfx/trainer/lt.surge.pic"
ErikaPic::         INCBIN "gfx/trainer/erika.pic"	;joenote - use her yellow sprite to ditch the funerary clothes
KogaPic::          INCBIN "gfx/trainer/koga.pic"
BlainePic::        INCBIN "gfx/trainer/blaine.pic"
SabrinaPic::       INCBIN "gfx/trainer/sabrina.pic"
GentlemanPic::     INCBIN "gfx/trainer/gentleman.pic"
Rival2Pic::        INCBIN "gfx/trainer/rival2.pic"
Rival3Pic::        INCBIN "gfx/trainer/rival3.pic"
LoreleiPic::       INCBIN "gfx/trainer/lorelei.pic"
ChannelerPic::     INCBIN "gfx/trainer/channeler.pic"
AgathaPic::        INCBIN "gfx/trainer/agatha.pic"
LancePic::         INCBIN "gfx/trainer/lance.pic"
JaninePic::        INCBIN "gfx/trainer/janine.pic"
JennyPic::         INCBIN "gfx/trainer/jenny.pic"
JoyPic::           INCBIN "gfx/trainer/joy.pic"
JessieJamesPic::   INCBIN "gfx/trainer/jessiejames.pic"
MFujiPic::         INCBIN "gfx/trainer/mfuji.pic"
SachaPic::         INCBIN "gfx/trainer/sacha.pic"
SoldierPic::       INCBIN "gfx/trainer/soldier.pic"
KoichiPic::        INCBIN "gfx/trainer/koichi.pic"
FireFighterPic::   INCBIN "gfx/trainer/firefighter.pic"


SECTION "bank15",ROMX,BANK[$15]

INCLUDE "data/maps/headers/Route2.asm"
INCLUDE "data/maps/objects/Route2.asm"
Route2Blocks: INCBIN "maps/Route2.blk"

INCLUDE "data/maps/headers/Route3.asm"
INCLUDE "data/maps/objects/Route3.asm"
Route3Blocks: INCBIN "maps/Route3.blk"

INCLUDE "data/maps/headers/Route4.asm"
INCLUDE "data/maps/objects/Route4.asm"
Route4Blocks: INCBIN "maps/Route4.blk"

INCLUDE "data/maps/headers/Route5.asm"
INCLUDE "data/maps/objects/Route5.asm"
Route5Blocks: INCBIN "maps/Route5.blk"

INCLUDE "data/maps/headers/Route9.asm"
INCLUDE "data/maps/objects/Route9.asm"
Route9Blocks: INCBIN "maps/Route9.blk"

INCLUDE "data/maps/headers/Route13.asm"
INCLUDE "data/maps/objects/Route13.asm"
Route13Blocks: INCBIN "maps/Route13.blk"

INCLUDE "data/maps/headers/Route14.asm"
INCLUDE "data/maps/objects/Route14.asm"
Route14Blocks: INCBIN "maps/Route14.blk"

INCLUDE "data/maps/headers/Route17.asm"
INCLUDE "data/maps/objects/Route17.asm"
Route17Blocks: INCBIN "maps/Route17.blk"

INCLUDE "data/maps/headers/Route19.asm"
INCLUDE "data/maps/objects/Route19.asm"
Route19Blocks: INCBIN "maps/Route19.blk"

INCLUDE "data/maps/headers/Route21.asm"
INCLUDE "data/maps/objects/Route21.asm"
Route21Blocks: INCBIN "maps/Route21.blk"

VermilionHouse2Blocks: INCBIN "maps/VermilionFisherHouse.blk"
Route12HouseBlocks: INCBIN "maps/Route12FisherHouse.blk"
DayCareMBlocks: INCBIN "maps/Daycare.blk"

FuchsiaHouse3Blocks: INCBIN "maps/FuchsiaFisherHouse.blk"

INCLUDE "engine/battle/experience.asm"

INCLUDE "scripts/Route2.asm"
INCLUDE "scripts/Route3.asm"
INCLUDE "scripts/Route4.asm"
INCLUDE "scripts/Route5.asm"
INCLUDE "scripts/Route9.asm"
INCLUDE "scripts/Route13.asm"
INCLUDE "scripts/Route14.asm"
INCLUDE "scripts/Route17.asm"
INCLUDE "scripts/Route19.asm"
INCLUDE "scripts/Route21.asm"

INCLUDE "data/maps/headers/VermilionFisherHouse.asm"
INCLUDE "scripts/VermilionFisherHouse.asm"
INCLUDE "data/maps/objects/VermilionFisherHouse.asm"

INCLUDE "data/maps/headers/CeladonMart2F.asm"
INCLUDE "scripts/CeladonMart2F.asm"
INCLUDE "data/maps/objects/CeladonMart2F.asm"
CeladonMart2Blocks: INCBIN "maps/CeladonMart2F.blk"

INCLUDE "data/maps/headers/FuchsiaFisherHouse.asm"
INCLUDE "scripts/FuchsiaFisherHouse.asm"
INCLUDE "data/maps/objects/FuchsiaFisherHouse.asm"

INCLUDE "data/maps/headers/Daycare.asm"
INCLUDE "scripts/Daycare.asm"
INCLUDE "data/maps/objects/Daycare.asm"

INCLUDE "data/maps/headers/Route12FisherHouse.asm"
INCLUDE "scripts/Route12FisherHouse.asm"
INCLUDE "data/maps/objects/Route12FisherHouse.asm"

INCLUDE "data/maps/headers/SaffronSilphCo8F.asm"
INCLUDE "scripts/SaffronSilphCo8F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo8F.asm"
SilphCo8Blocks: INCBIN "maps/SaffronSilphCo8F.blk"

INCLUDE "engine/menu/diploma.asm"

INCLUDE "engine/overworld/trainers.asm"


SECTION "bank16",ROMX,BANK[$16]

INCLUDE "data/maps/headers/Route6.asm"
INCLUDE "data/maps/objects/Route6.asm"
Route6Blocks: INCBIN "maps/Route6.blk"

INCLUDE "data/maps/headers/Route8.asm"
INCLUDE "data/maps/objects/Route8.asm"
Route8Blocks: INCBIN "maps/Route8.blk"

INCLUDE "data/maps/headers/Route10.asm"
INCLUDE "data/maps/objects/Route10.asm"
Route10Blocks: INCBIN "maps/Route10.blk"

INCLUDE "data/maps/headers/Route10South.asm"
INCLUDE "data/maps/objects/Route10South.asm"
Route10SouthBlocks: INCBIN "maps/Route10South.blk"

INCLUDE "data/maps/headers/Route11.asm"
INCLUDE "data/maps/objects/Route11.asm"
Route11Blocks: INCBIN "maps/Route11.blk"

INCLUDE "data/maps/headers/Route12.asm"
INCLUDE "data/maps/objects/Route12.asm"
Route12Blocks: INCBIN "maps/Route12.blk"

INCLUDE "data/maps/headers/Route15.asm"
INCLUDE "data/maps/objects/Route15.asm"
Route15Blocks: INCBIN "maps/Route15.blk"

INCLUDE "data/maps/headers/Route16.asm"
INCLUDE "data/maps/objects/Route16.asm"
Route16Blocks: INCBIN "maps/Route16.blk"

INCLUDE "data/maps/headers/Route18.asm"
INCLUDE "data/maps/objects/Route18.asm"
Route18Blocks: INCBIN "maps/Route18.blk"

INCLUDE "engine/battle/common_text.asm"

INCLUDE "engine/experience.asm"

INCLUDE "engine/overworld/oaks_aide.asm"

INCLUDE "scripts/Route6.asm"
INCLUDE "scripts/Route8.asm"
INCLUDE "scripts/Route10.asm"
INCLUDE "scripts/Route10South.asm"
INCLUDE "scripts/Route11.asm"
INCLUDE "scripts/Route12.asm"
INCLUDE "scripts/Route15.asm"
INCLUDE "scripts/Route16.asm"
INCLUDE "scripts/Route18.asm"

INCLUDE "data/maps/headers/VermilionFanClub.asm"
INCLUDE "scripts/VermilionFanClub.asm"
INCLUDE "data/maps/objects/VermilionFanClub.asm"
FanClubBlocks: INCBIN "maps/VermilionFanClub.blk"

INCLUDE "data/maps/headers/SaffronSilphCo2F.asm"
INCLUDE "scripts/SaffronSilphCo2F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo2F.asm"
SilphCo2Blocks: INCBIN "maps/SaffronSilphCo2F.blk"

INCLUDE "data/maps/headers/SaffronSilphCo3F.asm"
INCLUDE "scripts/SaffronSilphCo3F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo3F.asm"
SilphCo3Blocks: INCBIN "maps/SaffronSilphCo3F.blk"

INCLUDE "data/maps/headers/SaffronSilphCo10F.asm"
INCLUDE "scripts/SaffronSilphCo10F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo10F.asm"
SilphCo10Blocks: INCBIN "maps/SaffronSilphCo10F.blk"

INCLUDE "data/maps/headers/IndigoLancesRoom.asm"
INCLUDE "scripts/IndigoLancesRoom.asm"
INCLUDE "data/maps/objects/IndigoLancesRoom.asm"
LanceBlocks: INCBIN "maps/IndigoLancesRoom.blk"

INCLUDE "data/maps/headers/IndigoHallOfFame.asm"
INCLUDE "scripts/IndigoHallOfFame.asm"
INCLUDE "data/maps/objects/IndigoHallOfFame.asm"
HallofFameRoomBlocks: INCBIN "maps/IndigoHallOfFame.blk"

INCLUDE "engine/overworld/saffron_guards.asm"


SECTION "bank17",ROMX,BANK[$17]

SaffronMartBlocks:
LavenderMartBlocks:
VermilionMartBlocks: INCBIN "maps/SaffronMart.blk"
CeruleanMartBlocks: INCBIN "maps/CeruleanMart.blk"

CopycatsHouse2FBlocks:
RedsHouse2FBlocks: INCBIN "maps/SaffronCopycatsHouse2F.blk"

Museum1FBlocks: INCBIN "maps/PewterMuseum1F.blk"

Museum2FBlocks: INCBIN "maps/PewterMuseum2F.blk"

SaffronPokecenterBlocks:
VermilionPokecenterBlocks:
LavenderPokecenterBlocks:
PewterPokecenterBlocks: INCBIN "maps/SaffronPokecenter.blk"

UndergroundPathEntranceRoute7Blocks:
UndergroundPathEntranceRoute6Blocks:
UndergroundPathEntranceRoute5Blocks: INCBIN "maps/UndergroundPathRoute7.blk"

Route2GateBlocks:
ViridianForestEntranceBlocks:
ViridianForestExitBlocks: INCBIN "maps/Route2Gate.blk"

INCLUDE "data/maps/headers/PalletRedsHouse2F.asm"
INCLUDE "scripts/PalletRedsHouse2F.asm"
INCLUDE "data/maps/objects/PalletRedsHouse2F.asm"

INCLUDE "engine/predefs17.asm"

INCLUDE "data/maps/headers/PewterMuseum1F.asm"
INCLUDE "scripts/PewterMuseum1F.asm"
INCLUDE "data/maps/objects/PewterMuseum1F.asm"

INCLUDE "data/maps/headers/PewterMuseum2F.asm"
INCLUDE "scripts/PewterMuseum2F.asm"
INCLUDE "data/maps/objects/PewterMuseum2F.asm"

INCLUDE "data/maps/headers/PewterGym.asm"
INCLUDE "scripts/PewterGym.asm"
INCLUDE "data/maps/objects/PewterGym.asm"
PewterGymBlocks: INCBIN "maps/PewterGym.blk"

INCLUDE "data/maps/headers/PewterPokecenter.asm"
INCLUDE "scripts/PewterPokecenter.asm"
INCLUDE "data/maps/objects/PewterPokecenter.asm"

INCLUDE "data/maps/headers/CeruleanPokecenter.asm"
INCLUDE "scripts/CeruleanPokecenter.asm"
INCLUDE "data/maps/objects/CeruleanPokecenter.asm"
CeruleanPokecenterBlocks: INCBIN "maps/CeruleanPokecenter.blk"

INCLUDE "data/maps/headers/CeruleanGym.asm"
INCLUDE "scripts/CeruleanGym.asm"
INCLUDE "data/maps/objects/CeruleanGym.asm"
CeruleanGymBlocks: INCBIN "maps/CeruleanGym.blk"

INCLUDE "data/maps/headers/CeruleanMart.asm"
INCLUDE "scripts/CeruleanMart.asm"
INCLUDE "data/maps/objects/CeruleanMart.asm"

INCLUDE "data/maps/headers/LavenderPokecenter.asm"
INCLUDE "scripts/LavenderPokecenter.asm"
INCLUDE "data/maps/objects/LavenderPokecenter.asm"

INCLUDE "data/maps/headers/LavenderMart.asm"
INCLUDE "scripts/LavenderMart.asm"
INCLUDE "data/maps/objects/LavenderMart.asm"

INCLUDE "data/maps/headers/VermilionPokecenter.asm"
INCLUDE "scripts/VermilionPokecenter.asm"
INCLUDE "data/maps/objects/VermilionPokecenter.asm"

INCLUDE "data/maps/headers/VermilionMart.asm"
INCLUDE "scripts/VermilionMart.asm"
INCLUDE "data/maps/objects/VermilionMart.asm"

INCLUDE "data/maps/headers/VermilionGym.asm"
INCLUDE "scripts/VermilionGym.asm"
INCLUDE "data/maps/objects/VermilionGym.asm"
VermilionGymBlocks: INCBIN "maps/VermilionGym.blk"

INCLUDE "data/maps/headers/SaffronCopycatsHouse2F.asm"
INCLUDE "scripts/SaffronCopycatsHouse2F.asm"
INCLUDE "data/maps/objects/SaffronCopycatsHouse2F.asm"

INCLUDE "data/maps/headers/SaffronFightingDojo.asm"
INCLUDE "scripts/SaffronFightingDojo.asm"
INCLUDE "data/maps/objects/SaffronFightingDojo.asm"
FightingDojoBlocks: INCBIN "maps/SaffronFightingDojo.blk"

INCLUDE "data/maps/headers/SaffronGym.asm"
INCLUDE "scripts/SaffronGym.asm"
INCLUDE "data/maps/objects/SaffronGym.asm"
SaffronGymBlocks: INCBIN "maps/SaffronGym.blk"

INCLUDE "data/maps/headers/SaffronMart.asm"
INCLUDE "scripts/SaffronMart.asm"
INCLUDE "data/maps/objects/SaffronMart.asm"

INCLUDE "data/maps/headers/SaffronSilphCo1F.asm"
INCLUDE "scripts/SaffronSilphCo1F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo1F.asm"
SilphCo1Blocks: INCBIN "maps/SaffronSilphCo1F.blk"

INCLUDE "data/maps/headers/SaffronPokecenter.asm"
INCLUDE "scripts/SaffronPokecenter.asm"
INCLUDE "data/maps/objects/SaffronPokecenter.asm"

INCLUDE "data/maps/headers/ViridianForestNorthGate.asm"
INCLUDE "scripts/ViridianForestNorthGate.asm"
INCLUDE "data/maps/objects/ViridianForestNorthGate.asm"

INCLUDE "data/maps/headers/Route2Gate.asm"
INCLUDE "scripts/Route2Gate.asm"
INCLUDE "data/maps/objects/Route2Gate.asm"

INCLUDE "data/maps/headers/ViridianForestSouthGate.asm"
INCLUDE "scripts/ViridianForestSouthGate.asm"
INCLUDE "data/maps/objects/ViridianForestSouthGate.asm"

INCLUDE "data/maps/headers/UndergroundPathRoute5.asm"
INCLUDE "scripts/UndergroundPathRoute5.asm"
INCLUDE "data/maps/objects/UndergroundPathRoute5.asm"

INCLUDE "data/maps/headers/UndergroundPathRoute6.asm"
INCLUDE "scripts/UndergroundPathRoute6.asm"
INCLUDE "data/maps/objects/UndergroundPathRoute6.asm"

INCLUDE "data/maps/headers/UndergroundPathRoute7.asm"
INCLUDE "scripts/UndergroundPathRoute7.asm"
INCLUDE "data/maps/objects/UndergroundPathRoute7.asm"

INCLUDE "data/maps/headers/SaffronSilphCo9F.asm"
INCLUDE "scripts/SaffronSilphCo9F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo9F.asm"
SilphCo9Blocks: INCBIN "maps/SaffronSilphCo9F.blk"

INCLUDE "data/maps/headers/VictoryRoad1F.asm"
INCLUDE "scripts/VictoryRoad1F.asm"
INCLUDE "data/maps/objects/VictoryRoad1F.asm"
VictoryRoad1Blocks: INCBIN "maps/VictoryRoad1F.blk"

INCLUDE "data/maps/headers/Route19BeachHouse.asm"
INCLUDE "scripts/Route19BeachHouse.asm"
INCLUDE "data/maps/objects/Route19BeachHouse.asm"
Route19BeachHouseBlocks: INCBIN "maps/Route19BeachHouse.blk"

INCLUDE "engine/predefs17_2.asm"

INCLUDE "engine/hidden_object_functions17.asm"


SECTION "bank18",ROMX,BANK[$18]

ViridianForestBlocks:    INCBIN "maps/ViridianForest.blk"
UndergroundPathNSBlocks: INCBIN "maps/UndergroundPathNorthSouth.blk"
UndergroundPathWEBlocks: INCBIN "maps/UndergroundPathWestEast.blk"

SSAnne10Blocks:
SSAnne9Blocks: INCBIN "maps/SSAnneB1FRooms.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower1F.asm"
INCLUDE "scripts/LavenderPokemonTower1F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower1F.asm"
PokemonTower1Blocks: INCBIN "maps/LavenderPokemonTower1F.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower2F.asm"
INCLUDE "scripts/LavenderPokemonTower2F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower2F.asm"
PokemonTower2Blocks: INCBIN "maps/LavenderPokemonTower2F.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower3F.asm"
INCLUDE "scripts/LavenderPokemonTower3F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower3F.asm"
PokemonTower3Blocks: INCBIN "maps/LavenderPokemonTower3F.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower4F.asm"
INCLUDE "scripts/LavenderPokemonTower4F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower4F.asm"
PokemonTower4Blocks: INCBIN "maps/LavenderPokemonTower4F.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower5F.asm"
INCLUDE "scripts/LavenderPokemonTower5F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower5F.asm"
PokemonTower5Blocks: INCBIN "maps/LavenderPokemonTower5F.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower6F.asm"
INCLUDE "scripts/LavenderPokemonTower6F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower6F.asm"
PokemonTower6Blocks: INCBIN "maps/LavenderPokemonTower6F.blk"

INCLUDE "data/maps/headers/LavenderPokemonTower7F.asm"
INCLUDE "scripts/LavenderPokemonTower7F.asm"
INCLUDE "data/maps/objects/LavenderPokemonTower7F.asm"
PokemonTower7Blocks: INCBIN "maps/LavenderPokemonTower7F.blk"

INCLUDE "data/maps/headers/CeladonMart1F.asm"
INCLUDE "scripts/CeladonMart1F.asm"
INCLUDE "data/maps/objects/CeladonMart1F.asm"
CeladonMart1Blocks: INCBIN "maps/CeladonMart1F.blk"

INCLUDE "engine/overworld/cinnabar_lab.asm"

INCLUDE "data/maps/headers/ViridianForest.asm"
INCLUDE "scripts/ViridianForest.asm"
INCLUDE "data/maps/objects/ViridianForest.asm"

INCLUDE "data/maps/headers/SSAnne1F.asm"
INCLUDE "scripts/SSAnne1F.asm"
INCLUDE "data/maps/objects/SSAnne1F.asm"
SSAnne1Blocks: INCBIN "maps/SSAnne1F.blk"

INCLUDE "data/maps/headers/SSAnne2F.asm"
INCLUDE "scripts/SSAnne2F.asm"
INCLUDE "data/maps/objects/SSAnne2F.asm"
SSAnne2Blocks: INCBIN "maps/SSAnne2F.blk"

INCLUDE "data/maps/headers/SSAnneB1F.asm"
INCLUDE "scripts/SSAnneB1F.asm"
INCLUDE "data/maps/objects/SSAnneB1F.asm"
SSAnne4Blocks: INCBIN "maps/SSAnneB1F.blk"

INCLUDE "data/maps/headers/SSAnneBow.asm"
INCLUDE "scripts/SSAnneBow.asm"
INCLUDE "data/maps/objects/SSAnneBow.asm"
SSAnne5Blocks: INCBIN "maps/SSAnneBow.blk"

INCLUDE "data/maps/headers/SSAnneKitchen.asm"
INCLUDE "scripts/SSAnneKitchen.asm"
INCLUDE "data/maps/objects/SSAnneKitchen.asm"
SSAnne6Blocks: INCBIN "maps/SSAnneKitchen.blk"

INCLUDE "data/maps/headers/SSAnneCaptainsRoom.asm"
INCLUDE "scripts/SSAnneCaptainsRoom.asm"
INCLUDE "data/maps/objects/SSAnneCaptainsRoom.asm"
SSAnne7Blocks: INCBIN "maps/SSAnneCaptainsRoom.blk"

INCLUDE "data/maps/headers/SSAnne1FRooms.asm"
INCLUDE "scripts/SSAnne1FRooms.asm"
INCLUDE "data/maps/objects/SSAnne1FRooms.asm"
SSAnne8Blocks: INCBIN "maps/SSAnne1FRooms.blk"

INCLUDE "data/maps/headers/SSAnne2FRooms.asm"
INCLUDE "scripts/SSAnne2FRooms.asm"
INCLUDE "data/maps/objects/SSAnne2FRooms.asm"

INCLUDE "data/maps/headers/SSAnneB1FRooms.asm"
INCLUDE "scripts/SSAnneB1FRooms.asm"
INCLUDE "data/maps/objects/SSAnneB1FRooms.asm"

INCLUDE "data/maps/headers/UndergroundPathNorthSouth.asm"
INCLUDE "scripts/UndergroundPathNorthSouth.asm"
INCLUDE "data/maps/objects/UndergroundPathNorthSouth.asm"

INCLUDE "data/maps/headers/UndergroundPathWestEast.asm"
INCLUDE "scripts/UndergroundPathWestEast.asm"
INCLUDE "data/maps/objects/UndergroundPathWestEast.asm"

INCLUDE "data/maps/headers/DiglettsCave.asm"
INCLUDE "scripts/DiglettsCave.asm"
INCLUDE "data/maps/objects/DiglettsCave.asm"
DiglettsCaveBlocks: INCBIN "maps/DiglettsCave.blk"

INCLUDE "data/maps/headers/SaffronSilphCo11F.asm"
INCLUDE "scripts/SaffronSilphCo11F.asm"
INCLUDE "data/maps/objects/SaffronSilphCo11F.asm"
SilphCo11Blocks: INCBIN "maps/SaffronSilphCo11F.blk"

;joenote - moved these here
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
INCLUDE "data/maps/headers/TradeCenter.asm"
INCLUDE "scripts/TradeCenter.asm"
INCLUDE "data/maps/objects/TradeCenter.asm"
TradeCenterBlocks: INCBIN "maps/TradeCenter.blk"

INCLUDE "data/maps/headers/Colosseum.asm"
INCLUDE "scripts/Colosseum.asm"
INCLUDE "data/maps/objects/Colosseum.asm"
ColosseumBlocks: INCBIN "maps/Colosseum.blk"

INCLUDE "engine/give_pokemon.asm"

INCLUDE "engine/predefs.asm"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
INCLUDE "engine/hidden_object_functions18.asm"


SECTION "bank19",ROMX,BANK[$19]
Overworld_GFX:     INCBIN "gfx/tilesets/overworld.2bpp"
Overworld_Block:   INCBIN "gfx/blocksets/overworld.bst"

RedsHouse_GFX:    INCBIN "gfx/tilesets/reds_house.2bpp"
	ds 16
RedsHouse_Block:  INCBIN "gfx/blocksets/reds_house.bst"

House_GFX:         INCBIN "gfx/tilesets/house.2bpp"
House_Block:       INCBIN "gfx/blocksets/house.bst"
Mansion_GFX:       INCBIN "gfx/tilesets/mansion.2bpp"
Mansion_Block:     INCBIN "gfx/blocksets/mansion.bst"
Interior_GFX:      INCBIN "gfx/tilesets/interior.2bpp"
Interior_Block:    INCBIN "gfx/blocksets/interior.bst"


SECTION "bank1A",ROMX,BANK[$1A]

INCLUDE "engine/battle/decrement_pp.asm"

Version_GFX:
INCBIN "gfx/mainmenu/blueversion.1bpp" ; 10 tiles
Version_GFXEnd:

Plateau_GFX:       INCBIN "gfx/tilesets/plateau.2bpp"
Plateau_Block:     INCBIN "gfx/blocksets/plateau.bst"
Gym_GFX:           INCBIN "gfx/tilesets/gym.2bpp"
Gym_Block:         INCBIN "gfx/blocksets/gym.bst"

Mart_GFX:
Pokecenter_GFX:    INCBIN "gfx/tilesets/pokecenter.2bpp"
Mart_Block:
Pokecenter_Block:  INCBIN "gfx/blocksets/pokecenter.bst"

Gate_GFX:          INCBIN "gfx/tilesets/gate.2bpp"
Gate_Block:        INCBIN "gfx/blocksets/gate.bst"


SECTION "bank1B",ROMX,BANK[$1B]

Facility_GFX:      INCBIN "gfx/tilesets/facility.2bpp"
Facility_Block:    INCBIN "gfx/blocksets/facility.bst"
Cemetery_GFX:      INCBIN "gfx/tilesets/cemetery.2bpp"
Cemetery_Block:    INCBIN "gfx/blocksets/cemetery.bst"
Cavern_GFX:        INCBIN "gfx/tilesets/cavern.2bpp"
Cavern_Block:      INCBIN "gfx/blocksets/cavern.bst"
Ship_GFX:          INCBIN "gfx/tilesets/ship.2bpp"
Ship_Block:        INCBIN "gfx/blocksets/ship.bst"
PrintHouse_GFX:    INCBIN "gfx/tilesets/print_house.2bpp"
PrintHouse_Block:  INCBIN "gfx/blocksets/print_house.bst"


SECTION "bank1C",ROMX,BANK[$1C]

INCLUDE "engine/hall_of_fame.asm"
INCLUDE "engine/overworld/healing_machine.asm"
INCLUDE "engine/overworld/player_animations.asm"
INCLUDE "engine/battle/ghost_marowak_anim.asm"
INCLUDE "engine/battle/battle_transitions.asm"
INCLUDE "engine/town_map.asm"
INCLUDE "engine/mon_party_sprites.asm"
INCLUDE "engine/save.asm"


SECTION "bank1D",ROMX,BANK[$1D]

CopycatsHouse1FBlocks: INCBIN "maps/SaffronCopycatsHouse1F.blk"

CinnabarMartBlocks: INCBIN "maps/CinnabarMart.blk"
PewterMartBlocks: INCBIN "maps/PewterMart.blk"

FuchsiaHouse1Blocks: INCBIN "maps/FuchsiaBillsGrandpasHouse.blk"

CinnabarPokecenterBlocks:
FuchsiaPokecenterBlocks: INCBIN "maps/CinnabarPokecenter.blk"

CeruleanHouse2Blocks: INCBIN "maps/CeruleanBadgeHouse.blk"

INCLUDE "engine/HoF_room_pc.asm"

INCLUDE "engine/status_ailments.asm"

INCLUDE "engine/items/itemfinder.asm"

INCLUDE "scripts/ceruleancity2.asm"

INCLUDE "data/maps/headers/ViridianGym.asm"
INCLUDE "scripts/ViridianGym.asm"
INCLUDE "data/maps/objects/ViridianGym.asm"
ViridianGymBlocks: INCBIN "maps/ViridianGym.blk"

INCLUDE "data/maps/headers/PewterMart.asm"
INCLUDE "scripts/PewterMart.asm"
INCLUDE "data/maps/objects/PewterMart.asm"

INCLUDE "data/maps/headers/CeruleanCave1F.asm"
INCLUDE "scripts/CeruleanCave1F.asm"
INCLUDE "data/maps/objects/CeruleanCave1F.asm"
UnknownDungeon1Blocks: INCBIN "maps/CeruleanCave1F.blk"

INCLUDE "data/maps/headers/CeruleanBadgeHouse.asm"
INCLUDE "scripts/CeruleanBadgeHouse.asm"
INCLUDE "data/maps/objects/CeruleanBadgeHouse.asm"

INCLUDE "engine/menu/vending_machine.asm"

INCLUDE "data/maps/headers/FuchsiaBillsGrandpasHouse.asm"
INCLUDE "scripts/FuchsiaBillsGrandpasHouse.asm"
INCLUDE "data/maps/objects/FuchsiaBillsGrandpasHouse.asm"

INCLUDE "data/maps/headers/FuchsiaPokecenter.asm"
INCLUDE "scripts/FuchsiaPokecenter.asm"
INCLUDE "data/maps/objects/FuchsiaPokecenter.asm"

INCLUDE "data/maps/headers/FuchsiaWardensHouse.asm"
INCLUDE "scripts/FuchsiaWardensHouse.asm"
INCLUDE "data/maps/objects/FuchsiaWardensHouse.asm"
FuchsiaHouse2Blocks: INCBIN "maps/FuchsiaWardensHouse.blk"

INCLUDE "data/maps/headers/SafariZoneGate.asm"
INCLUDE "scripts/SafariZoneGate.asm"
INCLUDE "data/maps/objects/SafariZoneGate.asm"
SafariZoneEntranceBlocks: INCBIN "maps/SafariZoneGate.blk"

INCLUDE "data/maps/headers/FuchsiaGym.asm"
INCLUDE "scripts/FuchsiaGym.asm"
INCLUDE "data/maps/objects/FuchsiaGym.asm"
FuchsiaGymBlocks: INCBIN "maps/FuchsiaGym.blk"

INCLUDE "data/maps/headers/FuchsiaMeetingRoom.asm"
INCLUDE "scripts/FuchsiaMeetingRoom.asm"
INCLUDE "data/maps/objects/FuchsiaMeetingRoom.asm"
FuchsiaMeetingRoomBlocks: INCBIN "maps/FuchsiaMeetingRoom.blk"

INCLUDE "data/maps/headers/CinnabarGym.asm"
INCLUDE "scripts/CinnabarGym.asm"
INCLUDE "data/maps/objects/CinnabarGym.asm"
CinnabarGymBlocks: INCBIN "maps/CinnabarGym.blk"

INCLUDE "data/maps/headers/CinnabarLab.asm"
INCLUDE "scripts/CinnabarLab.asm"
INCLUDE "data/maps/objects/CinnabarLab.asm"
CinnabarLabBlocks: INCBIN "maps/CinnabarLab.blk"

INCLUDE "data/maps/headers/CinnabarLabTradeRoom.asm"
INCLUDE "scripts/CinnabarLabTradeRoom.asm"
INCLUDE "data/maps/objects/CinnabarLabTradeRoom.asm"
CinnabarLabTradeRoomBlocks: INCBIN "maps/CinnabarLabTradeRoom.blk"

INCLUDE "data/maps/headers/CinnabarLabMetronomeRoom.asm"
INCLUDE "scripts/CinnabarLabMetronomeRoom.asm"
INCLUDE "data/maps/objects/CinnabarLabMetronomeRoom.asm"
CinnabarLabMetronomeRoomBlocks: INCBIN "maps/CinnabarLabMetronomeRoom.blk"

INCLUDE "data/maps/headers/CinnabarLabFossilRoom.asm"
INCLUDE "scripts/CinnabarLabFossilRoom.asm"
INCLUDE "data/maps/objects/CinnabarLabFossilRoom.asm"
CinnabarLabFossilRoomBlocks: INCBIN "maps/CinnabarLabFossilRoom.blk"

INCLUDE "data/maps/headers/CinnabarPokecenter.asm"
INCLUDE "scripts/CinnabarPokecenter.asm"
INCLUDE "data/maps/objects/CinnabarPokecenter.asm"

INCLUDE "data/maps/headers/CinnabarMart.asm"
INCLUDE "scripts/CinnabarMart.asm"
INCLUDE "data/maps/objects/CinnabarMart.asm"

INCLUDE "data/maps/headers/SaffronCopycatsHouse1F.asm"
INCLUDE "scripts/SaffronCopycatsHouse1F.asm"
INCLUDE "data/maps/objects/SaffronCopycatsHouse1F.asm"

INCLUDE "data/maps/headers/IndigoChampionsRoom.asm"
INCLUDE "scripts/IndigoChampionsRoom.asm"
INCLUDE "data/maps/objects/IndigoChampionsRoom.asm"
RivalBlocks: INCBIN "maps/IndigoChampionsRoom.blk"

INCLUDE "data/maps/headers/IndigoLoreleisRoom.asm"
INCLUDE "scripts/IndigoLoreleisRoom.asm"
INCLUDE "data/maps/objects/IndigoLoreleisRoom.asm"
LoreleiBlocks: INCBIN "maps/IndigoLoreleisRoom.blk"

INCLUDE "data/maps/headers/IndigoBrunosRoom.asm"
INCLUDE "scripts/IndigoBrunosRoom.asm"
INCLUDE "data/maps/objects/IndigoBrunosRoom.asm"
BrunoBlocks: INCBIN "maps/IndigoBrunosRoom.blk"

INCLUDE "data/maps/headers/IndigoAgathasRoom.asm"
INCLUDE "scripts/IndigoAgathasRoom.asm"
INCLUDE "data/maps/objects/IndigoAgathasRoom.asm"
AgathaBlocks: INCBIN "maps/IndigoAgathasRoom.blk"

INCLUDE "data/maps/headers/Route16West.asm"
INCLUDE "scripts/Route16West.asm"
INCLUDE "data/maps/objects/Route16West.asm"
Route16WestBlocks: INCBIN "maps/Route16West.blk"

INCLUDE "data/maps/headers/Route16WestHouse.asm"
INCLUDE "scripts/Route16WestHouse.asm"
INCLUDE "data/maps/objects/Route16WestHouse.asm"
Route16WestHouseBlocks: INCBIN "maps/Route16WestHouse.blk"

INCLUDE "data/maps/headers/Route16WestGate.asm"
INCLUDE "scripts/Route16WestGate.asm"
INCLUDE "data/maps/objects/Route16WestGate.asm"
Route16WestGateBlocks: INCBIN "maps/Route16WestGate.blk"

INCLUDE "engine/menu/league_pc.asm"

INCLUDE "engine/overworld/hidden_items.asm"
INCLUDE "engine/evolution.asm"


SECTION "bank1E",ROMX,BANK[$1E]

INCLUDE "engine/battle/animations.asm"

INCLUDE "engine/overworld/cut2.asm"
INCLUDE "engine/overworld/ssanne.asm"

INCLUDE "data/moves/animations.asm"


SECTION "Engine Spillover", ROMX

;joenote - adding female trainer sprites
FPlayerCharacterTitleGraphics:   INCBIN "gfx/mainmenu/player_title_f.2bpp"
FPlayerCharacterTitleGraphicsEnd:
RedPicFBack::          INCBIN "gfx/trainerback/redb_f.pic"
RedPicFFront::         INCBIN "gfx/trainer/red_f.pic"
RedFSprite:            INCBIN "gfx/sprites/redf.2bpp"
RedFCyclingSprite:     INCBIN "gfx/sprites/cyclingf.2bpp"
SurfingFSprite:        INCBIN "gfx/sprites/surfingf.2bpp"

RedFishingTilesFront: INCBIN "gfx/tiles/red_fishing_tile_front.2bpp"
RedFishingTilesBack:  INCBIN "gfx/tiles/red_fishing_tile_back.2bpp"
RedFishingTilesSide:  INCBIN "gfx/tiles/red_fishing_tile_side.2bpp"
RedFishingRodTiles:   INCBIN "gfx/tiles/red_fishingrod_tiles.2bpp"

RedFFishingTilesFront: INCBIN "gfx/tiles/redF_fishing_tile_front.2bpp"
RedFFishingTilesBack:  INCBIN "gfx/tiles/redF_fishing_tile_back.2bpp"
RedFFishingTilesSide:  INCBIN "gfx/tiles/redF_fishing_tile_side.2bpp"

INCLUDE "engine/menu/item_descriptions.asm"
INCLUDE "custom_functions/func_soundtest.asm"
INCLUDE "custom_functions/func_enhancedcolor.asm"


SECTION "bank2D",ROMX,BANK[$2D]	;joenote - This is a known empty bank. Going to start moving stuff here

;joenote - moved this out of trainer_ai.asm in bank $E to here. 
;Now there is lots of space for custom trainers and rosters
INCLUDE "engine/battle/read_trainer_party.asm"
INCLUDE "data/moves/trainer_moves.asm"
INCLUDE "data/battle/trainer_parties.asm"

INCLUDE "engine/battle/draw_hud_pokeball_gfx.asm"

INCLUDE "constants/pic_banks/pic_items.asm"

SECTION "bank2E",ROMX,BANK[$2E]	
;gbcnote - This bank will hold the bg map attributes for the gameboy color among other stuff

;include the bgmap files from pokemon yellow
INCLUDE "data/maps/bg_map_attributes.asm"
INCLUDE "engine/bg_map_attributes.asm"

INCLUDE "engine/gamefreak.asm"	;gbcnote - moved here to make space
INCLUDE "engine/in_game_trades.asm"	;joenote - moved here to make space
INCLUDE "engine/learn_move.asm"	;joenote - moved in order to have more space
INCLUDE "engine/overworld/elevator.asm"	;joenote - moving this to make space

INCLUDE "custom_functions/func_gamma.asm"
INCLUDE "custom_functions/func_extra_menu.asm"
INCLUDE "custom_functions/func_move_secrets.asm"
INCLUDE "custom_functions/func_linkbattlecomms.asm"
INCLUDE "data/items/item_prices.asm"
INCLUDE "text/item_names.asm"


SECTION "Pics 1", ROMX, BANK[PICS_1]

INCLUDE "constants/pic_banks/pic1.asm"


SECTION "Pics 2", ROMX, BANK[PICS_2]

INCLUDE "constants/pic_banks/pic2.asm"


SECTION "Pics 3", ROMX, BANK[PICS_3]

INCLUDE "constants/pic_banks/pic3.asm"


SECTION "Pics 4", ROMX, BANK[PICS_4]

INCLUDE "constants/pic_banks/pic4.asm"


SECTION "Pics 5", ROMX, BANK[PICS_5]

INCLUDE "constants/pic_banks/pic5.asm"


SECTION "Pics 6", ROMX, BANK[PICS_6]

INCLUDE "constants/pic_banks/pic6.asm"


SECTION "Pics 7", ROMX, BANK[PICS_7]

INCLUDE "constants/pic_banks/pic7.asm"

SECTION "Pics 8", ROMX

INCLUDE "constants/pic_banks/pic8.asm"


SECTION "bank32",ROMX,BANK[$32]

INCLUDE "custom_functions/func_bag.asm"
INCLUDE "custom_functions/func_emuchecks.asm"
INCLUDE "engine/overworld/cut3.asm"
INCLUDE "engine/menu/multi_choice_menu.asm"
INCLUDE "engine/menu/text_multi_button_prompt.asm"
INCLUDE "engine/menu/change_box_menu.asm"
INCLUDE "engine/items/tm_prices.asm"
INCLUDE "data/maps/collision_tile_ids.asm"

Lab_GFX:           INCBIN "gfx/tilesets/lab.2bpp"
Lab_Block:         INCBIN "gfx/blocksets/lab.bst"
Club_GFX:          INCBIN "gfx/tilesets/club.2bpp"
Club_Block:        INCBIN "gfx/blocksets/club.bst"
Underground_GFX:   INCBIN "gfx/tilesets/underground.2bpp"
Underground_Block: INCBIN "gfx/blocksets/underground.bst"
Reactor_GFX:       INCBIN "gfx/tilesets/reactor.2bpp"
Reactor_Block:     INCBIN "gfx/blocksets/reactor.bst"


SECTION "PARTY ICONS 1", ROMX

MonIcons::
INCBIN "gfx/pokemon/icons/null.2bpp"
INCBIN "gfx/pokemon/icons/bulbasaur.2bpp"
INCBIN "gfx/pokemon/icons/ivysaur.2bpp"
INCBIN "gfx/pokemon/icons/venusaur.2bpp"
INCBIN "gfx/pokemon/icons/charmander.2bpp"
INCBIN "gfx/pokemon/icons/charmeleon.2bpp"
INCBIN "gfx/pokemon/icons/charizard.2bpp"
INCBIN "gfx/pokemon/icons/squirtle.2bpp"
INCBIN "gfx/pokemon/icons/wartortle.2bpp"
INCBIN "gfx/pokemon/icons/blastoise.2bpp"
INCBIN "gfx/pokemon/icons/caterpie.2bpp"
INCBIN "gfx/pokemon/icons/metapod.2bpp"
INCBIN "gfx/pokemon/icons/butterfree.2bpp"
INCBIN "gfx/pokemon/icons/weedle.2bpp"
INCBIN "gfx/pokemon/icons/kakuna.2bpp"
INCBIN "gfx/pokemon/icons/beedrill.2bpp"
INCBIN "gfx/pokemon/icons/pidgey.2bpp"
INCBIN "gfx/pokemon/icons/pidgeotto.2bpp"
INCBIN "gfx/pokemon/icons/pidgeot.2bpp"
INCBIN "gfx/pokemon/icons/rattata.2bpp"
INCBIN "gfx/pokemon/icons/raticate.2bpp"
INCBIN "gfx/pokemon/icons/spearow.2bpp"
INCBIN "gfx/pokemon/icons/fearow.2bpp"
INCBIN "gfx/pokemon/icons/ekans.2bpp"
INCBIN "gfx/pokemon/icons/arbok.2bpp"
INCBIN "gfx/pokemon/icons/pikachu.2bpp"
INCBIN "gfx/pokemon/icons/raichu.2bpp"
INCBIN "gfx/pokemon/icons/gorochu.2bpp"
INCBIN "gfx/pokemon/icons/sandshrew.2bpp"
INCBIN "gfx/pokemon/icons/sandslash.2bpp"
INCBIN "gfx/pokemon/icons/nidoran_f.2bpp"
INCBIN "gfx/pokemon/icons/nidorina.2bpp"
INCBIN "gfx/pokemon/icons/nidoqueen.2bpp"
INCBIN "gfx/pokemon/icons/nidoran_m.2bpp"
INCBIN "gfx/pokemon/icons/nidorino.2bpp"
INCBIN "gfx/pokemon/icons/nidoking.2bpp"
INCBIN "gfx/pokemon/icons/clefairy.2bpp"
INCBIN "gfx/pokemon/icons/clefable.2bpp"
INCBIN "gfx/pokemon/icons/vulpix.2bpp"
INCBIN "gfx/pokemon/icons/ninetales.2bpp"
INCBIN "gfx/pokemon/icons/jigglypuff.2bpp"
INCBIN "gfx/pokemon/icons/wigglytuff.2bpp"
INCBIN "gfx/pokemon/icons/zubat.2bpp"
INCBIN "gfx/pokemon/icons/golbat.2bpp"
INCBIN "gfx/pokemon/icons/crobat.2bpp"
INCBIN "gfx/pokemon/icons/oddish.2bpp"
INCBIN "gfx/pokemon/icons/gloom.2bpp"
INCBIN "gfx/pokemon/icons/vileplume.2bpp"
INCBIN "gfx/pokemon/icons/paras.2bpp"
INCBIN "gfx/pokemon/icons/parasect.2bpp"
INCBIN "gfx/pokemon/icons/venonat.2bpp"
INCBIN "gfx/pokemon/icons/venomoth.2bpp"
INCBIN "gfx/pokemon/icons/diglett.2bpp"
INCBIN "gfx/pokemon/icons/dugtrio.2bpp"
INCBIN "gfx/pokemon/icons/meowth.2bpp"
INCBIN "gfx/pokemon/icons/persian.2bpp"
INCBIN "gfx/pokemon/icons/psyduck.2bpp"
INCBIN "gfx/pokemon/icons/golduck.2bpp"
INCBIN "gfx/pokemon/icons/mankey.2bpp"
INCBIN "gfx/pokemon/icons/primeape.2bpp"
INCBIN "gfx/pokemon/icons/annihilape.2bpp"
INCBIN "gfx/pokemon/icons/growlithe.2bpp"
INCBIN "gfx/pokemon/icons/arcanine.2bpp"
INCBIN "gfx/pokemon/icons/houndour.2bpp"
INCBIN "gfx/pokemon/icons/houndoom.2bpp"
INCBIN "gfx/pokemon/icons/poliwag.2bpp"
INCBIN "gfx/pokemon/icons/poliwhirl.2bpp"
INCBIN "gfx/pokemon/icons/poliwrath.2bpp"
INCBIN "gfx/pokemon/icons/abra.2bpp"
INCBIN "gfx/pokemon/icons/kadabra.2bpp"
INCBIN "gfx/pokemon/icons/alakazam.2bpp"
INCBIN "gfx/pokemon/icons/machop.2bpp"
INCBIN "gfx/pokemon/icons/machoke.2bpp"
INCBIN "gfx/pokemon/icons/machamp.2bpp"
INCBIN "gfx/pokemon/icons/bellsprout.2bpp"
INCBIN "gfx/pokemon/icons/weepinbell.2bpp"
INCBIN "gfx/pokemon/icons/victreebel.2bpp"
INCBIN "gfx/pokemon/icons/tentacool.2bpp"
INCBIN "gfx/pokemon/icons/tentacruel.2bpp"
INCBIN "gfx/pokemon/icons/geodude.2bpp"
INCBIN "gfx/pokemon/icons/graveler.2bpp"
INCBIN "gfx/pokemon/icons/golem.2bpp"
INCBIN "gfx/pokemon/icons/slugma.2bpp"
INCBIN "gfx/pokemon/icons/magcargo.2bpp"
INCBIN "gfx/pokemon/icons/ponyta.2bpp"
INCBIN "gfx/pokemon/icons/rapidash.2bpp"
INCBIN "gfx/pokemon/icons/slowpoke.2bpp"
INCBIN "gfx/pokemon/icons/slowbro.2bpp"
INCBIN "gfx/pokemon/icons/slowking.2bpp"
INCBIN "gfx/pokemon/icons/magnemite.2bpp"
INCBIN "gfx/pokemon/icons/magneton.2bpp"
INCBIN "gfx/pokemon/icons/farfetchd.2bpp"
INCBIN "gfx/pokemon/icons/doduo.2bpp"
INCBIN "gfx/pokemon/icons/dodrio.2bpp"
INCBIN "gfx/pokemon/icons/seel.2bpp"
INCBIN "gfx/pokemon/icons/dewgong.2bpp"
INCBIN "gfx/pokemon/icons/grimer.2bpp"
INCBIN "gfx/pokemon/icons/muk.2bpp"
INCBIN "gfx/pokemon/icons/shellder.2bpp"
INCBIN "gfx/pokemon/icons/cloyster.2bpp"
INCBIN "gfx/pokemon/icons/gastly.2bpp"
INCBIN "gfx/pokemon/icons/haunter.2bpp"
INCBIN "gfx/pokemon/icons/gengar.2bpp"
INCBIN "gfx/pokemon/icons/misdreavus.2bpp"
INCBIN "gfx/pokemon/icons/onix.2bpp"
INCBIN "gfx/pokemon/icons/steelix.2bpp"
INCBIN "gfx/pokemon/icons/drowzee.2bpp"
INCBIN "gfx/pokemon/icons/hypno.2bpp"
INCBIN "gfx/pokemon/icons/krabby.2bpp"
INCBIN "gfx/pokemon/icons/kingler.2bpp"
INCBIN "gfx/pokemon/icons/voltorb.2bpp"
INCBIN "gfx/pokemon/icons/electrode.2bpp"
INCBIN "gfx/pokemon/icons/exeggcute.2bpp"
INCBIN "gfx/pokemon/icons/exeggutor.2bpp"
INCBIN "gfx/pokemon/icons/cubone.2bpp"
INCBIN "gfx/pokemon/icons/marowak.2bpp"
INCBIN "gfx/pokemon/icons/marowrath.2bpp"
INCBIN "gfx/pokemon/icons/hitmonlee.2bpp"
INCBIN "gfx/pokemon/icons/hitmonchan.2bpp"
INCBIN "gfx/pokemon/icons/lickitung.2bpp"
INCBIN "gfx/pokemon/icons/lickilicky.2bpp"
INCBIN "gfx/pokemon/icons/koffing.2bpp"
INCBIN "gfx/pokemon/icons/weezing.2bpp"
INCBIN "gfx/pokemon/icons/rhyhorn.2bpp"
INCBIN "gfx/pokemon/icons/rhydon.2bpp"
INCBIN "gfx/pokemon/icons/chansey.2bpp"
INCBIN "gfx/pokemon/icons/tangela.2bpp"
INCBIN "gfx/pokemon/icons/tangrowth.2bpp"

SECTION "PARTY ICONS 2", ROMX

MonIcons2::
INCBIN "gfx/pokemon/icons/kangaskhan.2bpp"
INCBIN "gfx/pokemon/icons/horsea.2bpp"
INCBIN "gfx/pokemon/icons/seadra.2bpp"
INCBIN "gfx/pokemon/icons/kingdra.2bpp"
INCBIN "gfx/pokemon/icons/goldeen.2bpp"
INCBIN "gfx/pokemon/icons/seaking.2bpp"
INCBIN "gfx/pokemon/icons/staryu.2bpp"
INCBIN "gfx/pokemon/icons/starmie.2bpp"
INCBIN "gfx/pokemon/icons/mr_mime.2bpp"
INCBIN "gfx/pokemon/icons/scyther.2bpp"
INCBIN "gfx/pokemon/icons/scizor.2bpp"
INCBIN "gfx/pokemon/icons/jynx.2bpp"
INCBIN "gfx/pokemon/icons/electabuzz.2bpp"
INCBIN "gfx/pokemon/icons/magmar.2bpp"
INCBIN "gfx/pokemon/icons/pinsir.2bpp"
INCBIN "gfx/pokemon/icons/plux.2bpp"
INCBIN "gfx/pokemon/icons/heracross.2bpp"
INCBIN "gfx/pokemon/icons/tauros.2bpp"
INCBIN "gfx/pokemon/icons/magikarp.2bpp"
INCBIN "gfx/pokemon/icons/gyarados.2bpp"
INCBIN "gfx/pokemon/icons/lapras.2bpp"
INCBIN "gfx/pokemon/icons/marill.2bpp"
INCBIN "gfx/pokemon/icons/azumarill.2bpp"
INCBIN "gfx/pokemon/icons/sneasel.2bpp"
INCBIN "gfx/pokemon/icons/ditto.2bpp"
INCBIN "gfx/pokemon/icons/eevee.2bpp"
INCBIN "gfx/pokemon/icons/vaporeon.2bpp"
INCBIN "gfx/pokemon/icons/jolteon.2bpp"
INCBIN "gfx/pokemon/icons/flareon.2bpp"
INCBIN "gfx/pokemon/icons/porygon.2bpp"
INCBIN "gfx/pokemon/icons/umbreon.2bpp"
INCBIN "gfx/pokemon/icons/espeon.2bpp"
INCBIN "gfx/pokemon/icons/omanyte.2bpp"
INCBIN "gfx/pokemon/icons/omastar.2bpp"
INCBIN "gfx/pokemon/icons/kabuto.2bpp"
INCBIN "gfx/pokemon/icons/kabutops.2bpp"
INCBIN "gfx/pokemon/icons/aerodactyl.2bpp"
INCBIN "gfx/pokemon/icons/anchorage.2bpp"
INCBIN "gfx/pokemon/icons/wolfman.2bpp"
INCBIN "gfx/pokemon/icons/warwolf.2bpp"
INCBIN "gfx/pokemon/icons/snorlax.2bpp"
INCBIN "gfx/pokemon/icons/articuno.2bpp"
INCBIN "gfx/pokemon/icons/zapdos.2bpp"
INCBIN "gfx/pokemon/icons/moltres.2bpp"
INCBIN "gfx/pokemon/icons/dratini.2bpp"
INCBIN "gfx/pokemon/icons/dragonair.2bpp"
INCBIN "gfx/pokemon/icons/dragonite.2bpp"
INCBIN "gfx/pokemon/icons/mewtwo.2bpp"
INCBIN "gfx/pokemon/icons/larvitar.2bpp"
INCBIN "gfx/pokemon/icons/pupitar.2bpp"
INCBIN "gfx/pokemon/icons/tyranitar.2bpp"
INCBIN "gfx/pokemon/icons/lugia.2bpp"
INCBIN "gfx/pokemon/icons/hooh.2bpp"
INCBIN "gfx/pokemon/icons/mew.2bpp"
INCBIN "gfx/pokemon/icons/mewtwo_armor.2bpp"
INCBIN "gfx/pokemon/icons/missingno.2bpp"


SECTION "Other Sprites", ROMX

FossilKabutopsPic::    INCBIN "gfx/pokemon/other/fossilkabutops.pic"
FossilAerodactylPic::  INCBIN "gfx/pokemon/other/fossilaerodactyl.pic"
GhostPic::             INCBIN "gfx/pokemon/other/ghost.pic"
MissingnoPicFront::    INCBIN "gfx/pokemon/other/missingno.pic"
MissingnoPicBack::     INCBIN "gfx/pokemon/other/missingnob.pic"
MewtwoArmorPicFront::    INCBIN "gfx/pokemon/front/mewtwo_armor.pic"
MewtwoArmorPicBack::     INCBIN "gfx/pokemon/back/mewtwo_armorb.pic"


SECTION "NPC Sprites 3", ROMX

JennySprite:          INCBIN "gfx/sprites/jenny.2bpp"
JessieSprite:         INCBIN "gfx/sprites/jessie.2bpp"
JamesSprite:          INCBIN "gfx/sprites/james.2bpp"
ClefairySprite:       INCBIN "gfx/sprites/pokemons/clefairy.2bpp"
SlowbroSprite:        INCBIN "gfx/sprites/pokemons/slowbro.2bpp"
BirdSprite:           INCBIN "gfx/sprites/pokemons/bird.2bpp"
SnorlaxSprite:        INCBIN "gfx/sprites/pokemons/snorlax.2bpp"
OmanyteSprite:        INCBIN "gfx/sprites/pokemons/omanyte.2bpp"
OldAmberSprite:       INCBIN "gfx/sprites/pokemons/old_amber.2bpp"
ArticunoSprite:       INCBIN "gfx/sprites/pokemons/articuno.2bpp"
ChanseySprite:        INCBIN "gfx/sprites/pokemons/chansey.2bpp"
CuboneSprite:         INCBIN "gfx/sprites/pokemons/cubone.2bpp"
DoduoSprite:          INCBIN "gfx/sprites/pokemons/doduo.2bpp"
FearowSprite:         INCBIN "gfx/sprites/pokemons/fearow.2bpp"
JigglypuffSprite:     INCBIN "gfx/sprites/pokemons/jigglypuff.2bpp"
KangaskhanSprite:     INCBIN "gfx/sprites/pokemons/kangaskhan.2bpp"
LaprassSprite:        INCBIN "gfx/sprites/pokemons/lapras.2bpp"
MachokeSprite:        INCBIN "gfx/sprites/pokemons/machoke.2bpp"
MachopSprite:         INCBIN "gfx/sprites/pokemons/machop.2bpp"
MeowthSprite:         INCBIN "gfx/sprites/pokemons/meowth.2bpp"
MewtwoSprite:         INCBIN "gfx/sprites/pokemons/mewtwo.2bpp"
MoltresSprite:        INCBIN "gfx/sprites/pokemons/moltres.2bpp"
NidoranFSprite:       INCBIN "gfx/sprites/pokemons/nidoranF.2bpp"
NidoranMSprite:       INCBIN "gfx/sprites/pokemons/nidoranM.2bpp"
NidorinoSprite:       INCBIN "gfx/sprites/pokemons/nidorino.2bpp"
PidgeotSprite:        INCBIN "gfx/sprites/pokemons/pidgeot.2bpp"
PidgeySprite:         INCBIN "gfx/sprites/pokemons/pidgey.2bpp"
PikachuSprite:        INCBIN "gfx/sprites/pokemons/pikachu.2bpp"
PolywrathSprite:      INCBIN "gfx/sprites/pokemons/polywrath.2bpp"
PsyduckSprite:        INCBIN "gfx/sprites/pokemons/psyduck.2bpp"
SeelSprite:           INCBIN "gfx/sprites/pokemons/seel.2bpp"
SlowpokeSprite:       INCBIN "gfx/sprites/pokemons/slowpoke.2bpp"
SpearowSprite:        INCBIN "gfx/sprites/pokemons/spearow.2bpp"
VoltorbSprite:        INCBIN "gfx/sprites/pokemons/voltorb.2bpp"
WigglytuffSprite:     INCBIN "gfx/sprites/pokemons/wigglytuff.2bpp"
ZapdosSprite:         INCBIN "gfx/sprites/pokemons/zapdos.2bpp"
MewSprite:            INCBIN "gfx/sprites/pokemons/mew.2bpp"
HoohSprite:           INCBIN "gfx/sprites/pokemons/hooh.2bpp"
BulbasaurSprite:      INCBIN "gfx/sprites/pokemons/bulbasaur.2bpp"
OddishSprite:         INCBIN "gfx/sprites/pokemons/oddish.2bpp"
SandshrewSprite:      INCBIN "gfx/sprites/pokemons/sandshrew.2bpp"


SECTION "NPC Sprites 4", ROMX

SoldierSprite:        INCBIN "gfx/sprites/soldier.2bpp"
KimonoWomanSprite:    INCBIN "gfx/sprites/kimonowoman.2bpp"
BrockSprite:          INCBIN "gfx/sprites/brock.2bpp"
MistySprite:          INCBIN "gfx/sprites/misty.2bpp"
SurgeSprite:          INCBIN "gfx/sprites/surge.2bpp"
ErikaSprite:          INCBIN "gfx/sprites/erika.2bpp"
SabrinaSprite:        INCBIN "gfx/sprites/sabrina.2bpp"
KogaSprite:           INCBIN "gfx/sprites/koga.2bpp"
BlaineSprite:         INCBIN "gfx/sprites/blaine.2bpp"
BurglarSprite:        INCBIN "gfx/sprites/burglar.2bpp"
NerdSprite:           INCBIN "gfx/sprites/nerd.2bpp"
JugglerSprite:        INCBIN "gfx/sprites/juggler.2bpp"
TamerSprite:          INCBIN "gfx/sprites/tamer.2bpp"
SachaSprite:          INCBIN "gfx/sprites/sacha.2bpp"


SECTION "Type Icons", ROMX

NormalTypeIcon::     INCBIN "gfx/tiles/type_icons/normal.2bpp"
FightingTypeIcon::   INCBIN "gfx/tiles/type_icons/fighting.2bpp"
FlyingTypeIcon::     INCBIN "gfx/tiles/type_icons/flying.2bpp"
PoisonTypeIcon::     INCBIN "gfx/tiles/type_icons/poison.2bpp"
GroundTypeIcon::     INCBIN "gfx/tiles/type_icons/ground.2bpp"
RockTypeIcon::       INCBIN "gfx/tiles/type_icons/rock.2bpp"
TypelessIcon::       INCBIN "gfx/tiles/type_icons/typeless.2bpp"
BugTypeIcon::        INCBIN "gfx/tiles/type_icons/bug.2bpp"
GhostTypeIcon::      INCBIN "gfx/tiles/type_icons/ghost.2bpp"
FireTypeIcon::       INCBIN "gfx/tiles/type_icons/fire.2bpp"
WaterTypeIcon::      INCBIN "gfx/tiles/type_icons/water.2bpp"
GrassTypeIcon::      INCBIN "gfx/tiles/type_icons/grass.2bpp"
ElectricTypeIcon::   INCBIN "gfx/tiles/type_icons/electric.2bpp"
PsychicTypeIcon::    INCBIN "gfx/tiles/type_icons/psychic_gbc.2bpp"
IceTypeIcon::        INCBIN "gfx/tiles/type_icons/ice.2bpp"
DragonTypeIcon::     INCBIN "gfx/tiles/type_icons/dragon.2bpp"
SteelTypeIcon::      INCBIN "gfx/tiles/type_icons/steel.2bpp"
DarkTypeIcon::       INCBIN "gfx/tiles/type_icons/dark.2bpp"


SECTION "Menu Prompt Graphics", ROMX

PokedexPromptGraphics::  INCBIN "gfx/tiles/prompts_pokedex.2bpp"
PokedexPromptGraphicsEnd::
MovedexPromptGraphics::  INCBIN "gfx/tiles/prompts_movedex.2bpp"
MovedexPromptGraphicsEnd::
MovedexUI::          INCBIN "gfx/tiles/movedex_ui.1bpp"
MovedexUIEnd::
PokedexDataUI::	INCBIN "gfx/tiles/left_right.1bpp"
PokedexDataUIEnd::
MapAreasUI::	INCBIN "gfx/tiles/area_type_ui.2bpp"
MapAreasUIEnd::
FishingWaterIcons:: INCBIN "gfx/tiles/mon_fishing_water_icons.1bpp"
ExtraMenuBorderConnectors:: INCBIN "gfx/tiles/extra_menu_border_connectors.2bpp"
FromToChangeBoxPrompt:: INCBIN "gfx/tiles/from_to_change_box_prompt.2bpp"

TradingAnimationGraphics:
INCBIN "gfx/tiles/game_boy.2bpp"
INCBIN "gfx/tiles/link_cable.2bpp"
TradingAnimationGraphicsEnd:
; Pokeball traveling through the link cable.
TradingAnimationGraphics2: INCBIN "gfx/tiles/trade2.2bpp"
TradingAnimationGraphics2End:

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;this is a bunch of custom functions and stuff, so leave it all together in the same bank
INCLUDE "custom_functions/func_ai.asm"
INCLUDE "custom_functions/func_battle.asm"
INCLUDE "custom_functions/func_enc_gen.asm"
INCLUDE "custom_functions/func_misc.asm"
INCLUDE "custom_functions/func_monlists.asm"
INCLUDE "custom_functions/func_overworld.asm"
INCLUDE "custom_functions/func_shiny.asm"
INCLUDE "custom_functions/func_nuzlocke.asm"
INCLUDE "custom_functions/func_stat_reset.asm"
INCLUDE "engine/battle/stats_functions.asm"
INCLUDE "engine/battle/exp_bar_print.asm"
INCLUDE "custom_functions/fisher_yates.asm"
INCLUDE "engine/battle/load_pics.asm"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

INCLUDE "engine/menu/draw_badges.asm"
INCLUDE "engine/overworld/animated_tiles.asm"
INCLUDE "text/options_info.asm"
INCLUDE "custom_functions/func_special_battle_effet.asm"

RedPicFront:: INCBIN "gfx/trainer/red.pic"
ShrinkPic1::  INCBIN "gfx/trainer/shrink1.pic"
ShrinkPic2::  INCBIN "gfx/trainer/shrink2.pic"


SECTION "Expanded Tilesets", ROMX

Lobby_GFX:         INCBIN "gfx/tilesets/lobby.2bpp"
Lobby_Block:       INCBIN "gfx/blocksets/lobby.bst"
Forest_GFX:        INCBIN "gfx/tilesets/forest.2bpp"
Forest_Block:      INCBIN "gfx/blocksets/forest.bst"
Alpha_GFX:         INCBIN "gfx/tilesets/alpha.2bpp"
Alpha_Block:       INCBIN "gfx/blocksets/alpha.bst"
ShipPort_GFX:      INCBIN "gfx/tilesets/ship_port.2bpp"
ShipPort_Block:    INCBIN "gfx/blocksets/ship_port.bst"


SECTION "Expanded Tilesets 2", ROMX

Volcano_GFX:       INCBIN "gfx/tilesets/volcano.2bpp"
Volcano_Block:     INCBIN "gfx/blocksets/volcano.bst"


SECTION "SGB Border", ROMX

INCLUDE "engine/palettes.asm"
INCLUDE "engine/menu/bills_pc.asm"
INCLUDE "engine/overworld/follower.asm"
INCLUDE "data/pokemons/follower_sheets.asm"
INCLUDE "engine/overworld/map_sprites.asm"

SECTION "Moves", ROMX

INCLUDE "engine/evos_moves.asm"
RedPicBack::           INCBIN "gfx/trainerback/redb.pic"
OldManPic::            INCBIN "gfx/trainerback/oldman.pic"

INCLUDE "text/tmhm_names.asm"	;joenote - adding name list for tm and hm items
tmhmNamesEnd:

INCLUDE "data/wildPokemons/super_rod.asm"	;joenote - moving all the super rod data here

;joenote - adding exp bar
EXPBarGraphics:  INCBIN "gfx/tiles/exp_bar.2bpp"
EXPBarGraphicsEnd:

StatsGraphics:: INCBIN "gfx/tiles/font_status_screen.2bpp"
StatsGraphicsEnd::

KeysLogoGraphics:: INCBIN "gfx/tiles/keys_logo.2bpp"
KeysLogoGraphicsEnd::

SECTION "GB Printer", ROMX

INCLUDE "engine/printer/serial.asm"
INCLUDE "engine/printer/printer.asm"
INCLUDE "engine/printer/printer2.asm"
INCLUDE "engine/printer/printer_menu.asm"

SECTION "Photo Viewer", ROMX

INCLUDE "engine/photo_viewer.asm"
INCLUDE "data/photo.asm"
INCLUDE "data/places.asm"
INCLUDE "engine/menu/photo_album.asm"

INCLUDE "gfx/photo.asm"
INCLUDE "gfx/places.asm"
