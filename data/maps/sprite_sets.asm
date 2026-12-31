MapSpriteSets:
	db $01 ; PALLET_TOWN
	db $01 ; VIRIDIAN_CITY
	db $02 ; PEWTER_CITY
	db $0c ; CERULEAN_CITY
	db $03 ; LAVENDER_TOWN
	db $0d ; VERMILION_CITY
	db $05 ; CELADON_CITY
	db $07 ; SAFFRON_CITY
	db $0a ; FUCHSIA_CITY
	db $01 ; CINNABAR_ISLAND
	db $06 ; INDIGO_PLATEAU
	db $03 ; FORGOTTEN_TOWN
	db $01 ; ROUTE_1
	db $f1 ; ROUTE_2
	db $09 ; ROUTE_3
	db $02 ; ROUTE_4
	db $f9 ; ROUTE_5
	db $fa ; ROUTE_6
	db $fb ; ROUTE_7
	db $fc ; ROUTE_8
	db $06 ; ROUTE_9
	db $02 ; ROUTE_10
	db $f2 ; ROUTE_10_SOUTH
	db $f3 ; ROUTE_11
	db $f4 ; ROUTE_12
	db $08 ; ROUTE_13
	db $08 ; ROUTE_14
	db $f5 ; ROUTE_15
	db $f6 ; ROUTE_16
	db $01 ; ROUTE_16_WEST
	db $01 ; FORGOTTEN_PASSAGE
	db $09 ; ROUTE_17
	db $f7 ; ROUTE_18
	db $0e ; ROUTE_19
	db $0e ; ROUTE_20
	db $0e ; ROUTE_21
	db $01 ; ROUTE_22
	db $06 ; ROUTE_23
	db $0f ; ROUTE_24
	db $0b ; BILLS_GARDEN
	db $0b ; MT_MOON_SQUARE
	db $02 ; HIDDEN_VILLAGE
	db $0f ; CERULEAN_CAPE
	db $0f ; ROUTE_25

; Format:
; 00: determines whether the map is split East/West or North/South
; $01 = East/West divide
; $02 = North/South divide
; 01: coordinate of dividing line
; 02: sprite set ID if in the West or North side
; 03: sprite set ID if in the East or South side
SplitMapSpriteSets:
	db $02,$25,$02,$01 ; $f1
	db $02,$01,$02,$03 ; $f2
	db $01,$39,$04,$08 ; $f3
	db $02,$15,$03,$08 ; $f4
	db $01,$08,$0A,$08 ; $f5
	db $01,$18,$09,$05 ; $f6
	db $01,$22,$09,$0a ; $f7
	db $01,$36,$01,$0a ; $f8 ; unused
	db $02,$21,$02,$07 ; $f9
	db $02,$02,$07,$04 ; $fa
	db $01,$11,$05,$07 ; $fb
	db $01,$03,$07,$03 ; $fc
	db $02,$03,$0b,$0f ; $fd ; unused

SpriteSets:
; 11 entry max, static takes the 2 last
; Duplicated entries need to always be last
; $01 SPRITESET_PALLET_VIRIDIAN
	db SPRITE_FOLLOWER
	db SPRITE_BLUE
	db SPRITE_YOUNGSTER
	db SPRITE_FAT_GUY
	db SPRITE_GAMBLER
	db SPRITE_GIRL
	db SPRITE_OAK
	db SPRITE_SWIMMER
	db SPRITE_COOL_TRAINER_M ; Free ?
	db SPRITE_BALL
	db SPRITE_LYING_OLD_MAN

