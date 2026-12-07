; Photo list. LINE ORDER IS the card order
; (the generator builds data/photo.asm and gfx/photo.asm in this order)
; Every card needs its PNG in gfx/photo (same name lowercased)
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const PHOTO_SPEAROW        ; ViridianNicknameHouseSign_Photo
	const PHOTO_NIDORANF       ; PewterNidoranHouseSign_Photo
	const PHOTO_ABRA           ; CeruleanPrinterSign_Photo
	const PHOTO_BULBASAUR      ; CeruleanMelanieHouseSign_Photo
	const PHOTO_RAPIDASH       ; FanClubText_Sign1_Photo, FanClubText_Sign2_Photo
	const PHOTO_PIDGEY         ; SaffronPidgeyHouseSign_Photo
	const PHOTO_RATTATA        ; TODO Noisy Forest Gate
	const PHOTO_PIKACHU        ; Route2GateSign_Photo
	const PHOTO_FOSSIL         ; Museum1FSign_Photo
	const PHOTO_CUBONE         ; LavenderCuboneHouseSign_Photo
	const PHOTO_MR_FUJI        ; LavenderFujisHouseSign_Photo
	const PHOTO_EEVEE          ; CeladonMansionRoofHouseSign_Photo
	const PHOTO_GROWLITHE      ; CeladonDinerSign_Photo
	const PHOTO_MAGNETON       ; TODO Underground passage base
	const PHOTO_HITMONCHAN     ;
	const PHOTO_HITMONLEE      ;
	const PHOTO_PORYGON        ;
	const PHOTO_SQUIRTLE       ;
	const PHOTO_TAUROS         ;
	const PHOTO_PIKACHU_SURFER ;
	const PHOTO_DRATINI        ;
	const PHOTO_MOON_STONE     ;
	const PHOTO_CHARMANDER     ;
	const PHOTO_GRIMER         ;
	const PHOTO_ZAPDOS         ;
	const PHOTO_MOLTRES        ;
	const PHOTO_ARTICUNO       ;
	const PHOTO_MEW            ;
	const PHOTO_PIKACHU_FAT    ;
	const PHOTO_MEWTWO         ;
PHOTO_COUNT EQU const_value
