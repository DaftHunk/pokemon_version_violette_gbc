; Photo list. LINE ORDER IS the card order
; (the generator builds data/photo.asm and gfx/photo.asm in this order)
; Every card needs its PNG in gfx/photo (same name lowercased)
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const PHOTO_SPEAROW        ; ViridianNicknameHouseSign_Photo
	const PHOTO_NIDORANF       ; PewterNidoranHouseSign_Photo
	const PHOTO_ABRA           ; CeruleanPrinterSign_Photo
	const PHOTO_BULBASAUR      ; HiddenVillageMelanieHouseSign_Photo
	const PHOTO_RAPIDASH       ; FanClubText_Sign1_Photo, FanClubText_Sign2_Photo
	const PHOTO_PIDGEY         ; VermilionPidgeyHouseSign_Photo
	const PHOTO_RATTATA        ; TODO Noisy Forest Gate
	const PHOTO_PIKACHU        ; Route2GateSign_Photo
	const PHOTO_FOSSIL         ; Museum1FSign_Photo
	const PHOTO_CUBONE         ; LavenderCuboneHouseSign_Photo
	const PHOTO_MR_FUJI        ; LavenderFujisHouseSign_Photo
	const PHOTO_EEVEE          ; CeladonMansionRoofHouseSign_Photo
	const PHOTO_GROWLITHE      ; CeladonDinerSign_Photo
	const PHOTO_MAGNETON       ; TODO Underground passage base
	const PHOTO_HITMONCHAN     ; PrintFightingDojoText_Photo2
	const PHOTO_HITMONLEE      ; PrintFightingDojoText_Photo1
	const PHOTO_PORYGON        ; SilphCo10Text_PorygonPhoto
	const PHOTO_SQUIRTLE       ; TODO Pokémon Academia
	const PHOTO_TAUROS         ; FuchsiaMeetingRoomSign_Photo
	const PHOTO_PIKACHU_SURFER ; Route19BeachHouseSign_Photo
	const PHOTO_DRATINI        ; LighthouseSign_Photo
	const PHOTO_MOON_STONE     ; MtMoonSquareSign_Photo
	const PHOTO_CHARMANDER     ; Route16WestHouseSign_Photo
	const PHOTO_GRIMER         ; CinnabarLabTradeRoomSign_Photo
	const PHOTO_ZAPDOS         ; Route12UpstairsBinocularsText_Photo
	const PHOTO_MOLTRES        ; Route18UpstairsBinocularsText_Photo
	const PHOTO_ARTICUNO       ; Route15UpstairsBinocularsText_Photo
	const PHOTO_MEW            ; Mansion2FText_Photo
	const PHOTO_PIKACHU_FAT    ; TODO Forgotten Town
	const PHOTO_MEWTWO         ; TODO Forgotten Lab
PHOTO_COUNT EQU const_value