; $02 SPRITESET_PEWTER
	db SPRITE_FOLLOWER
	db SPRITE_COOL_TRAINER_F
	db SPRITE_COOL_TRAINER_M
	db SPRITE_BLACK_HAIR_BOY
	db SPRITE_YOUNGSTER
	db SPRITE_LASS
	db SPRITE_JR_TRAINER_F
	db SPRITE_JR_TRAINER_F ; Free
	db SPRITE_BULBASAUR
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $03 SPRITESET_LAVENDER
	db SPRITE_FOLLOWER
	db SPRITE_LITTLE_GIRL
	db SPRITE_COOL_TRAINER_M
	db SPRITE_BLACK_HAIR_BOY
	db SPRITE_GAMBLER
	db SPRITE_LASS
	db SPRITE_HIKER
	db SPRITE_JR_TRAINER_F
	db SPRITE_JR_TRAINER_F ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $04 SPRITESET_ROUTE_6_ROUTE_11
	db SPRITE_FOLLOWER
	db SPRITE_JR_TRAINER_M
	db SPRITE_JR_TRAINER_F
	db SPRITE_YOUNGSTER
	db SPRITE_GAMBLER
	db SPRITE_BLACK_HAIR_BOY
	db SPRITE_ENGINEER
	db SPRITE_BUG_CATCHER
	db SPRITE_JR_TRAINER_M ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $05 SPRITESET_CELADON
	db SPRITE_FOLLOWER
	db SPRITE_LITTLE_GIRL
	db SPRITE_GIRL
	db SPRITE_FAT_GUY
	db SPRITE_FAT_BALD_GUY
	db SPRITE_OLD_PERSON
	db SPRITE_POLYWRATH
	db SPRITE_ROCKET
	db SPRITE_BIKER
	db SPRITE_RHYHORN
	db SPRITE_SNORLAX

; $06 SPRITESET_INDIGO
	db SPRITE_FOLLOWER
	db SPRITE_GYM_HELPER
	db SPRITE_GUARD
	db SPRITE_JR_TRAINER_F
	db SPRITE_JR_TRAINER_M
	db SPRITE_HIKER
	db SPRITE_SANDSHREW
	db SPRITE_BUG_CATCHER
	db SPRITE_WORKER
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $07 SPRITESET_SAFFRON
	db SPRITE_FOLLOWER
	db SPRITE_ROCKET
	db SPRITE_OAK_AIDE
	db SPRITE_LAPRAS_GIVER
	db SPRITE_KIMONO_WOMAN
	db SPRITE_GENTLEMAN
	db SPRITE_PIDGEOT
	db SPRITE_ROCKER
	db SPRITE_ROCKET ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $08 SPRITESET_SILENCE_BRIDGE
	db SPRITE_FOLLOWER
	db SPRITE_BIKER
	db SPRITE_COOL_TRAINER_M
	db SPRITE_BLACK_HAIR_BOY
	db SPRITE_COOL_TRAINER_F
	db SPRITE_FISHER
	db SPRITE_FOULARD_WOMAN
	db SPRITE_GAMBLER
	db SPRITE_BIRD_KEEPER
	db SPRITE_BALL
	db SPRITE_SNORLAX

; $09 SPRITESET_CYCLING_ROAD
	db SPRITE_FOLLOWER
	db SPRITE_BIKER
	db SPRITE_CUE_BALL
	db SPRITE_LASS
	db SPRITE_BLACK_HAIR_BOY
	db SPRITE_YOUNGSTER
	db SPRITE_BUG_CATCHER
	db SPRITE_BIKER ; Free
	db SPRITE_BIKER ; Free
	db SPRITE_SNORLAX
	db SPRITE_BALL

; $0a SPRITESET_FUCHSIA
	db SPRITE_FOLLOWER
	db SPRITE_YOUNGSTER
	db SPRITE_CHANSEY
	db SPRITE_FAT_GUY
	db SPRITE_WORKER
	db SPRITE_KANGASKHAN
	db SPRITE_SLOWPOKE
	db SPRITE_LAPRAS
	db SPRITE_BIRD_KEEPER
	db SPRITE_BALL
	db SPRITE_OMANYTE

; $0b SPRITESET_SPECIAL
	db SPRITE_FOLLOWER
	db SPRITE_SACHA
	db SPRITE_HOOH
	db SPRITE_PIKACHU
	db SPRITE_CLEFAIRY
	db SPRITE_YOUNGSTER
	db SPRITE_HIKER
	db SPRITE_CLEFAIRY ; Free
	db SPRITE_YOUNGSTER ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $0c SPRITESET_CERULEAN
	db SPRITE_FOLLOWER
	db SPRITE_COOL_TRAINER_M
	db SPRITE_BLACK_HAIR_BOY
	db SPRITE_BLUE
	db SPRITE_GUARD
	db SPRITE_WORKER
	db SPRITE_COOL_TRAINER_F
	db SPRITE_ROCKET
	db SPRITE_SLOWBRO
	db SPRITE_RHYHORN
	db SPRITE_RHYHORN ; Free

