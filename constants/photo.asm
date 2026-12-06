; Photo list. LINE ORDER IS the card order
; (the generator builds data/photo.asm and gfx/photo.asm in this order)
; Every card needs its PNG in gfx/photo (same name lowercased)
; Included before the map scripts, which use these at assembly time.
	const_def 0
	const PHOTO_ABRA           ;
	const PHOTO_ARTICUNO       ;
	const PHOTO_BULBASAUR      ;
	const PHOTO_CHARMANDER     ;
	const PHOTO_CUBONE         ;
	const PHOTO_DRATINI        ;
	const PHOTO_EEVEE          ;
	const PHOTO_FOSSIL         ; Museum1FSign_Photo
	const PHOTO_MEWTWO         ;
	const PHOTO_GRIMER         ;
	const PHOTO_GROWLITHE      ;
	const PHOTO_HITMONCHAN     ;
	const PHOTO_HITMONLEE      ;
	const PHOTO_MAGNETON       ;
	const PHOTO_MEW            ;
	const PHOTO_MOLTRES        ;
	const PHOTO_MOON_STONE     ;
	const PHOTO_MR_FUJI        ;
	const PHOTO_NIDORANF       ; PewterHouse1Sign_Photo
	const PHOTO_PIDGEY         ;
	const PHOTO_PIKACHU_FAT    ;
	const PHOTO_PIKACHU        ; Route2GateSign_Photo
	const PHOTO_PORYGON        ;
	const PHOTO_RAPIDASH       ;
	const PHOTO_RATTATA        ;
	const PHOTO_SPEAROW        ; ViridianHouseSign_Photo
	const PHOTO_SQUIRTLE       ;
	const PHOTO_PIKACHU_SURFER ;
	const PHOTO_TAUROS         ;
	const PHOTO_ZAPDOS         ;
PHOTO_COUNT EQU const_value