; $0d SPRITESET_VERMILION
	db SPRITE_FOLLOWER
	db SPRITE_GAMBLER
	db SPRITE_JENNY
	db SPRITE_MACHOP
	db SPRITE_SAILOR
	db SPRITE_SQUIRTLE
	db SPRITE_WORKER
	db SPRITE_JENNY ; Free
	db SPRITE_MACHOP ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $0e SPRITESET_SEA_ROUTES_EAST
; Routes 19, 20 and 21
	db SPRITE_FOLLOWER
	db SPRITE_COOL_TRAINER_M
	db SPRITE_SWIMMER
	db SPRITE_FAT_GUY
	db SPRITE_SWIMMER_F
	db SPRITE_BIRD_KEEPER
	db SPRITE_CUE_BALL
	db SPRITE_FISHER
	db SPRITE_COOL_TRAINER_M ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

; $0f SPRITESET_ROUTE_24_25
	db SPRITE_FOLLOWER
	db SPRITE_COOL_TRAINER_M
	db SPRITE_COOL_TRAINER_F
	db SPRITE_YOUNGSTER
	db SPRITE_CHARMANDER
	db SPRITE_LASS
	db SPRITE_HIKER
	db SPRITE_JR_TRAINER_M
	db SPRITE_JR_TRAINER_F ; Free
	db SPRITE_BALL
	db SPRITE_BALL ; Free

SpriteSheetPointerTable:
; $40 Static, 64 octets, 4 tiles
; $c0 Walking, 192 octets, 12 tiles + 2 optional walking tiles

; Walking Sprite

	; SPRITE_RED_M
	dw RedMSprite
	db $c0 ; byte count
	db BANK(RedMSprite)

	; SPRITE_BLUE
	dw BlueSprite
	db $c0 ; byte count
	db BANK(BlueSprite)

	; SPRITE_OAK
	dw OakSprite
	db $c0 ; byte count
	db BANK(OakSprite)

	; SPRITE_YOUNGSTER
	dw YoungsterSprite
	db $c0 ; byte count
	db BANK(YoungsterSprite)

	; SPRITE_COOL_TRAINER_F
	dw CoolTrainerFSprite
	db $c0 ; byte count
	db BANK(CoolTrainerFSprite)

	; SPRITE_COOL_TRAINER_M
	dw CoolTrainerMSprite
	db $c0 ; byte count
	db BANK(CoolTrainerMSprite)

	; SPRITE_LITTLE_GIRL
	dw LittleGirlSprite
	db $c0 ; byte count
	db BANK(LittleGirlSprite)

	; SPRITE_FAT_BALD_GUY
	dw FatBaldGuySprite
	db $c0 ; byte count
	db BANK(FatBaldGuySprite)

	; SPRITE_GAMBLER
	dw GamblerSprite
	db $c0 ; byte count
	db BANK(GamblerSprite)

	; SPRITE_BLACK_HAIR_BOY
	dw BlackHairBoySprite
	db $c0 ; byte count
	db BANK(BlackHairBoySprite)

	; SPRITE_GIRL
	dw GirlSprite
	db $c0 ; byte count
	db BANK(GirlSprite)

	; SPRITE_HIKER
	dw HikerSprite
	db $c0 ; byte count
	db BANK(HikerSprite)

	; SPRITE_FOULARD_WOMAN
	dw FoulardWomanSprite
	db $c0 ; byte count
	db BANK(FoulardWomanSprite)

	; SPRITE_GENTLEMAN
	dw GentlemanSprite
	db $c0 ; byte count
	db BANK(GentlemanSprite)

	; SPRITE_DAISY
	dw DaisySprite
	db $c0 ; byte count
	db BANK(DaisySprite)

	; SPRITE_BIKER
	dw BikerSprite
	db $c0 ; byte count
	db BANK(BikerSprite)

	; SPRITE_SAILOR
	dw SailorSprite
	db $c0 ; byte count
	db BANK(SailorSprite)

	; SPRITE_COOK
	dw CookSprite
	db $c0 ; byte count
	db BANK(CookSprite)

	; SPRITE_BIKE_SHOP_GUY
	dw BikeShopGuySprite
	db $c0 ; byte count
	db BANK(BikeShopGuySprite)

	; SPRITE_MR_FUJI
	dw MrFujiSprite
	db $c0 ; byte count
	db BANK(MrFujiSprite)

	; SPRITE_GIOVANNI
	dw GiovanniSprite
	db $c0 ; byte count
	db BANK(GiovanniSprite)

	; SPRITE_ROCKET
	dw RocketSprite
	db $c0 ; byte count
	db BANK(RocketSprite)

	; SPRITE_MEDIUM
	dw MediumSprite
	db $c0 ; byte count
	db BANK(MediumSprite)

	; SPRITE_WAITER
	dw WaiterSprite
	db $c0 ; byte count
	db BANK(WaiterSprite)

	; SPRITE_KIMONO_WOMAN
	dw KimonoWomanSprite
	db $c0 ; byte count
	db BANK(KimonoWomanSprite)

	; SPRITE_MOM_GEISHA
	dw MomGeishaSprite
	db $c0 ; byte count
	db BANK(MomGeishaSprite)

	; SPRITE_BRUNETTE_GIRL
	dw BrunetteGirlSprite
	db $c0 ; byte count
	db BANK(BrunetteGirlSprite)

	; SPRITE_LANCE
	dw LanceSprite
	db $c0 ; byte count
	db BANK(LanceSprite)

	; SPRITE_OAK_SCIENTIST_AIDE
	dw OakAideSprite
	db $c0 ; byte count
	db BANK(OakAideSprite)

	; SPRITE_OAK_AIDE
	dw OakAideSprite
	db $c0 ; byte count
	db BANK(OakAideSprite)

	; SPRITE_ROCKER
	dw RockerSprite
	db $c0 ; byte count
	db BANK(RockerSprite)

	; SPRITE_SWIMMER
	dw SwimmerMSprite
	db $c0 ; byte count
	db BANK(SwimmerMSprite)

	; SPRITE_WHITE_PLAYER
	dw WhitePlayerSprite
	db $c0 ; byte count
	db BANK(WhitePlayerSprite)

	; SPRITE_GYM_HELPER
	dw GymHelperSprite
	db $c0 ; byte count
	db BANK(GymHelperSprite)

	; SPRITE_OLD_PERSON
	dw OldPersonSprite
	db $c0 ; byte count
	db BANK(OldPersonSprite)

	; SPRITE_MART_GUY
	dw MartGuySprite
	db $c0 ; byte count
	db BANK(MartGuySprite)

	; SPRITE_FISHER_MASTER
	dw FisherMasterSprite
	db $c0 ; byte count
	db BANK(FisherMasterSprite)

	; SPRITE_OLD_MEDIUM_WOMAN
	dw OldMediumWomanSprite
	db $c0 ; byte count
	db BANK(OldMediumWomanSprite)

	; SPRITE_NURSE
	dw NurseSprite
	db $c0 ; byte count
	db BANK(NurseSprite)

	; SPRITE_CABLE_CLUB_WOMAN
	dw CableClubWomanSprite
	db $c0 ; byte count
	db BANK(CableClubWomanSprite)

	; SPRITE_MR_MASTERBALL
	dw MrMasterballSprite
	db $c0 ; byte count
	db BANK(MrMasterballSprite)

	; SPRITE_LAPRAS_GIVER
	dw LaprasGiverSprite
	db $c0 ; byte count
	db BANK(LaprasGiverSprite)

	; SPRITE_WARDEN
	dw WardenSprite
	db $c0 ; byte count
	db BANK(WardenSprite)

	; SPRITE_SS_CAPTAIN
	dw SsCaptainSprite
	db $c0 ; byte count
	db BANK(SsCaptainSprite)

	; SPRITE_FAT_GUY
	dw FatGuySprite
	db $c0 ; byte count
	db BANK(FatGuySprite)

	; SPRITE_BLACKBELT
	dw BlackbeltSprite
	db $c0 ; byte count
	db BANK(BlackbeltSprite)

	; SPRITE_GUARD
	dw GuardSprite
	db $c0 ; byte count
	db BANK(GuardSprite)

	; SPRITE_COP_GUARD
	dw GuardSprite
	db $c0 ; byte count
	db BANK(GuardSprite)

	; SPRITE_MOM
	dw MomSprite
	db $c0 ; byte count
	db BANK(MomSprite)

	; SPRITE_BALDING_GUY
	dw BaldingGuySprite
	db $c0 ; byte count
	db BANK(BaldingGuySprite)

	; SPRITE_YOUNG_BOY
	dw YoungBoySprite
	db $c0 ; byte count
	db BANK(YoungBoySprite)

	; SPRITE_GAMEBOY_KID
	dw GameboyKidSprite
	db $c0 ; byte count
	db BANK(GameboyKidSprite)

	; SPRITE_GAMEBOY_KID_COPY
	dw GameboyKidSprite
	db $c0 ; byte count
	db BANK(GameboyKidSprite)

	; SPRITE_AGATHA
	dw AgathaSprite
	db $c0 ; byte count
	db BANK(AgathaSprite)

	; SPRITE_BRUNO
	dw BrunoSprite
	db $c0 ; byte count
	db BANK(BrunoSprite)

	; SPRITE_LORELEI
	dw LoreleiSprite
	db $c0 ; byte count
	db BANK(LoreleiSprite)

	; SPRITE_SURFING
	dw SurfingMSprite
	db $c0 ; byte count
	db BANK(SurfingMSprite)

	; SPRITE_JENNY
	dw JennySprite
	db $c0 ; byte count
	db BANK(JennySprite)

	; SPRITE_JESSIE
	dw JessieSprite
	db $c0 ; byte count
	db BANK(JessieSprite)

	; SPRITE_JAMES
	dw JamesSprite
	db $c0 ; byte count
	db BANK(JamesSprite)

	; SPRITE_KOICHI
	dw KoichiSprite
	db $c0 ; byte count
	db BANK(KoichiSprite)
	
	; SPRITE_FIREFIGHTER
	dw FireFighterSprite
	db $c0 ; byte count
	db BANK(FireFighterSprite)

	; SPRITE_KEEPER
	dw KeeperSprite
	db $c0 ; byte count
	db BANK(KeeperSprite)

	; SPRITE_SOLDIER
	dw SoldierSprite
	db $c0 ; byte count
	db BANK(SoldierSprite)

	; SPRITE_BROCK
	dw BrockSprite
	db $c0 ; byte count
	db BANK(BrockSprite)

	; SPRITE_MISTY
	dw MistySprite
	db $c0 ; byte count
	db BANK(MistySprite)

	; SPRITE_SURGE
	dw SurgeSprite
	db $c0 ; byte count
	db BANK(SurgeSprite)

	; SPRITE_ERIKA
	dw ErikaSprite
	db $c0 ; byte count
	db BANK(ErikaSprite)

	; SPRITE_SABRINA
	dw SabrinaSprite
	db $c0 ; byte count
	db BANK(SabrinaSprite)

	; SPRITE_KOGA
	dw KogaSprite
	db $c0 ; byte count
	db BANK(KogaSprite)
	
	; SPRITE_BLAINE
	dw BlaineSprite
	db $c0 ; byte count
	db BANK(BlaineSprite)
	
	; SPRITE_BURGLAR
	dw BurglarSprite
	db $c0 ; byte count
	db BANK(BurglarSprite)
	
	; SPRITE_NERD
	dw NerdSprite
	db $c0 ; byte count
	db BANK(NerdSprite)
	
	; SPRITE_JUGGLER
	dw JugglerSprite
	db $c0 ; byte count
	db BANK(JugglerSprite)

	; SPRITE_TAMER
	dw TamerSprite
	db $c0 ; byte count
	db BANK(TamerSprite)

	; SPRITE_SACHA
	dw SachaSprite
	db $c0 ; byte count
	db BANK(SachaSprite)

	; SPRITE_SWIMMER_F
	dw SwimmerFSprite
	db $c0 ; byte count
	db BANK(SwimmerFSprite)

	; SPRITE_BIRD_KEEPER
	dw BirdKeeperSprite
	db $c0 ; byte count
	db BANK(BirdKeeperSprite)

	; SPRITE_ENGINEER
	dw EngineerSprite
	db $c0 ; byte count
	db BANK(EngineerSprite)

	; SPRITE_CUE_BALL
	dw CueBallSprite
	db $c0 ; byte count
	db BANK(CueBallSprite)

	; SPRITE_FISHER
	dw FisherSprite
	db $c0 ; byte count
	db BANK(FisherSprite)

	; SPRITE_BUG_CATCHER
	dw BugCatcherSprite
	db $c0 ; byte count
	db BANK(BugCatcherSprite)

	; SPRITE_LASS
	dw LassSprite
	db $c0 ; byte count
	db BANK(LassSprite)

	; SPRITE_WORKER
	dw WorkerSprite
	db $c0 ; byte count
	db BANK(WorkerSprite)

	; SPRITE_JR_TRAINER_F
	dw JrTrainerFSprite
	db $c0 ; byte count
	db BANK(JrTrainerFSprite)

	; SPRITE_JR_TRAINER_M
	dw JrTrainerMSprite
	db $c0 ; byte count
	db BANK(JrTrainerMSprite)

; Pokemons Sprites

	; SPRITE_SLOWBRO
	dw SlowbroFollowerSheet
	db $c0 ; byte count
	db BANK(SlowbroFollowerSheet)

	; SPRITE_BIRD
	dw BirdSprite
	db $c0 ; byte count
	db BANK(BirdSprite)
	
	; SPRITE_CLEFAIRY
	dw ClefairyFollowerSheet
	db $c0 ; byte count
	db BANK(ClefairyFollowerSheet)

	; SPRITE_ARTICUNO
	dw ArticunoFollowerSheet
	db $c0 ; byte count
	db BANK(ArticunoFollowerSheet)

	; SPRITE_CHANSEY
	dw ChanseyFollowerSheet
	db $c0 ; byte count
	db BANK(ChanseyFollowerSheet)

	; SPRITE_CUBONE
	dw CuboneFollowerSheet
	db $c0 ; byte count
	db BANK(CuboneFollowerSheet)

	; SPRITE_KANGASKHAN
	dw KangaskhanFollowerSheet
	db $c0 ; byte count
	db BANK(KangaskhanFollowerSheet)

	; SPRITE_LAPRAS
	dw LaprasSprite
	db $c0 ; byte count
	db BANK(LaprasSprite)

	; SPRITE_MEOWTH
	dw MeowthFollowerSheet
	db $c0 ; byte count
	db BANK(MeowthFollowerSheet)

	; SPRITE_MEWTWO
	dw MewtwoFollowerSheet
	db $c0 ; byte count
	db BANK(MewtwoFollowerSheet)

	; SPRITE_MOLTRES
	dw MoltresFollowerSheet
	db $c0 ; byte count
	db BANK(MoltresFollowerSheet)

	; SPRITE_NIDORINO
	dw NidorinoFollowerSheet
	db $c0 ; byte count
	db BANK(NidorinoFollowerSheet)

	; SPRITE_PIDGEOT
	dw PidgeotFollowerSheet
	db $c0 ; byte count
	db BANK(PidgeotFollowerSheet)

	; SPRITE_POLYWRATH
	dw PoliwrathFollowerSheet
	db $c0 ; byte count
	db BANK(PoliwrathFollowerSheet)

	; SPRITE_PSYDUCK
	dw PsyduckFollowerSheet
	db $c0 ; byte count
	db BANK(PsyduckFollowerSheet)

	; SPRITE_SLOWPOKE
	dw SlowpokeFollowerSheet
	db $c0 ; byte count
	db BANK(SlowpokeFollowerSheet)

	; SPRITE_SPEAROW
	dw SpearowFollowerSheet
	db $c0 ; byte count
	db BANK(SpearowFollowerSheet)

	; SPRITE_WIGGLYTUFF
	dw WigglytuffFollowerSheet
	db $c0 ; byte count
	db BANK(WigglytuffFollowerSheet)

	; SPRITE_MEW
	dw MewFollowerSheet
	db $c0 ; byte count
	db BANK(MewFollowerSheet)

	; SPRITE_HOOH
	dw HoohSprite
	db $c0 ; byte count
	db BANK(HoohSprite)

	; SPRITE_BULBASAUR
	dw BulbasaurFollowerSheet
	db $c0 ; byte count
	db BANK(BulbasaurFollowerSheet)

	; SPRITE_ODDISH
	dw OddishFollowerSheet
	db $c0 ; byte count
	db BANK(OddishFollowerSheet)

	; SPRITE_SANDSHREW
	dw SandshrewFollowerSheet
	db $c0 ; byte count
	db BANK(SandshrewFollowerSheet)

	; SPRITE_DODUO
	dw DoduoFollowerSheet
	db $c0 ; byte count
	db BANK(DoduoFollowerSheet)

	; SPRITE_FEAROW
	dw FearowFollowerSheet
	db $c0 ; byte count
	db BANK(FearowFollowerSheet)

	; SPRITE_JIGGLYPUFF
	dw JigglypuffFollowerSheet
	db $c0 ; byte count
	db BANK(JigglypuffFollowerSheet)

	; SPRITE_MACHOKE
	dw MachokeFollowerSheet
	db $c0 ; byte count
	db BANK(MachokeFollowerSheet)

	; SPRITE_MACHOP
	dw MachopFollowerSheet
	db $c0 ; byte count
	db BANK(MachopFollowerSheet)

	; SPRITE_NIDORANF
	dw NidoranFFollowerSheet
	db $c0 ; byte count
	db BANK(NidoranFFollowerSheet)

	; SPRITE_NIDORANM
	dw NidoranMFollowerSheet
	db $c0 ; byte count
	db BANK(NidoranMFollowerSheet)

	; SPRITE_PIDGEY
	dw PidgeyFollowerSheet
	db $c0 ; byte count
	db BANK(PidgeyFollowerSheet)

	; SPRITE_PIKACHU
	dw PikachuFollowerSheet
	db $c0 ; byte count
	db BANK(PikachuFollowerSheet)

	; SPRITE_SEEL
	dw SeelFollowerSheet
	db $c0 ; byte count
	db BANK(SeelFollowerSheet)

	; SPRITE_ZAPDOS
	dw ZapdosFollowerSheet
	db $c0 ; byte count
	db BANK(ZapdosFollowerSheet)

	; SPRITE_PARAS
	dw ParasFollowerSheet
	db $c0 ; byte count
	db BANK(ParasFollowerSheet)

	; SPRITE_GROWLITH
	dw GrowlitheFollowerSheet
	db $c0 ; byte count
	db BANK(GrowlitheFollowerSheet)

	; SPRITE_STARYU
	dw StaryuFollowerSheet
	db $c0 ; byte count
	db BANK(StaryuFollowerSheet)

	; SPRITE_CHARMANDER
	dw CharmanderFollowerSheet
	db $c0 ; byte count
	db BANK(CharmanderFollowerSheet)

	; SPRITE_SQUIRTLE
	dw SquirtleFollowerSheet
	db $c0 ; byte count
	db BANK(SquirtleFollowerSheet)

; Static Sprites (cp SPRITE_BALL)
	; SPRITE_DOME (fake static to avoid static sprite limitation in MtMoon)
	dw DomeSprite
	db $c0 ; byte count
	db BANK(DomeSprite)

	; SPRITE_BALL
	dw BallSprite
	db $40 ; byte count
	db BANK(BallSprite)

	; SPRITE_OMANYTE
	dw OmanyteSprite
	db $40 ; byte count
	db BANK(OmanyteSprite)

	; SPRITE_BOULDER
	dw BoulderSprite
	db $40 ; byte count
	db BANK(BoulderSprite)

	; SPRITE_PAPER_SHEET
	dw PaperSheetSprite
	db $40 ; byte count
	db BANK(PaperSheetSprite)

	; SPRITE_BOOK
	dw BookMapDexSprite
	db $40 ; byte count
	db BANK(BookMapDexSprite)

	; SPRITE_POKEDEX
	dw PokedexSprite
	db $40 ; byte count
	db BANK(PokedexSprite)

	; SPRITE_POKEBALL
	dw PokeballSprite
	db $40 ; byte count
	db BANK(PokeballSprite)

	; SPRITE_MAP
	dw MapSprite
	db $40 ; byte count
	db BANK(MapSprite)

	; SPRITE_CUP
	dw CupSprite
	db $40 ; byte count
	db BANK(CupSprite)

	; SPRITE_CLIPBOARD
	dw ClipboardSprite
	db $40 ; byte count
	db BANK(ClipboardSprite)

	; SPRITE_SNORLAX
	dw SnorlaxSprite
	db $40 ; byte count
	db BANK(SnorlaxSprite)

	; SPRITE_OLD_AMBER
	dw OldAmberSprite
	db $40 ; byte count
	db BANK(OldAmberSprite)

	; SPRITE_LYING_OLD_MAN
	dw LyingOldManSprite
	db $40 ; byte count
	db BANK(LyingOldManSprite)

	; SPRITE_RHYHORN
	dw RhyhornSprite
	db $40 ; byte count
	db BANK(RhyhornSprite)
