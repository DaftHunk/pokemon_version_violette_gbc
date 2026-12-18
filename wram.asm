
INCLUDE "constants.asm"

MACRO flag_array
	ds ((\1) + 7) / 8
ENDM

box_struct_length EQU 27 + NUM_MOVES * 2
MACRO box_struct
\1Species::    db	;+$00
\1HP::         dw	;+$01
\1BoxLevel::   db	;+$03
\1Status::     db	;+$04
\1Type::
\1Type1::      db	;+$05
\1Type2::      db	;+$06
\1CatchRate::  db	;+$07
\1Moves::      ds NUM_MOVES	;+$08
\1OTID::       dw	;+$0C
\1Exp::        ds 3	;+$0E
\1HPExp::      dw	;+$11
\1AttackExp::  dw	;+$13
\1DefenseExp:: dw	;+$15
\1SpeedExp::   dw	;+$17
\1SpecialExp:: dw	;+$19
\1SpecialDefExp:: dw	;+$1B
\1DVs::        ds 2	;+$1D
\1PP::         ds NUM_MOVES	;+$1F
ENDM

;		 - <stat>Exp is MSB while <stat>Exp+1 is LSB
;        - CalcStat function needs hl to point to LSB to take the stat experience into account

MACRO party_struct
	box_struct \1
\1Level::      db	;+$23
\1Stats::
\1MaxHP::      dw	;+$24
\1Attack::     dw	;+$26
\1Defense::    dw	;+$28
\1Speed::      dw	;+$2A
\1Special::    dw	;+$2C
\1SpecialDefense:: dw	;+$2E
ENDM

MACRO battle_struct
\1Species::    db
\1HP::         dw
\1PartyPos::	;party position is zero-indexed (first pkmn is position zero)
\1BoxLevel::   db
\1Status::     db
\1Type::
\1Type1::      db
\1Type2::      db
\1CatchRate::  db
\1Moves::      ds NUM_MOVES
\1StatExpPad:: ds 2 ; dummy, keeps DVs at the same offset as box_struct for _CalcStat
\1DVs::        ds 2	
\1Level::      db
\1Stats::
\1MaxHP::      dw
\1Attack::     dw
\1Defense::    dw
\1Speed::      dw
\1Special::    dw
\1SpecialDefense:: dw
\1PP::         ds NUM_MOVES
ENDM

MACRO channel_struct
\1MusicID::           dw
\1MusicBank::         db
\1Flags1::            db ; 0:on/off 1:subroutine 2:looping 3:sfx 4:noise 5:rest
\1Flags2::            db ; 0:vibrato on/off 1:pitch slide 2:duty cycle pattern 4:pitch offset
\1Flags3::            db ; 0:vibrato up/down 1:pitch slide direction
\1MusicAddress::      dw
\1LastMusicAddress::  dw
                      dw
\1NoteFlags::         db ; 5:rest
\1Condition::         db ; conditional jumps
\1DutyCycle::         db ; bits 6-7 (0:12.5% 1:25% 2:50% 3:75%)
\1VolumeEnvelope::    db ; hi:volume lo:fade
\1Frequency::         dw ; 11 bits
\1Pitch::             db ; 0:rest 1-c:note
\1Octave::            db ; 7-0 (0 is highest)
\1Transposition::     db ; raises existing octaves (to repeat phrases)
\1NoteDuration::      db ; frames remaining for the current note
\1Field16::           ds 1
                      ds 1
\1LoopCount::         db
\1Tempo::             dw
\1Tracks::            db ; hi:left lo:right
\1DutyCyclePattern::  db
\1VibratoDelayCount:: db ; initialized by \1VibratoDelay
\1VibratoDelay::      db ; number of frames a note plays until vibrato starts
\1VibratoExtent::     db
\1VibratoRate::       db ; hi:frames for each alt lo:frames to the next alt
\1PitchSlideTarget::  dw ; frequency endpoint for pitch slide
\1PitchSlideAmount::  db
\1PitchSlideAmountFraction::   db
\1Field25::           db
                      ds 1
\1PitchOffset::       dw
\1Field29::           ds 1
\1Field2a::           ds 2
\1Field2c::           ds 1
\1NoteLength::        db ; frames per 16th note
\1Field2e::           ds 1
\1Field2f::           ds 1
\1Field30::           ds 1
                      ds 1
ENDM

SECTION "Audio RAM", WRAM0

wBattleAISettingFlags:: ; c000
;joenote - use this for battle ai bit settings and handling other battle flags
;bit 0 - if set, ai should switch pokemon
;bit 1 - if set, ai already acted by switching or using an item this turn
;bit 2 - if set, ai can swith or use item but not use a move (only run ai routine 4)
;bit 3 - used for AIGetTypeEffectiveness (0 = enemy move effectiveness | 1 = player move effectiveness)
;bit 4 - if set, current move being handled is a static damaging move 
;bit 5 - if set, current ai trainer has ai routine 4 assigned
;bit 6 - if set, poison/burn damage algorithm is being called to handle leech seed
;bit 7 - if set, force Counter to miss (for an opponent hurting itself or its jump kick missing)
	ds 1

; crysaudio start

; nonzero if playing
wMusicPlaying:: db

wAudio::
wChannel1:: channel_struct wChannel1
wChannel2:: channel_struct wChannel2
wChannel3:: channel_struct wChannel3
wChannel4:: channel_struct wChannel4

	ds 1

wCurTrackDuty:: db
wCurTrackVolumeEnvelope:: db
wCurTrackFrequency:: dw
wUnusedBCDNumber:: db ; BCD value, dummied out
wCurNoteDuration:: db ; used in MusicE0 and LoadNote

wCurMusicByte:: db
wCurChannel:: db
wVolume::
; corresponds to rNR50
; Channel control / ON-OFF / Volume (R/W)
;   bit 7 - Vin->SO2 ON/OFF
;   bit 6-4 - SO2 output level (volume) (# 0-7)
;   bit 3 - Vin->SO1 ON/OFF
;   bit 2-0 - SO1 output level (volume) (# 0-7)
	db
wSoundOutput::
; corresponds to rNR51
; bit 4-7: ch1-4 so2 on/off
; bit 0-3: ch1-4 so1 on/off
	db
wPitchSweep::
; corresponds to rNR10
; bit 7:   unused
; bit 4-6: sweep time
; bit 3:   sweep direction
; but 0-2: sweep shift
	db

wMusicID:: dw
wMusicBank:: db
wNoiseSampleAddress:: dw
wNoiseSampleDelay:: db
	ds 1
wMusicNoiseSampleSet:: db
wSFXNoiseSampleSet:: db

wDangerAlarmMirror::
; copy of wLowHealthAlarm, refreshed by PlayDanger every frame
; the audio engine reads this instead: WRAM0 is visible with any
; SVBK, while wLowHealthAlarm lives in WRAM bank 1
; bit 7: danger alarm on
	db

wMusicFade::
; fades volume over x frames
; bit 7: fade in/out
; bit 0-5: number of frames for each volume level
; $00 = none (default)
	db
wMusicFadeCount:: db
wMusicFadeID:: dw

	ds 5

wCryPitch:: dw
wCryLength:: dw

wLastVolume:: db
wUnusedMusicF9Flag:: db

wSFXPriority::
; if nonzero, turn off music when playing sfx
	db

	ds 1

wChannel1JumpCondition:: db
wChannel2JumpCondition:: db
wChannel3JumpCondition:: db
wChannel4JumpCondition:: db

wStereoPanningMask:: db

wCryTracks::
; plays only in left or right track depending on what side the monster is on
; both tracks active outside of battle
	db

wSFXDuration:: db
wCurSFX::
; id of sfx currently playing
	db

wSFXDontWait:: ds 1

wSVBKSave:: ds 1
; holds the WRAM bank across audio engine calls

wAudioEnd::

; crysaudio end


; SFX channels 5-8 live in GBC WRAM bank 3 ($d000-$d0c7).
; They are raw constants, like joenote's w2 variables, because the flat
; WRAM0 layout has no room left for them.
; home/audio.asm switches rSVBK around every audio engine call.
MACRO sfx_channel_struct
\1 EQU \2
\1MusicID EQU \2 + $00
\1MusicBank EQU \2 + $02
\1Flags1 EQU \2 + $03
\1Flags2 EQU \2 + $04
\1Flags3 EQU \2 + $05
\1MusicAddress EQU \2 + $06
\1LastMusicAddress EQU \2 + $08
\1NoteFlags EQU \2 + $0c
\1Condition EQU \2 + $0d
\1DutyCycle EQU \2 + $0e
\1VolumeEnvelope EQU \2 + $0f
\1Frequency EQU \2 + $10
\1Pitch EQU \2 + $12
\1Octave EQU \2 + $13
\1Transposition EQU \2 + $14
\1NoteDuration EQU \2 + $15
\1Field16 EQU \2 + $16
\1LoopCount EQU \2 + $18
\1Tempo EQU \2 + $19
\1Tracks EQU \2 + $1b
\1DutyCyclePattern EQU \2 + $1c
\1VibratoDelayCount EQU \2 + $1d
\1VibratoDelay EQU \2 + $1e
\1VibratoExtent EQU \2 + $1f
\1VibratoRate EQU \2 + $20
\1PitchSlideTarget EQU \2 + $21
\1PitchSlideAmount EQU \2 + $23
\1PitchSlideAmountFraction EQU \2 + $24
\1Field25 EQU \2 + $25
\1PitchOffset EQU \2 + $27
\1Field29 EQU \2 + $29
\1Field2a EQU \2 + $2a
\1Field2c EQU \2 + $2c
\1NoteLength EQU \2 + $2d
\1Field2e EQU \2 + $2e
\1Field2f EQU \2 + $2f
\1Field30 EQU \2 + $30
	EXPORT \1, \1MusicID, \1MusicBank, \1Flags1, \1Flags2, \1Flags3
	EXPORT \1MusicAddress, \1LastMusicAddress, \1NoteFlags, \1Condition
	EXPORT \1DutyCycle, \1VolumeEnvelope, \1Frequency, \1Pitch
	EXPORT \1Octave, \1Transposition, \1NoteDuration, \1Field16
	EXPORT \1LoopCount, \1Tempo, \1Tracks, \1DutyCyclePattern
	EXPORT \1VibratoDelayCount, \1VibratoDelay, \1VibratoExtent
	EXPORT \1VibratoRate, \1PitchSlideTarget, \1PitchSlideAmount
	EXPORT \1PitchSlideAmountFraction, \1Field25, \1PitchOffset
	EXPORT \1Field29, \1Field2a, \1Field2c, \1NoteLength
	EXPORT \1Field2e, \1Field2f, \1Field30
ENDM

	sfx_channel_struct wChannel5, $d000
	sfx_channel_struct wChannel6, $d032
	sfx_channel_struct wChannel7, $d064
	sfx_channel_struct wChannel8, $d096

SECTION "Sprite State Data", WRAM0[$c100]

wSpriteDataStart::

wSpriteStateData1:: ; c100
; data for all sprites on the current map
; holds info for 16 sprites with $10 bytes each
; player sprite is always sprite 0
; C1x0: picture ID (fixed, loaded at map init)
; C1x1: movement status (0: uninitialized, 1: ready, 2: delayed, 3: moving)
; C1x2: sprite image index (changed on update, $ff if off screen, includes facing direction, progress in walking animation and a sprite-specific offset)
; C1x3: Y screen position delta (-1,0 or 1; added to c1x4 on each walking animation update)
; C1x4: Y screen position (in pixels, always 4 pixels above grid which makes sprites appear to be in the center of a tile)
; C1x5: X screen position delta (-1,0 or 1; added to c1x6 on each walking animation update)
; C1x6: X screen position (in pixels, snaps to grid if not currently walking)
; C1x7: intra-animation-frame counter (counting upwards to 4 until c1x8 is incremented)
; C1x8: animation frame counter (increased every 4 updates, hold four states (totalling to 16 walking frames)
; C1x9: facing direction (0: down, 4: up, 8: left, $c: right)
; C1xA: adjusted Y coordinate (read for collision)
; C1xB: adjusted X coordinate (read for collision)
; C1xC: facing during collision with another sprite
; C1xD	
; C1xE	used for collision info
; C1xF	used for collision info
MACRO spritestatedata1
\1SpriteStateData1::
\1PictureID:: db
\1MovementStatus:: db
\1SpriteImageIdx:: db
\1YStepVector:: db
\1YPixels:: db
\1XStepVector:: db
\1XPixels:: db
\1IntraAnimFrameCounter:: db
\1AnimFrameCounter:: db
\1FacingDirection:: db
	ds 6
\1SpriteStateData1End::
endm

	spritestatedata1 Player
	spritestatedata1 Sprite01
	spritestatedata1 Sprite02
	spritestatedata1 Sprite03
	spritestatedata1 Sprite04
	spritestatedata1 Sprite05
	spritestatedata1 Sprite06
	spritestatedata1 Sprite07
	spritestatedata1 Sprite08
	spritestatedata1 Sprite09
	spritestatedata1 Sprite10
	spritestatedata1 Sprite11
	spritestatedata1 Sprite12
	spritestatedata1 Sprite13
	spritestatedata1 Sprite14
	spritestatedata1 Sprite15
	; ds $10 * $10


SECTION "Sprite State Data 2", WRAM0[$c200]

wSpriteStateData2:: ; c200
; more data for all sprites on the current map
; holds info for 16 sprites with $10 bytes each
; player sprite is always sprite 0
; C2x0: walk animation counter (counting from $10 backwards when moving)
; C2x1: joenote - make this 1 in order to enforce a given facing direction on a randomly turning sprite
; C2x2: Y displacement (initialized at 8, supposed to keep moving sprites from moving too far)
; C2x3: X displacement (initialized at 8, supposed to keep moving sprites from moving too far)
; C2x4: Y position (in 2x2 tile grid steps, topmost 2x2 tile has value 4)
; C2x5: X position (in 2x2 tile grid steps, leftmost 2x2 tile has value 4)
; C2x6: movement byte 1 (determines whether a sprite can move, $ff:not moving, $fe:random movements, others unknown)
; C2x7: (?) (set to $80 when in grass, else $0; may be used to draw grass above the sprite)
; C2x8: delay until next movement (counted downwards, status (c1x1) is set to ready if reached 0)
; C2x9: backup storage of facing direction (0: down, 4: up, 8: left, $c: right)
; C2xA	60fps
; C2xB
; C2xC
; C2xD: picture ID
; C2xE: sprite image base offset (in video ram, player always has value 1, used to compute c1x2)
; C2xF
MACRO spritestatedata2
\1SpriteStateData2::
\1WalkAnimationCounter:: db
	ds 1
\1YDisplacement:: db
\1XDisplacement:: db
\1MapY:: db
\1MapX:: db
\1MovementByte1:: db
\1GrassPriority:: db
\1MovementDelay:: db
	ds 5
\1SpriteImageBaseOffset:: db
	ds 1
\1SpriteStateData2End::
endm

	spritestatedata2 Player
	spritestatedata2 Sprite01
	spritestatedata2 Sprite02
	spritestatedata2 Sprite03
	spritestatedata2 Sprite04
	spritestatedata2 Sprite05
	spritestatedata2 Sprite06
	spritestatedata2 Sprite07
	spritestatedata2 Sprite08
	spritestatedata2 Sprite09
	spritestatedata2 Sprite10
	spritestatedata2 Sprite11
	spritestatedata2 Sprite12
	spritestatedata2 Sprite13
	spritestatedata2 Sprite14
	spritestatedata2 Sprite15
	; ds $10 * $10

wSpriteDataEnd::


SECTION "OAM Buffer", WRAM0[$c300]

wOAMBuffer:: ; c300
; buffer for OAM data. Copied to OAM by DMA
	ds 4 * 40

wTileMap:: ; c3a0
; buffer for tiles that are visible on screen (20 columns by 18 rows)
	ds 20 * 18

wTileMap_End::

wSerialPartyMonsPatchList:: ; c508
; list of indexes to patch with SERIAL_NO_DATA_BYTE after transfer

wTileMapBackup:: ; c508
; buffer for temporarily saving and restoring current screen's tiles
; (e.g. if menus are drawn on top)
;	ds 20 * 18

UNION
	ds 200

wSerialEnemyMonsPatchList:: ; c5d0
; list of indexes to patch with SERIAL_NO_DATA_BYTE after transfer
	ds 200

	ds 80

NEXTU
;Pikachu's Beach minigame data
wAnimatedObjectsData:: ; c508
wAnimatedObjectStartTileOffsets:: ds 10 * 2
wAnimatedObjectDataStructs:: ds 10 * 16
wNumLoadedAnimatedObjects:: ds 1
wCurrentAnimatedObjectOAMBufferOffset:: ds 3
wAnimatedObjectSpawnStateDataPointer:: ds 2
wAnimatedObjectFramesDataPointer:: ds 2
wAnimatedObjectJumptablePointer:: ds 2
wAnimatedObjectOAMDataPointer:: ds 2
wCurAnimatedObjectOAMAttributes:: ds 1
wCurrentAnimatedObjectVTileOffset:: ds 1
wCurrentAnimatedObjectXCoord:: ds 1
wCurrentAnimatedObjectYCoord:: ds 1
wCurrentAnimatedObjectXOffset:: ds 1
wCurrentAnimatedObjectYOffset:: ds 1
wAnimatedObjectGlobalYOffset:: ds 1
wAnimatedObjectGlobalXOffset:: ds 1
wAnimatedObjectsDataEnd::
wSurfingMinigameData:: ; follows wAnimatedObjectsDataEnd within the shared UNION
wSurfingMinigameRoutineNumber:: db
wSurfingMinigamePikachuState:: db
wSurfingMinigameWaveFunctionNumber:: dw
wSurfingMinigameWaveRandomValue:: db
wSurfingMinigamePikachuHP:: dw ; little-endian BCD
	ds 1
wSurfingMinigameRadnessMeter:: db ; number of consecutive tricks
wSurfingMinigameRadnessScore:: dw ; little-endian BCD
wSurfingMinigameTotalScore:: dw ; little-endian BCD
wSurfingMinigameBoardAngleOffset:: db
wSurfingMinigameBoardAngleDecreasing:: db
wSurfingMinigameBoardAngleTimer:: db
wSurfingMinigameCrashTimer:: db
wSurfingMinigameUnusedToggle:: db ; only used in unused function
wSurfingMinigamePikachuSpeed:: dw ; little-endian
wSurfingMinigameDistance:: ds 3 ; big-endian
wSurfingMinigameWaveHeightBuffer:: dw
wSurfingMinigamePikachuObjectHeight:: db
wSurfingMinigameWaterSprayCounter:: db
wSurfingMinigameJumpArcMagnitude:: db
wSurfingMinigameJumpDescending:: db
wSurfingMinigameJumpArcFraction:: db
wSurfingMinigameBGMapReadBuffer:: ds 16 ; one tile, copied by VBlankCopy in 16-byte units
	ds 24
wSurfingMinigameSCX:: db
wSurfingMinigameSCX2:: db
wSurfingMinigameSCXHi:: db
wSurfingMinigameWaveHeight:: ds SCREEN_WIDTH
wSurfingMinigameXOffset:: db
wSurfingMinigameTrickFlags:: db
wSurfingMinigameGameOver:: db
wSurfingMinigameGameOverDelay:: db
wSurfingMinigameRoutineDelay:: db
wSurfingMinigameIntroAnimationFinished:: db
wSurfingMinigameMusicTempoEnabled:: db
wSurfingMinigameCloudScrollFraction:: db
wSurfingMinigameDataEnd::
ENDU

wTempPic::
wOverworldMap:: ; c6e8
UNION
	ds 1300
NEXTU
;Pikachu's Beach minigame - per-scanline SCX overrides
	ds $18 ; keep wLYOverrides aligned to $c700
wLYOverrides:: ; c700
	ds $100
wLYOverridesEnd::
wLYOverridesBuffer:: ; c800
	ds $100
wLYOverridesBufferEnd::
NEXTU
;adding GB_PRINTER
;GB Printer transmission data, ported from shinpokered - exactly 1300 bytes,
;overlapping the overworld map and the minigame SCX overrides; the printer is
;never used while either of those is live, and the map is reloaded after
;printing via ReloadMapAfterPrinter
wPrinterData:: ; c6e8
wPrinterSendState:: ; c6e8

	ds 1
wPrinterRowIndex:: ; c6e9

	ds 1
; Printer data header runs from c6ea to c6ed
wPrinterDataHeader:: ; c6ea
	ds 4
wPrinterChecksum:: ; c6ee
	dw

UNION
wPrinterSerialReceived:: ; c6f0
	ds 1
wPrinterStatusReceived:: ; c6f1
; bit 7: set if error 1 (battery low)
; bit 6: set if error 4 (too hot or cold)
; bit 5: set if error 3 (paper jammed or empty)
; if this and the previous byte are both $ff: error 2 (connection error)
	ds 1
;These are for temporarily handling printer settings
wc6f2:: ; c6f2
	ds 1
wc6f3:: ; c6f3
	ds 13
;filler for this section of the UNION
; c700
	ds $270
NEXTU
wPrinterSendDataSource1:: ; c6f0
; two 20-tile buffers
	ds $140
wPrinterSendDataSource2::
	ds $140
ENDU
wPrinterSendDataSource1End:: ; c970

wPrinterHandshake:: ; c970
	ds 1
wPrinterStatusFlags:: ; c971
	ds 1
wHandshakeFrameDelay:: ; c972
	ds 1
wPrinterSerialFrameDelay:: ; c973
	ds 1
wPrinterSendByteOffset:: ; c974
	dw
wPrinterDataSize:: ; c976
	dw
wPrinterTileBuffer:: ; c978
	ds SCREEN_HEIGHT * SCREEN_WIDTH
wPrinterStatusIndicator:: ; cae0
	ds 2
;used for storing commands having to do with printer transmission
wcae2:: ; cae2
	ds 1
wPrinterSettingsTempCopy:: ; cae3
	ds 17
wPrinterQueueLength:: ; caf4
	ds 1
wPrinterDataEnd:: ; caf5

wPrinterPokedexEntryTextPointer:: ; caf5
	dw

; caf7
	ds 2

wPrinterPokedexMonIsOwned:: ; caf9
	ds 227

;These appear to be for handling vram during printing
wcbdc:: ; cbdc
	ds 14
wcbea:: ; cbea
	ds 2
wcbec:: ; cbec
	ds 16
ENDU

wRedrawRowOrColumnSrcTiles:: ; cbfc
; the tiles of the row or column to be redrawn by RedrawRowOrColumn
	ds SCREEN_WIDTH * 2

; coordinates of the position of the cursor for the top menu item (id 0)
wTopMenuItemY:: ; cc24
	ds 1
wTopMenuItemX:: ; cc25
	ds 1

wCurrentMenuItem:: ; cc26
; the id of the currently selected menu item
; the top item has id 0, the one below that has id 1, etc.
; note that the "top item" means the top item currently visible on the screen
; add this value to [wListScrollOffset] to get the item's position within the list
	ds 1

wTileBehindCursor:: ; cc27
; the tile that was behind the menu cursor's current location
	ds 1

wMaxMenuItem:: ; cc28
; id of the bottom menu item
	ds 1

wMenuWatchedKeys:: ; cc29
; bit mask of keys that the menu will respond to
	ds 1

wLastMenuItem:: ; cc2a
; id of previously selected menu item
	ds 1

wPartyAndBillsPCSavedMenuItem:: ; cc2b
; It is mainly used by the party menu to remember the cursor position while the
; menu isn't active.
; It is also used to remember the cursor position of mon lists (for the
; withdraw/deposit/release actions) in Bill's PC so that it doesn't get lost
; when you choose a mon from the list and a sub-menu is shown. It's reset when
; you return to the main Bill's PC menu.
	ds 1

wBagSavedMenuItem:: ; cc2c
; It is used by the bag list to remember the cursor position while the menu
; isn't active.
	ds 1

wBattleAndStartSavedMenuItem:: ; cc2d
; It is used by the start menu to remember the cursor position while the menu
; isn't active.
; The battle menu uses it so that the cursor position doesn't get lost when
; a sub-menu is shown. It's reset at the start of each battle.
	ds 1

wPlayerMoveListIndex:: ; cc2e
	ds 1

wPlayerMonNumber:: ; cc2f
; index in party of currently battling mon
	ds 1

wMenuCursorLocation:: ; cc30
; the address of the menu cursor's current location within wTileMap
	ds 2

	ds 2

wMenuJoypadPollCount:: ; cc34
; how many times should HandleMenuInput poll the joypad state before it returns?
	ds 1

wMenuItemToSwap:: ; cc35
; id of menu item selected for swapping (counts from 1) (0 means that no menu item has been selected for swapping)
	ds 1

wListScrollOffset:: ; cc36
; offset of the current top menu item from the beginning of the list
; keeps track of what section of the list is on screen
	ds 1

wMenuWatchMovingOutOfBounds:: ; cc37
; If non-zero, then when wrapping is disabled and the player tries to go past
; the top or bottom of the menu, return from HandleMenuInput. This is useful for
; menus that have too many items to display at once on the screen because it
; allows the caller to scroll the entire menu up or down when this happens.
	ds 1

wTradeCenterPointerTableIndex:: ; cc38
	ds 1

	ds 1

wTextDest:: ; cc3a
; destination pointer for text output
; this variable is written to, but is never read from
	ds 2

wDoNotWaitForButtonPressAfterDisplayingText:: ; cc3c
; if non-zero, skip waiting for a button press after displaying text in DisplayTextID
	ds 1

wSerialSyncAndExchangeNybbleReceiveData:: ; cc3d
; the final received nybble is stored here by Serial_SyncAndExchangeNybble

wSerialExchangeNybbleTempReceiveData:: ; cc3d
; temporary nybble used by Serial_ExchangeNybble

wLinkMenuSelectionReceiveBuffer:: ; cc3d
; two byte buffer
; the received menu selection is stored twice
	ds 1

wSerialExchangeNybbleReceiveData:: ; cc3e
; the final received nybble is stored here by Serial_ExchangeNybble
	ds 1

	ds 3

wSerialExchangeNybbleSendData:: ; cc42
; this nybble is sent when using Serial_SyncAndExchangeNybble or Serial_ExchangeNybble

wLinkMenuSelectionSendBuffer:: ; cc42
; two byte buffer
; the menu selection byte is stored twice before sending

	ds 5

wLinkTimeoutCounter:: ; cc47
; 1 byte

wUnknownSerialCounter:: ; cc47
; 2 bytes

wEnteringCableClub:: ; cc47
	ds 1

wPlayerMoveAccuracyPercent:: ; new, to host the accuract in [0,100] rather than [0,255]
	ds 1

wWhichTradeMonSelectionMenu:: ; cc49
; $00 = player mons
; $01 = enemy mons

wMonDataLocation:: ; cc49
; 0 = player's party
; 1 = enemy party
; 2 = current box
; 3 = daycare
; bit 7 = manually set this to indicate some special thing like in-battle level-up is happening
;
; AddPartyMon uses it slightly differently.
; If the lower nybble is 0, the mon is added to the player's party, else the enemy's.
; If the entire value is 0, then the player is allowed to name the mon.
	ds 1

wMenuWrappingEnabled:: ; cc4a
; set to 1 if you can go from the bottom to the top or top to bottom of a menu
; set to 0 if you can't go past the top or bottom of the menu
	ds 1

wCheckFor180DegreeTurn:: ; cc4b
; whether to check for 180-degree turn (0 = don't, 1 = do)
	ds 1

	ds 1

wMissableObjectIndex:: ; cc4d
	ds 1

wPredefID:: ; cc4e
	ds 1
wPredefRegisters:: ; cc4f
	ds 6

wTrainerHeaderFlagBit:: ; cc55
	ds 1

	ds 1

wNPCMovementScriptPointerTableNum:: ; cc57
; which NPC movement script pointer is being used
; 0 if an NPC movement script is not running
	ds 1

wNPCMovementScriptBank:: ; cc58
; ROM bank of current NPC movement script
	ds 1

	ds 2

wUnusedCC5B:: ; cc5b

wVermilionDockTileMapBuffer:: ; cc5b
; 180 bytes

wOaksAideRewardItemName:: ; cc5b

wDexRatingNumMonsSeen:: ; cc5b

wFilteredBagItems:: ; cc5b
; List of bag items that has been filtered to a certain type of items,
; such as drinks or fossils.

wElevatorWarpMaps:: ; cc5b

wMonPartySpritesSavedOAM:: ; cc5b
; Saved copy of OAM for the first frame of the animation to make it easy to
; flip back from the second frame.
; $60 bytes

wTrainerCardBlkPacket:: ; cc5b
; $40 bytes

wSlotMachineSevenAndBarModeChance:: ; cc5b
; If a random number greater than this value is generated, then the player is
; allowed to have three 7 symbols or bar symbols line up.
; So, this value is actually the chance of NOT entering that mode.
; If the slot is lucky, it equals 250, giving a 5/256 (~2%) chance.
; Otherwise, it equals 253, giving a 2/256 (~0.8%) chance.

wHallOfFame:: ; cc5b
wBoostExpByExpAll:: ; cc5b
wAnimationType:: ; cc5b
; values between 0-6. Shake screen horizontally, shake screen vertically, blink Pokemon...

wNPCMovementDirections:: ; cc5b
	ds 1

wDexRatingNumMonsOwned:: ; cc5c
	ds 1

wDexRatingText:: ; cc5d
wTrainerCardBadgeAttributes:: ; cc5d
;gbcnote - modified to match yellow
	ds 1

wSlotMachineSavedROMBank:: ; cc5e
; ROM back to return to when the player is done with the slot machine
	ds 1

wMoveListCounter:: ; cc5f
; dafthunk : added for move dex

	ds 26

wAnimPalette:: ; cc79
	ds 1

	ds 29

wNPCMovementDirections2:: ; cc97
	ds 10

;joenote - Use the fat block at cca1 as a buffer for  moves
wMoveBuffer::

wNumStepsToTake:: ; cca1
; used in Pallet Town scripted movement
	ds 49

wRLEByteCount:: ; ccd2
	ds 1

wAddedToParty:: ; ccd3
; 0 = not added
; 1 = added

wSimulatedJoypadStatesEnd:: ; ccd3
; this is the end of the joypad states
; the list starts above this address and extends downwards in memory until here
; overloaded with below labels

wParentMenuItem:: ; ccd3

wCanEvolveFlags:: ; ccd3
; 1 flag for each party member indicating whether it can evolve
; The purpose of these flags is to track which mons levelled up during the
; current battle at the end of the battle when evolution occurs.
; Other methods of evolution simply set it by calling TryEvolvingMon.
	ds 1

wForceEvolution:: ; ccd4
	ds 1

; if [ccd5] != 1, the second AI layer is not applied
wAILayer2Encouragement:: ; ccd5
	ds 1

;joenote - store the power of the enemy move used last turn for AI layer 3 use
wAILastMovePower:: ;ccd6
	ds 1

; current HP of player and enemy substitutes
wPlayerSubstituteHP:: ; ccd7
	ds 1
wEnemySubstituteHP:: ; ccd8
	ds 1

wTestBattlePlayerSelectedMove:: ; ccd9
; The player's selected move during a test battle.
; InitBattleVariables sets it to the move Pound.
	ds 1

wAILastMoveEffect:: ; ccda
; Effect of the last move the enemy actually used (0 = none yet).
; Backs the AI anti-spam for heal/sleep moves.
	ds 1

wMoveMenuType:: ; ccdb
; 0=regular, 1=mimic, 2=above message box (relearn, heal pp..)
	ds 1

wPlayerSelectedMove:: ; ccdc
	ds 1
wEnemySelectedMove:: ; ccdd
	ds 1

wLinkBattleRandomNumberListIndex:: ; ccde
	ds 1

wAICount:: ; ccdf
; number of times remaining that AI action can occur
	ds 1

	ds 2

wEnemyMoveListIndex:: ; cce2
	ds 1

wLastSwitchInEnemyMonHP:: ; cce3
; The enemy mon's HP when it was switched in or when the current player mon
; was switched in, which was more recent.
; It's used to determine the message to print when switching out the player mon.
	ds 2

wTotalPayDayMoney:: ; cce5
; total amount of money made using Pay Day during the current battle
	ds 3

wSafariEscapeFactor:: ; cce8
	ds 1
wSafariBaitFactor:: ; cce9
	ds 1;

	ds 1

wTransformedEnemyMonOriginalDVs:: ; cceb
	ds 2

wMonIsDisobedient:: ds 1 ; cced

wPlayerDisabledMoveNumber:: ds 1 ; ccee
wEnemyDisabledMoveNumber:: ds 1 ; ccef

wInHandlePlayerMonFainted:: ; ccf0
; When running in the scope of HandlePlayerMonFainted, it equals 1.
; When running in the scope of HandleEnemyMonFainted, it equals 0.
	ds 1

wPlayerUsedMove:: ds 1 ; ccf1
wEnemyUsedMove:: ds 1 ; ccf2

wEnemyMonMinimized:: ds 1 ; ccf3

wMoveDidntMiss:: ds 1 ; ccf4

wPartyFoughtCurrentEnemyFlags:: ; ccf5
; flags that indicate which party members have fought the current enemy mon
	flag_array 6

wLowHealthAlarmDisabled:: ; ccf6
; Whether the low health alarm has been disabled due to the player winning the
; battle.
	ds 1

wPlayerMonMinimized:: ; ccf7
	ds 1

	ds 13

wLuckySlotHiddenObjectIndex:: ; cd05

wEnemyNumHits:: ; cd05
; number of hits by enemy in attacks like Double Slap, etc.

wEnemyBideAccumulatedDamage:: ; cd05
; the amount of damage accumulated by the enemy while biding (2 bytes)
	ds 2

;joenote - block of data that holds a score for the switch desireability of each AI trainer mon
;gets overwritten with zeroes at the end of battle 
wAIPartyMonScores:: ;cd07
	;8 bytes
	;-->6 bytes for roster scores
	;-->1 byte for storing the best score (wAIPartyMonScores + 6)
	;-->1 byte for storing the zero-indexed position with the best score (wAIPartyMonScores + 7)	
	ds 8

wInGameTradeGiveMonSpecies:: ; cd0f

wPlayerMonUnmodifiedLevel:: ; cd0f
	ds 1

wInGameTradeTextPointerTablePointer:: ; cd10

wPlayerMonUnmodifiedMaxHP:: ; cd10
	ds 2

wInGameTradeTextPointerTableIndex:: ; cd12

wPlayerMonUnmodifiedAttack:: ; cd12
	ds 1
wInGameTradeGiveMonName:: ; cd13
	ds 1
wPlayerMonUnmodifiedDefense:: ; cd14
	ds 2
wPlayerMonUnmodifiedSpeed:: ; cd16
	ds 2
wPlayerMonUnmodifiedSpecial:: ; cd18
	ds 2

wPlayerMonUnmodifiedSpecialDefense::
	ds 2

; stat modifiers for the player's current pokemon
; value can range from 1 - 13 ($1 to $D)
; 7 is normal

wPlayerMonStatMods::
wPlayerMonAttackMod:: ; cd1a
	ds 1
wPlayerMonDefenseMod:: ; cd1b
	ds 1
wPlayerMonSpeedMod:: ; cd1c
	ds 1
wPlayerMonSpecialMod:: ; cd1d
	ds 1

wInGameTradeReceiveMonName:: ; cd1e

wPlayerMonAccuracyMod:: ; cd1e
	ds 1
wPlayerMonEvasionMod:: ; cd1f
	ds 1
wPlayerMonSpecialDefMod:: ; cd22
	ds 1

	ds 2

wEnemyMonUnmodifiedLevel:: ; cd23
	ds 1
wEnemyMonUnmodifiedMaxHP:: ; cd24
	ds 2
wEnemyMonUnmodifiedAttack:: ; cd26
	ds 2
wEnemyMonUnmodifiedDefense:: ; cd28
	ds 1

wInGameTradeMonNick:: ; cd29
	ds 1

wEnemyMonUnmodifiedSpeed:: ; cd2a
	ds 2
wEnemyMonUnmodifiedSpecial:: ; cd2c
	ds 1

wEngagedTrainerClass:: ; cd2d
	ds 1
wEnemyMonUnmodifiedSpecialDefense::
	ds 2

wEngagedTrainerSet:: ; cd2e
;	ds 1

; stat modifiers for the enemy's current pokemon
; value can range from 1 - 13 ($1 to $D)
; 7 is normal

wEnemyMonStatMods::
wEnemyMonAttackMod:: ; cd2e
	ds 1
wEnemyMonDefenseMod:: ; cd2f
	ds 1
wEnemyMonSpeedMod:: ; cd30
	ds 1
wEnemyMonSpecialMod:: ; cd31
	ds 1
wEnemyMonAccuracyMod:: ; cd32
	ds 1
wEnemyMonEvasionMod:: ; cd33
	ds 1

wEnemyMonSpecialDefMod:: ; cd38
; shares its byte with the trade species buffer, like AccuracyMod does with the trade name buffer
wInGameTradeReceiveMonSpecies::
	ds 1

	ds 2

wNPCMovementDirections2Index:: ; cd37

wUnusedCD37:: ; cd37

wFilteredBagItemsCount:: ; cd37
; number of items in wFilteredBagItems list
	ds 1

wSimulatedJoypadStatesIndex:: ; cd38
; the next simulated joypad state is at wSimulatedJoypadStatesEnd plus this value minus 1
; 0 if the joypad state is not being simulated
	ds 1

;joenote - replace wasted bytes and put them to use
;3 bytes
wPrintNumDE:: ;cd39
wTempColCoords::	;temp location for collision tile coordinates
	ds 3

wOverrideSimulatedJoypadStatesMask:: ; cd3c	;joenote - bumped down from cd3b
; mask indicating which real button presses can override simulated ones
; XXX is it ever not 0?
	ds 1

wFallingObjectsMovementData:: ; cd3d
; up to 20 bytes (one byte for each falling object)

wSavedY:: ; cd3d

wTempSCX:: ; cd3d

wBattleTransitionCircleScreenQuadrantY:: ; cd3d
; 0 = upper half (Y < 9)
; 1 = lower half (Y >= 9)

wBattleTransitionCopyTilesOffset:: ; cd3d
; 2 bytes
; after 1 row/column has been copied, the offset to the next one to copy from

wInwardSpiralUpdateScreenCounter:: ; cd3d
; counts down from 7 so that every time 7 more tiles of the spiral have been
; placed, the tile map buffer is copied to VRAM so that progress is visible

wHoFTeamIndex:: ; cd3d

wSSAnneSmokeDriftAmount:: ; cd3d
; multiplied by 16 to get the number of times to go right by 2 pixels

wRivalStarterTemp:: ; cd3d

wBoxMonCounts:: ; cd3d
; 12 bytes
; array of the number of mons in each box

wPPRestoreItem:: ; cd3d

wWereAnyMonsAsleep:: ; cd3d

wCanPlaySlots:: ; cd3d

wNumShakes:: ; cd3d

wDayCareStartLevel:: ; cd3d
; the level of the mon at the time it entered day care

wWhichBadge:: ; cd3d

wPriceTemp:: ; cd3d
; 3-byte BCD number

wTitleMonSpecies:: ; cd3d

wPlayerCharacterOAMTile:: ; cd3d

wMoveDownSmallStarsOAMCount:: ; cd3d
; the number of small stars OAM entries to move down

wChargeMoveNum:: ; cd3d

wCoordIndex:: ; cd3d

wOptionsTextSpeedCursorX:: ; cd3d

wBoxNumString:: ; cd3d

wTrainerInfoTextBoxWidthPlus1:: ; cd3d

wSwappedMenuItem:: ; cd3d

wHoFMonSpecies:: ; cd3d

wFieldMoves:: ; cd3d
; 4 bytes	;joenote - extended to 5 bytes
; the current mon's field moves

wBadgeNumberTile:: ; cd3d
; tile ID of the badge number being drawn

wRodResponse:: ; cd3d
; 0 = no bite
; 1 = bite
; 2 = no fish on map

wWhichTownMapLocation:: ; cd3d

wStoppingWhichSlotMachineWheel:: ; cd3d
; which wheel the player is trying to stop
; 0 = none, 1 = wheel 1, 2 = wheel 2, 3 or greater = wheel 3

wTradedPlayerMonSpecies:: ; cd3d

wTradingWhichPlayerMon:: ; cd3d

wChangeBoxSavedMapTextPointer:: ; cd3d

wFlyAnimUsingCoordList:: ; cd3d

wPlayerSpinInPlaceAnimFrameDelay:: ; cd3d

wPlayerSpinWhileMovingUpOrDownAnimDeltaY:: ; cd3d

wHiddenObjectFunctionArgument:: ; cd3d

wWhichTrade:: ; cd3d
; which entry from TradeMons to select

wTrainerSpriteOffset:: ; cd3d

wUnusedCD3D:: ; cd3d
	ds 1

wHUDPokeballGfxOffsetX:: ; cd3e
; difference in X between the next ball and the current one

wBattleTransitionCircleScreenQuadrantX:: ; cd3e
; 0 = left half (X < 10)
; 1 = right half (X >= 10)

wSSAnneSmokeX:: ; cd3e

wRivalStarterBallSpriteIndex:: ; cd3e

wDayCareNumLevelsGrown:: ; cd3e

wOptionsBattleAnimCursorX:: ; cd3e

wTrainerInfoTextBoxWidth:: ; cd3e

wHoFPartyMonIndex:: ; cd3e

wNumCreditsMonsDisplayed:: ; cd3e
; the number of credits mons that have been displayed so far

wBadgeNameTile:: ; cd3e
; first tile ID of the name being drawn

wFlyLocationsList:: ; cd3e
; 11 bytes plus $ff sentinel values at each end

wSlotMachineWheel1Offset:: ; cd3e

wTradedEnemyMonSpecies:: ; cd3e

wTradingWhichEnemyMon:: ; cd3e

wFlyAnimCounter:: ; cd3e

wPlayerSpinInPlaceAnimFrameDelayDelta:: ; cd3e

wPlayerSpinWhileMovingUpOrDownAnimMaxY:: ; cd3e

wHiddenObjectFunctionRomBank:: ; cd3e

wTrainerEngageDistance:: ; cd3e
	ds 1

wHUDGraphicsTiles:: ; cd3f
; 3 bytes

wDayCareTotalCost:: ; cd3f
; 2-byte BCD number

wJigglypuffFacingDirections:: ; cd3f

wOptionsBattleStyleCursorX:: ; cd3f

wTrainerInfoTextBoxNextRowOffset:: ; cd3f

wHoFMonLevel:: ; cd3f

wBadgeOrFaceTiles:: ; cd3f
; 8 bytes
; a list of the first tile IDs of each badge or face (depending on whether the
; badge is owned) to be drawn on the trainer screen

wSlotMachineWheel2Offset:: ; cd3f

wNameOfPlayerMonToBeTraded:: ; cd3f

wFlyAnimBirdSpriteImageIndex:: ; cd3f

wPlayerSpinInPlaceAnimFrameDelayEndValue:: ; cd3f

wPlayerSpinWhileMovingUpOrDownAnimFrameDelay:: ; cd3f

wHiddenObjectIndex:: ; cd3f

wTrainerFacingDirection:: ; cd3f
	ds 1

wHoFMonOrPlayer:: ; cd40
; show mon or show player?
; 0 = mon
; 1 = player

wSlotMachineWheel3Offset:: ; cd40

wPlayerSpinInPlaceAnimSoundID:: ; cd40

wHiddenObjectY:: ; cd40

wTrainerScreenY:: ; cd40

wUnusedCD40:: ; cd40
	ds 1

wDayCarePerLevelCost:: ; cd41
; 2-byte BCD number (always set to $0100)

wHoFTeamIndex2:: ; cd41

wHiddenItemOrCoinsIndex:: ; cd41

wTradedPlayerMonOT:: ; cd41

wHiddenObjectX:: ; cd41

wSlotMachineWinningSymbol:: ; cd41
; the OAM tile number of the upper left corner of the winning symbol minus 2

wSlotMachineWheel1BottomTile:: ; cd41

wTrainerScreenX:: ; cd41
	ds 1
; a lot of the uses for these values use more than the said address

wHoFTeamNo:: ; cd42

wNumFieldMoves:: ; cd42	;joenote - moved to cd42 from cd41

wSlotMachineWheel1MiddleTile:: ; cd42

	ds 1

wSlotMachineWheel1TopTile:: ; cd43

wFieldMovesLeftmostXCoord:: ; joenote - moved to cd43 from cd42
	ds 1

wLastFieldMoveID:: ; joenote - moved to cd44 from cd43
; unused

wSlotMachineWheel2BottomTile:: ; cd44
	ds 1

wSlotMachineWheel2MiddleTile:: ; cd45
	ds 1

wTempCoins1:: ; cd46
; 2 bytes
; temporary variable used to add payout amount to the player's coins

wSlotMachineWheel2TopTile:: ; cd46
	ds 1

wBattleTransitionSpiralDirection:: ; cd47
; 0 = outward, 1 = inward

wSlotMachineWheel3BottomTile:: ; cd47
	ds 1

wSlotMachineWheel3MiddleTile:: ; cd48

wFacingDirectionList:: ; cd48
; 4 bytes (also, the byte before the start of the list (cd47) is used a temp
;          variable when the list is rotated)
; used when spinning the player's sprite
	ds 1

wSlotMachineWheel3TopTile:: ; cd49

wTempObtainedBadgesBooleans::
; 8 bytes
; temporary list created when displaying the badges on the trainer screen
; one byte for each badge; 0 = not obtained, 1 = obtained
	ds 1

wTempCoins2:: ; cd4a
; 2 bytes
; temporary variable used to subtract the bet amount from the player's coins

wPayoutCoins:: ; cd4a
; 2 bytes
	ds 2

wTradedPlayerMonOTID:: ; cd4c

wSlotMachineFlags:: ; cd4c
; These flags are set randomly and control when the wheels stop.
; bit 6: allow the player to win in general
; bit 7: allow the player to win with 7 or bar (plus the effect of bit 6)
	ds 1

wSlotMachineWheel1SlipCounter:: ; cd4d
; wheel 1 can "slip" while this is non-zero

wCutTile:: ; cd4d
; $3d = tree tile
; $52 = grass tile
	ds 1

wSlotMachineWheel2SlipCounter:: ; cd4e
; wheel 2 can "slip" while this is non-zero

wTradedEnemyMonOT:: ; cd4e
	ds 1

wSavedPlayerScreenY:: ; cd4f

wSlotMachineRerollCounter:: ; cd4f
; The remaining number of times wheel 3 will roll down a symbol until a match is
; found, when winning is enabled. It's initialized to 4 each bet.

wEmotionBubbleSpriteIndex:: ; cd4f
; the index of the sprite the emotion bubble is to be displayed above
	ds 1

wWhichEmotionBubble:: ; cd50

wSlotMachineBet:: ; cd50
; how many coins the player bet on the slot machine (1 to 3)

wSavedPlayerFacingDirection:: ; cd50

wWhichAnimationOffsets:: ; cd50
; 0 = cut animation, 1 = boulder dust animation
	ds 9

wTradedEnemyMonOTID:: ; cd59
	ds 2

wStandingOnWarpPadOrHole:: ; cd5b
; 0 = neither
; 1 = warp pad
; 2 = hole

wOAMBaseTile:: ; cd5b

wGymTrashCanIndex:: ; cd5b
	ds 1

wSymmetricSpriteOAMAttributes:: ; cd5c
	ds 1

wMonPartySpriteSpecies:: ; cd5d
	ds 1

wFlyUserIconId:: ; cd5d
; party icon id of the mon that used FLY
; aliased on wMonPartySpriteSpecies (naming screen only, and the naming
; screen cannot run during the fly flow). Stashed when the fly menu opens,
; used by the town map cursor and the fly departure/arrival cutscenes
	ds 1

wLeftGBMonSpecies:: ; cd5e
; in the trade animation, the mon that leaves the left gameboy
	ds 1

wRightGBMonSpecies:: ; cd5f
; in the trade animation, the mon that leaves the right gameboy
	ds 1

wMiscFlags:: ; cd60
; bit 0: is player engaged by trainer (to avoid being engaged by multiple trainers simultaneously)
; bit 1: boulder dust animation (from using Strength) pending
; bit 2: used for unknown stuff
; bit 3: using generic PC
; bit 4: skip updating sprites when displaying a text ID
;		joenote - also used to flag for when you are withdrawing boxed item's from the pc
; bit 5: don't play sound when A or B is pressed in menu
; bit 6: tried pushing against boulder once (you need to push twice before it will move)
; bit 7: used for some kind of dungeon warp in maps where you fall down holes (debug feature?)
	ds 1

	ds 9

wActionResultOrTookBattleTurn:: ; cd6a
; This has overlapping related uses.
; When the player tries to use an item or use certain field moves, 0 is stored
; when the attempt fails and 1 is stored when the attempt succeeds.
; In addition, some items store 2 for certain types of failures, but this
; cannot happen in battle.
; In battle, a non-zero value indicates the player has taken their turn using
; something other than a move (e.g. using an item or switching pokemon).
; So, when an item is successfully used in battle, this value becomes non-zero
; and the player is not allowed to make a move and the two uses are compatible.
;jooenote - in battle player switching makes this value $A
	ds 1

wJoyIgnore:: ; cd6b
; Set buttons are ignored.
	ds 1

wDownscaledMonSize:: ; cd6c
; size of downscaled mon pic used in pokeball entering/exiting animation
; $00 = 5×5
; $01 = 3×3

wNumMovesMinusOne:: ; cd6c
; FormatMovesString stores the number of moves minus one here
	ds 1

UNION

wcd6d:: ds 4 ; buffer for various data

wStatusScreenCurrentPP:: ; cd71
; temp variable used to print a move's current PP on the status screen
	ds 1

	ds 6

wNormalMaxPPList:: ; cd78
; list of normal max PP (without PP up) values
	ds 9

NEXTU

wEvosMoves:: ds MAX_EVOLUTIONS * EVOLUTION_SIZE + 1
.end::

ENDU

wSerialOtherGameboyRandomNumberListBlock:: ; cd82
; buffer for transferring the random number list generated by the other gameboy

wTileMapBackup2:: ; cd82
; second buffer for temporarily saving and restoring current screen's tiles (e.g. if menus are drawn on top)
	ds 20 * 18

wNamingScreenNameLength:: ; ceea

wEvoOldSpecies:: ; ceea

wBuffer:: ; ceea
; Temporary storage area of 30 bytes.

wTownMapCoords:: ; ceea
; lower nybble is x, upper nybble is y

wLearningMovesFromDayCare:: ; ceea
; whether WriteMonMoves is being used to make a mon learn moves from day care
; non-zero if so

wChangeMonPicEnemyTurnSpecies:: ; ceea

wHPBarMaxHP:: ; ceea
	ds 1

wNamingScreenSubmitName:: ; ceeb
; non-zero when the player has chosen to submit the name

wChangeMonPicPlayerTurnSpecies:: ; ceeb

wEvoNewSpecies:: ; ceeb
	ds 1

wAlphabetCase:: ; ceec
; 0 = upper case
; 1 = lower case

wEvoMonTileOffset:: ; ceec

wHPBarOldHP:: ; ceec
	ds 1

wEvoCancelled:: ; ceed
	ds 1

wNamingScreenLetter:: ; ceee

wHPBarNewHP:: ; ceee
	ds 2
wHPBarDelta:: ; cef0
	ds 1

wHPBarTempHP:: ; cef1
	ds 2

wDexMaxSeenMove::
wDexMaxSeenMon::
	ds 2

	ds 9

wHPBarHPDifference:: ; cefe
	ds 1
	ds 7

wAIItem:: ; cf06
; the item that the AI used
	ds 1

wUsedItemOnWhichPokemon:: ; cf07
	ds 1

wAnimSoundID:: ; cf08
; sound ID during battle animations
	ds 1

wBankswitchHomeSavedROMBank:: ; cf09
; used as a storage value for the bank to return to after a BankswitchHome (bankswitch in homebank)
	ds 1

wBankswitchHomeTemp:: ; cf0a
; used as a temp storage value for the bank to switch to
	ds 1

wBoughtOrSoldItemInMart:: ; cf0b
; 0 = nothing bought or sold in pokemart
; 1 = bought or sold something in pokemart
; this value is not used for anything
	ds 1

wBattleResult:: ; cf0c
; $00 - win
; $01 - lose
; $02 - draw
	ds 1

wAutoTextBoxDrawingControl:: ; cf0d
; bit 0: if set, DisplayTextID automatically draws a text box
	ds 1

wcf0d:: ds 1 ; used with some overworld scripts (not exactly sure what it's used for)

wTilePlayerStandingOn:: ; cf0f
; used in CheckForTilePairCollisions2 to store the tile the player is on
	ds 1

wNPCNumScriptedSteps:: ds 1 ; cf10

wNPCMovementScriptFunctionNum:: ; cf11
; which script function within the pointer table indicated by
; wNPCMovementScriptPointerTableNum
	ds 1

wTextPredefFlag:: ; cf12
; bit 0: set when printing a text predef so that DisplayTextID doesn't switch
;        to the current map's bank
	ds 1

wPredefParentBank:: ; cf13
	ds 1

wSpriteIndex:: ds 1

wCurSpriteMovement2:: ; cf15
; movement byte 2 of current sprite
	ds 1

	ds 2

wNPCMovementScriptSpriteOffset:: ; cf18
; sprite offset of sprite being controlled by NPC movement script
	ds 1

wScriptedNPCWalkCounter:: ; cf19
	ds 1

	ds 1

;joenote - used for temporary GBC color control settings
wGBCColorControl:: ; cf1b
	;bits 0 & 1 --> a value from 0 to 3 to select color 0 through 3
	;bits 2, 3, & 4 --> a value from 0 to 7 to select BGP/OBP 0 through 7
	;bit 5 --> 0 = BGP | 1 = OBP
	;bits 6 & 7 are unused
	ds 1

wOnSGB:: ; cf1c
; if running on SGB, it's 1, else it's 0
	ds 1

wDefaultPaletteCommand:: ; cf1d
	ds 1

wPlayerHPBarColor:: ; cf1e

wWholeScreenPaletteMonSpecies:: ; cf1e
; species of the mon whose palette is used for the whole screen
	ds 1

wEnemyHPBarColor:: ; cf1f
wWholeScreenPaletteMonShiny:: ; cf1f
; aliased on a battle-only byte like wWholeScreenPaletteMonSpecies above
; 1 = apply the shiny palette to the whole screen mon (trade, evolution, hall of fame)
	ds 1

; 0: green
; 1: yellow
; 2: red
wPartyMenuHPBarColors:: ; cf20
	ds 6

wStatusScreenHPBarColor:: ; cf26
	ds 1

; wispnote - PKMN Levels at the Begining of a Battle.
; Required to correctly execute the level-up procedure.
wStartBattleLevels:: 
	ds PARTY_LENGTH ;which is 6 bytes

wWholeScreenPaletteMonType2:: ; cf2d
; True type2
; 0 = base palette (trade, exchange)
	ds 1

wCopyingSGBTileData:: ; cf2e

wWhichPartyMenuHPBar:: ; cf2e

wPalPacket:: ; cf2e
	ds 1

wPartyMenuBlkPacket:: ; cf2f
; $30 bytes
	ds 9
;gbcnote - modified to match yellow
wPartyHPBarAttributes:: ; cf38
	ds 20

wExpAmountGained:: ; cf4c
; 2-byte big-endian number
; the total amount of exp a mon gained

wcf4b:: ds 2 ; storage buffer for various strings

wGainBoostedExp:: ; cf4e
	ds 1

wDexMinSeenMon::
wDexMinSeenMove:: 
	ds 2

	ds 15

wGymCityName:: ; cf60
	ds 17

wGymLeaderName:: ; cf71
	ds NAME_LENGTH

UNION

ds 16

NEXTU

wStoredMovedexListIndex:: db 
wItemList:: db ; cf7d
; 7 unused bytes left
;;;;;;;;;;
ENDU

wListPointer:: ; cf8c
	ds 2

wTrainerPPTracker:: ; cf8e
; 2 bytes
; used to store pointers, but never read
;joenote - used as a temp location for storing pointers for PP tracking
	ds 2

wItemPrices:: ; cf90
	ds 2

wcf91:: ds 1 ; used with a lot of things (too much to list here)

wWhichPokemon:: ; cf93	;this is zero-indexed (values of 0 to 5)
; which pokemon you selected
	ds 1

wPrintItemPrices:: ; cf94
; if non-zero, then print item prices when displaying lists
	ds 1

wHPBarType:: ; cf95
; type of HP bar
; $00 = enemy HUD in battle
; $01 = player HUD in battle / status screen
; $02 = party menu

wListMenuID:: ; cf95
; ID used by DisplayListMenuID
	ds 1

wRemoveMonFromBox:: ; cf96
; if non-zero, RemovePokemon will remove the mon from the current box,
; else it will remove the mon from the party

wMoveMonType:: ; cf96
; 0 = move from box to party
; 1 = move from party to box
; 2 = move from daycare to party
; 3 = move from party to daycare
	ds 1

wItemQuantity:: ; cf97
	ds 1

wMaxItemQuantity:: ; cf98
	ds 1

; LoadMonData copies mon data here
wLoadedMon:: party_struct wLoadedMon ; cf99

wFontLoaded:: ; cfc5	
; bit 0: The space in VRAM that is used to store walk animation tile patterns
;        for the player and NPCs is in use for font tile patterns.
;        This means that NPC movement must be disabled.
;joenote - use bits 1 to 6 for tracking which trainer ai pkmn have already been sent out
;bit 1: 1st pkmn (position 0)
;bit 2: 2nd pkmn (position 1)
;bit 3: 3rd pkmn (position 2)
;bit 4: 4th pkmn (position 3)
;bit 5: 5th pkmn (position 4)
;bit 6: 6th pkmn (position 5)
;bit 7: force a wild pokemon with shiny DVs if set
	ds 1

wWalkCounter:: ; cfc6
; walk animation counter
	ds 1

wTileInFrontOfPlayer:: ; cfc7
; background tile number in front of the player (either 1 or 2 steps ahead)
	ds 1

wAudioFadeOutControl:: ; cfc8
; The desired fade counter reload value is stored here prior to calling
; PlaySound in order to cause the current music to fade out before the new
; music begins playing. Storing 0 causes no fade out to occur and the new music
; to begin immediately.
; This variable has another use related to fade-out, as well. PlaySound stores
; the sound ID of the music that should be played after the fade-out is finished
; in this variable. FadeOutAudio checks if it's non-zero every V-Blank and
; fades out the current audio if it is. Once it has finished fading out the
; audio, it zeroes this variable and starts playing the sound ID stored in it.
	ds 1

wAudioFadeOutCounterReloadValue:: ; cfc9
	ds 1

wAudioFadeOutCounter:: ; cfca
	ds 1

wLastMusicSoundID:: ; cfcb
; This is used to determine whether the default music is already playing when
; attempting to play the default music (in order to avoid restarting the same
; music) and whether the music has already been stopped when attempting to
; fade out the current music (so that the new music can be begin immediately
; instead of waiting).
; It sometimes contains the sound ID of the last music played, but it may also
; contain $ff (if the music has been stopped) or 0 (because some routines zero
; it in order to prevent assumptions from being made about the current state of
; the music).
	ds 1

wUpdateSpritesEnabled:: ; cfcc
; $00 = causes sprites to be hidden and the value to change to $ff
; $01 = enabled
; $ff = disabled
; other values aren't used
	ds 1

wEnemyMoveNum:: ; cfcd
	ds 1
wEnemyMoveEffect:: ; cfce
	ds 1
wEnemyMovePower:: ; cfcf
	ds 1
wEnemyMoveType:: ; cfd0
	ds 1
wEnemyMoveAccuracy:: ; cfd1
	ds 1
wEnemyMoveMaxPP:: ; cfd2
	ds 1
wPlayerMoveNum:: ; cfd3
	ds 1
wPlayerMoveEffect:: ; cfd4
	ds 1
wPlayerMovePower:: ; cfd5
	ds 1
wPlayerMoveType:: ; cfd6
	ds 1
wPlayerMoveAccuracy:: ; cfd7
	ds 1
wPlayerMoveMaxPP:: ; cfd8
	ds 1


wEnemyMonSpecies2:: ; cfd9
	ds 1
wBattleMonSpecies2:: ; cfda
	ds 1

wEnemyMonNick:: ds NAME_LENGTH ; cfdb

wEnemyMon:: battle_struct wEnemyMon ; cfe6

wEnemyMonBaseStats:: ds 6
wEnemyMonActualCatchRate:: ds 1
wEnemyMonBaseExp:: ds 1

wBattleMonNick:: ds NAME_LENGTH ; d00a
wBattleMon:: battle_struct wBattleMon ; d015


wTrainerClass:: ; d032
	ds 1

	ds 1

wTrainerPicPointer:: ; d034
	ds 2
wBattleMonSpeciesOriginal:: ;d036	;joenote - used to backup a transformed mon's real species
	ds 1

wTempMoveNameBuffer:: ; d037

wLearnMoveMonName:: ; d037
; The name of the mon that is learning a move.
	ds 16

wTrainerBaseMoney:: ; d047
; 2-byte BCD number
; money received after battle = base money × level of highest-level enemy mon
	ds 2

wMissableObjectCounter:: ; d049
	ds 1

wTrainerName:: ; d04b
; 13 bytes for the letters of the opposing trainer
; the name is terminated with $50 with possible
; unused trailing letters
	ds 13

wIsInBattle:: ; d058
; lost battle, this is -1 or FF
; no battle, this is 0
; wild battle, this is 1
; trainer battle, this is 2
	ds 1

wPartyGainExpFlags:: ; d059
; flags that indicate which party members should be be given exp when GainExperience is called
	flag_array 6

wCurOpponent:: ; d05a
; in a wild battle, this is the species of pokemon
; in a trainer battle, this is the trainer class + OPP_ID_OFFSET
	ds 1

wBattleType:: ; d05b
; in normal battle, this is 0
; in old man battle, this is 1
; in safari battle, this is 2
	ds 1

wDamageMultipliers:: ; d05c
; bits 0-6: Effectiveness
   ;  $0 = immune
   ;  $2 = really not very effective (quarter damage)
   ;  $5 = not very effective
   ;  $a = neutral
   ; $14 = super-effective
   ; $28 = really super-effective (quadruple damage)
; bit 7: STAB
	ds 1

wLoneAttackNo:: ; d05d
; which entry in LoneAttacks to use
wGymLeaderNo:: ; d05d
; it's actually the same thing as ^
	ds 1
wTrainerNo:: ; d05e
; which instance of [youngster, lass, etc] is this?
	ds 1

wCriticalHitOrOHKO:: ; d05f
; $00 = normal attack
; $01 = critical hit
; $02 = successful OHKO
; $ff = failed OHKO
	ds 1

wMoveMissed:: ; d060
;0 if didn't miss
;1 if regular miss
;2 if miss due to damage being reduced to 0 in calculations
	ds 1

wPlayerStatsToDouble:: ; d061
; always 0
;joenote - putting this back into use
;set bit to flag the stat
;bit 0 - attack
;bit 1 - defence
;bit 2 - speed
;bit 3 - special
	ds 1

wPlayerStatsToHalve:: ; d062
; always 0
;joenote - putting this back into use
;set bit to flag the stat
;bit 0 - attack
;bit 1 - defence
;bit 2 - speed
;bit 3 - special
	ds 1

wPlayerBattleStatus1:: ; d063
; bit 0 - bide
; bit 1 - thrash / petal dance
; bit 2 - attacking multiple times (e.g. double kick)
; bit 3 - flinch
; bit 4 - charging up for attack
; bit 5 - using multi-turn move (e.g. wrap)
; bit 6 - invulnerable to normal attack (using fly/dig)
; bit 7 - confusion
	ds 1

wPlayerBattleStatus2:: ; d064
; bit 0 - X Accuracy effect
; bit 1 - protected by "mist"
; bit 2 - focus energy effect
; bit 4 - has a substitute
; bit 5 - need to recharge
; bit 6 - rage
; bit 7 - leech seeded
	ds 1

wPlayerBattleStatus3:: ; d065
; bit 0 - toxic
; bit 1 - light screen
; bit 2 - reflect
; bit 3 - transformed
; bit 4 & 5 - unused?
; bit 6 & 7 - partial trapping spam counter
	ds 1

wEnemyStatsToDouble:: ; d066
; always 0
;joenote - putting this back into use
;set bit to flag the stat
;bit 0 - attack
;bit 1 - defence
;bit 2 - speed
;bit 3 - special
	ds 1

wEnemyStatsToHalve:: ; d067
; always 0
;joenote - putting this back into use
;set bit to flag the stat
;bit 0 - attack
;bit 1 - defence
;bit 2 - speed
;bit 3 - special
	ds 1

wEnemyBattleStatus1:: ; d068
	ds 1
wEnemyBattleStatus2:: ; d069
	ds 1
wEnemyBattleStatus3:: ; d06a
	ds 1

wPlayerNumAttacksLeft::
; when the player is attacking multiple times, the number of attacks left
	ds 1

wPlayerConfusedCounter:: ; d06c
	ds 1

wPlayerToxicCounter:: ; d06d
	ds 1

wPlayerDisabledMove:: ; d06e
; high nibble: which move is disabled (1-4)
; low nibble: disable turns left
	ds 1

wMaxLevel::
; store current max level
	ds 1

wEnemyNumAttacksLeft:: ; d070
; when the enemy is attacking multiple times, the number of attacks left
	ds 1

wEnemyConfusedCounter:: ; d071
	ds 1

wEnemyToxicCounter:: ; d072
	ds 1

wEnemyDisabledMove:: ; d073
; high nibble: which move is disabled (1-4)
; low nibble: disable turns left
	ds 1

wPlayerNumHits:: ; d075
; number of hits by player in attacks like Double Slap, etc.

wPlayerBideAccumulatedDamage:: ; d075
; the amount of damage accumulated by the player while biding (2 bytes)

wUnknownSerialCounter2:: ; d075
; 2 bytes

	ds 4

wEscapedFromBattle::
; non-zero when an item or move that allows escape from battle was used
	ds 1

wAmountMoneyWon:: ; d07a
; 3-byte BCD number

wObjectToHide:: ; d07a
	ds 1

wObjectToShow:: ; d07b
	ds 1

wHowLatestBattleEnded::
; bit 0: set if ended with escape (wEscapedFromBattle)
; bit 1: set if ended with caught
; only reset at start of battle
	ds 1

wDefaultMap:: ; d07d
; the map you will start at when the debug bit is set

wMenuItemOffset:: ; d07d

wAnimationID:: ; d07d
; ID number of the current battle animation
	ds 1

wNamingScreenType:: ; d07e

wPartyMenuTypeOrMessageID:: ; d07e

wTempTilesetNumTiles:: ; d07e
; temporary storage for the number of tiles in a tileset
	ds 1

wSavedListScrollOffset:: ; d07f
; used by the pokemart code to save the existing value of wListScrollOffset
; so that it can be restored when the player is done with the pokemart NPC
	ds 1

; base coordinates of frame block
wBaseCoordX:: ; d082
	ds 1
wBaseCoordY:: ; d083
	ds 1

; low health alarm counter/enable
; high bit = enable, others = timer to cycle frequencies
wLowHealthAlarm:: ds 1 ; d084

wFBTileCounter:: ; d085
; counts how many tiles of the current frame block have been drawn
	ds 1

wMovingBGTilesCounter2:: ; d086
	ds 1

wSubAnimFrameDelay:: ; d087
; duration of each frame of the current subanimation in terms of screen refreshes
	ds 1
wSubAnimCounter:: ; d088
; counts the number of subentries left in the current subanimation
	ds 1

wSaveFileStatus:: ; d089
; 1 = no save file or save file is corrupted
; 2 = save file exists and no corruption has been detected
	ds 1

wNumFBTiles:: ; d08a
; number of tiles in current battle animation frame block
	ds 1

wFlashScreenLongCounter:: ; d08b

wSpiralBallsBaseY:: ; d08b

wFallingObjectMovementByte:: ; d08b
; bits 0-6: index into FallingObjects_DeltaXs array (0 - 8)
; bit 7: direction; 0 = right, 1 = left

wNumShootingBalls:: ; d08b

wTradedMonMovingRight:: ; d08b
; $01 if mon is moving from left gameboy to right gameboy; $00 if vice versa

wOptionsInitialized:: ; d08b

wNewSlotMachineBallTile:: ; d08b

wCoordAdjustmentAmount:: ; d08b
; how much to add to the X/Y coord

wUnusedD08A:: ; d08b
	ds 1

wSpiralBallsBaseX:: ; d08c

wNumFallingObjects:: ; d08c

wSlideMonDelay:: ; d08c

wAnimCounter:: ; d08c
; generic counter variable for various animations

wSubAnimTransform:: ; d08c
; controls what transformations are applied to the subanimation
; 01: flip horizontally and vertically
; 02: flip horizontally and translate downwards 40 pixels
; 03: translate base coordinates of frame blocks, but don't change their internal coordinates or flip their tiles
; 04: reverse the subanimation
	ds 1

wEndBattleWinTextPointer:: ; d08d
	ds 2

wEndBattleLoseTextPointer:: ; d08f
	ds 2

wEndBattleTextRomBank:: ; d093
	ds 1

wSubAnimAddrPtr:: ; d095
; the address _of the address_ of the current subanimation entry
	ds 2

wSlotMachineAllowMatchesCounter:: ; d097
; If non-zero, the allow matches flag is always set.
; There is a 1/256 (~0.4%) chance that this value will be set to 60, which is
; the only way it can increase. Winning certain payout amounts will decrement it
; or zero it.

wSubAnimSubEntryAddr:: ; d097
; the address of the current subentry of the current subanimation
	ds 2

wOutwardSpiralTileMapPointer:: ; d09b
	ds 1

wPartyMenuAnimMonEnabled:: ; d09c

wTownMapSpriteBlinkingEnabled:: ; d09c
; non-zero when enabled. causes nest locations to blink on and off.
; the town selection cursor will blink regardless of what this value is

wUnusedD09B:: ; d09c
	ds 1

wFBDestAddr:: ; d09d
; current destination address in OAM for frame blocks (big endian)
	ds 2

wFBMode:: ; d09f
; controls how the frame blocks are put together to form frames
; specifically, after finishing drawing the frame block, the frame block's mode determines what happens
; 00: clean OAM buffer and delay
; 02: move onto the next frame block with no delay and no cleaning OAM buffer
; 03: delay, but don't clean OAM buffer
; 04: delay, without cleaning OAM buffer, and do not advance [wFBDestAddr], so that the next frame block will overwrite this one
	ds 1

wLinkCableAnimBulgeToggle:: ; d0a0
; 0 = small
; 1 = big

wIntroNidorinoBaseTile:: ; d0a0

wOutwardSpiralCurrentDirection:: ; d0a0

wDropletTile:: ; d0a0

wNewTileBlockID:: ; d0a0

wWhichBattleAnimTileset:: ; d0a0

wSquishMonCurrentDirection:: ; d0a0
; 0 = left
; 1 = right

wSlideMonUpBottomRowLeftTile:: ; d0a0
; the tile ID of the leftmost tile in the bottom row in AnimationSlideMonUp_
	ds 1

wDisableVBlankWYUpdate:: ds 1 ; if non-zero, don't update WY during V-blank

wSpriteCurPosX:: ; d0a2
	ds 1
wSpriteCurPosY:: ; d0a3
	ds 1
wSpriteWidth:: ; d0a4
	ds 1
wSpriteHeight:: ; d0a5
	ds 1
wSpriteInputCurByte:: ; d0a6
; current input byte
	ds 1
wSpriteInputBitCounter:: ; d0a7
; bit offset of last read input bit
	ds 1

wSpriteOutputBitOffset:: ; d0a8; determines where in the output byte the two bits are placed. Each byte contains four columns (2bpp data)
; 3 -> XX000000   1st column
; 2 -> 00XX0000   2nd column
; 1 -> 0000XX00   3rd column
; 0 -> 000000XX   4th column
	ds 1

wSpriteLoadFlags:: ; d0a9
; bit 0 determines used buffer (0 -> $a188, 1 -> $a310)
; bit 1 loading last sprite chunk? (there are at most 2 chunks per load operation)
	ds 1
wSpriteUnpackMode:: ; d0aa
	ds 1
wSpriteFlipped:: ; d0ab
	ds 1

wSpriteInputPtr:: ; d0ac
; pointer to next input byte
	ds 2
wSpriteOutputPtr:: ; d0ae
; pointer to current output byte
	ds 2
wSpriteOutputPtrCached:: ; d0b0
; used to revert pointer for different bit offsets
	ds 2
wSpriteDecodeTable0Ptr:: ; d0b2
; pointer to differential decoding table (assuming initial value 0)
	ds 2
wSpriteDecodeTable1Ptr:: ; d0b4
; pointer to differential decoding table (assuming initial value 1)
	ds 2

wd0b5:: ds 1 ; used as a temp storage area for Pokemon Species, and other Pokemon/Battle related things

wNameListType:: ; d0b7
	ds 1

wPredefBank:: ; d0b8
	ds 1

wMonHeader:: ; d0b9

wMonHIndex:: ; d0b9
; In the ROM base stats data structure, this is the dex number, but it is
; overwritten with the internal index number after the header is copied to WRAM.
	ds 1

wMonHBaseStats:: ; d0ba
wMonHBaseHP:: ; d0ba
	ds 1
wMonHBaseAttack:: ; d0bb
	ds 1
wMonHBaseDefense:: ; d0bc
	ds 1
wMonHBaseSpeed:: ; d0bd
	ds 1
wMonHBaseSpecial:: ; d0be
	ds 1
wMonHBaseSpDef:: ; d0bf
	ds 1

wMonHTypes:: ; d0c0
wMonHType1:: ; d0c0
	ds 1
wMonHType2:: ; d0c1
	ds 1

wMonHCatchRate:: ; d0c2
	ds 1
wMonHBaseEXP:: ; d0c3
	ds 1
wMonHSpriteDim:: ; d0c4
	ds 1
wMonHFrontSprite:: ; d0c5
	ds 2
wMonHBackSprite:: ; d0c7
	ds 2

wMonHMoves:: ; d0c9
	ds NUM_MOVES

wMonHLearnset:: ; d0cd
; bit field
	flag_array 50 + 5

wMonHPicBank:: ; d0d4	;joenote - repurpose this filler byte to dynamically lookup the bank of font/back pics
	ds 1

wMonHGrowthRate:: ; d0d5
; no longer part of the 28-byte ROM entry, filled from GrowthRates
	ds 1

wSavedTilesetType:: ; d0d6
; saved at the start of a battle and then written back at the end of the battle
	ds 1

wDamage:: ; d0d8
	ds 2

wRepelRemainingSteps:: ; d0dc
	ds 1

wMoves:: ; d0dd
; list of moves for FormatMovesString
	ds 4

wMoveNum:: ; d0e1
	ds 1

wMovesString:: ; d0e2
	ds 56

;joenote - use this to backup which turn it is
;		- if $FF in battle, signals that the animation to be played is for self-inflicted damage
;		- used out of battle for tracking speed of walking & bike
wMiscsFlags2:: ; d11a	
	ds 1

wWalkBikeSurfStateCopy:: ; d11b
; wWalkBikeSurfState is sometimes copied here, but it doesn't seem to be used for anything
	ds 1

wInitListType:: ; d11c
; the type of list for InitList to init
	ds 1

wCapturedMonSpecies:: ; d11d
; 0 if no mon was captured
	ds 1

wFirstMonsNotOutYet:: ; d11e
; Non-zero when the first player mon and enemy mon haven't been sent out yet.
; It prevents the game from asking if the player wants to choose another mon
; when the enemy sends out their first mon and suppresses the "no will to fight"
; message when the game searches for the first non-fainted mon in the party,
; which will be the first mon sent out.
	ds 1

wNumSetBits::
wTypeEffectiveness::
wMoveType::
wPokedexNum:: 
; used as a Pokemon and Item storage value. Also used as an output value for CountSetBits
wMovedexMoveID::
wUsingPPUp::
wMaxPP::
; 0 for player, non-zero for enemy
wCalculateWhoseStats::
wPokeBallCaptureCalcTemp::
; lower nybble: number of shakes
; upper nybble: number of animations to play
wPokeBallAnimData:: ; d11f
	db

wForcePlayerToChooseMon:: ; d120
; When this value is non-zero, the player isn't allowed to exit the party menu
; by pressing B and not choosing a mon.
	ds 1

wNumRunAttempts::
; number of times the player has tried to run from battle
	ds 1

wEvolutionOccurred:: ; d122
	ds 1

wVBlankSavedROMBank:: ; d123
	ds 1

wDelayFrameBank:: ;d124		;joenote - added for bank backing-up
	ds 1

wIsKeyItem:: ; d125
	ds 1

wTextBoxID:: ; d126
	ds 1

wCurrentMapScriptFlags:: ds 1 ; not exactly sure what this is used for, but it seems to be used as a multipurpose temp flag value

wCurEnemyLVL:: ; d128
	ds 1

wItemListPointer:: ; d129
; pointer to list of items terminated by $FF
	ds 2

wListCount::
; number of entries in a list
	ds 1

wLinkState:: ; d12c
	ds 1

wTwoOptionMenuID:: ; d12d
	ds 1

wChosenMenuItem:: ; d12e
; the id of the menu item the player ultimately chose

wOutOfBattleBlackout:: ; d12e
; non-zero when the whole party has fainted due to out-of-battle poison damage
	ds 1

wMenuExitMethod:: ; d12f
; the way the user exited a menu
; for list menus and the buy/sell/quit menu:
; $01 = the user pressed A to choose a menu item
; $02 = the user pressed B to cancel
; for two-option menus:
; $01 = the user pressed A with the first menu item selected
; $02 = the user pressed B or pressed A with the second menu item selected
	ds 1

wDungeonWarpDataEntrySize:: ; d130
; the size is always 6, so they didn't need a variable in RAM for this

wWhichPewterGuy:: ; d130
; 0 = museum guy
; 1 = gym guy

wWhichPrizeWindow:: ; d130
; there are 3 windows, from 0 to 2

wGymGateTileBlock:: ; d130
; a horizontal or vertical gate block
	ds 1

wSavedSpriteScreenY:: ; d131
	ds 1

wSavedSpriteScreenX:: ; d132
	ds 1

wSavedSpriteMapY:: ; d133
	ds 1

wSavedSpriteMapX:: ; d134
	ds 1

; follower mon command FIFO
wFollowerCommandBufferSize:: ; number of pending commands in the FIFO below
	db
wFollowerCommandBuffer:: ds 16 ; FIFO of follower movement commands
wFollowerStateFlags:: ; bit 0: follower currently hidden (biking/surfing)
                      ; bit 1: fly in progress (hide until the destination map loads)
                      ; bit 2: menu/screen open (hold the image index at $ff)
	db

wWhichPrize:: ; d13a
	ds 1

wIgnoreInputCounter:: ; d13b
; counts downward each frame
; when it hits 0, bit 5 (ignore input bit) of wStatusFlags5 is reset
	ds 1

wStepCounter:: ; d13c
; counts down once every step
	ds 1

wNumberOfNoRandomBattleStepsLeft:: ; d13d
; after a battle, you have at least 3 steps before a random battle can occur
	ds 1

wPrize1:: ; d13e
	ds 1
wPrize2:: ; d13f
	ds 1
wPrize3:: ; d140
	ds 1

wPreviousMapTileset::
	ds 1

wSerialRandomNumberListBlock:: ; d142
; the first 7 bytes are the preamble

wPrize1Price:: ; d142
	ds 2

wPrize2Price:: ; d144
	ds 2

wPrize3Price:: ; d146
	ds 2

wPartyAvgLevel::
	ds 1

wLinkBattleRandomNumberList:: ; d149
; shared list of 9 random numbers, indexed by wLinkBattleRandomNumberListIndex
	ds 10

wSerialPlayerDataBlock:: ; d153
; the first 6 bytes are the preamble

wPseudoItemID:: ; d153
; When a real item is being used, this is 0.
; When a move is acting as an item, this is the ID of the item it's acting as.
; For example, out-of-battle Dig is executed using a fake Escape Rope item. In
; that case, this would be ESCAPE_ROPE.
	ds 1

wTrainerEV:: ; d154	;joenote - use this to hold the pointer for trainerAI statexp
	ds 2

wTempExpFlags:: ; d156	;joenote - use this to as a backup for how many pokemon to split exp between (fixing exp all)
	ds 1				;		-this is a base-1-indexed number (so between 1 and 6 pkmn)
						;While in active combat:
						;	bit 0 - setting this skips the text for a substitute taking damage

wEvoStoneItemID:: ; d157
	ds 1

wSavedNPCMovementDirections2Index:: ; d158
	ds 1

wPlayerName:: ; d159
	ds NAME_LENGTH


wPartyDataStart::

wPartyCount::   ds 1 ; d164
wPartySpecies:: ds PARTY_LENGTH ; d165
wPartyEnd::     ds 1 ; d16b

wPartyMons::
wPartyMon1:: party_struct wPartyMon1 ; d16c
wPartyMon2:: party_struct wPartyMon2 ; d198
wPartyMon3:: party_struct wPartyMon3 ; d1c4
wPartyMon4:: party_struct wPartyMon4 ; d1f0
wPartyMon5:: party_struct wPartyMon5 ; d21c
wPartyMon6:: party_struct wPartyMon6 ; d248

wPartyMonOT::    ds NAME_LENGTH * PARTY_LENGTH ; d274
wPartyMonNicks:: ds NAME_LENGTH * PARTY_LENGTH ; d2b6

wPartyDataEnd::


wMainDataStart::

wPokedexOwned:: ; d2f8
	flag_array NUM_POKEMON
wPokedexOwnedEnd::

wPokedexSeen:: ; d30f
	flag_array NUM_POKEMON
wPokedexSeenEnd::


wNumBagItems:: ; d326 
	ds 1
wBagItems:: ; d327
; item, quantity 62 bits
	ds BAG_ITEM_CAPACITY * 2
wBagItemsTerminator::	;holds FF when the bag becomes full
	ds 1 ; end

wPlayerMoney:: ; d364
	ds 3 ; BCD

wRivalName:: ; d367
	ds NAME_LENGTH

wOptions:: ; d372
; bit 7 = battle animation
; 0: On
; 1: Off
; bit 6 = battle style
; 0: Shift
; 1: Set
; bit 4-5 = sound setting
; 0: mono
; 1: earphone 1
; 2: earphone 2
; 3: earphone 3
; bits 0-2 = text speed (number of frames to delay after printing a letter)
; 1: Fast
; 3: Medium
; 5: Slow
	ds 1

wObtainedBadges:: ; d373
	flag_array 8
;	BIT_BOULDERBADGE ; 0
;	BIT_CASCADEBADGE ; 1
;	BIT_THUNDERBADGE ; 2
;	BIT_RAINBOWBADGE ; 3
;	BIT_SOULBADGE    ; 4
;	BIT_MARSHBADGE   ; 5
;	BIT_VOLCANOBADGE ; 6
;	BIT_EARTHBADGE   ; 7

wLetterPrintingDelayFlags:: ; d374
; bit 0: If 0, limit the delay to 1 frame. Note that this has no effect if
;        the delay has been disabled entirely through bit 1 of this variable
;        or bit 6 of wStatusFlags5.
; bit 1: If 0, no delay.
	ds 1

wPlayerID:: ; d375
	ds 2

wMapMusicSoundID:: ; d377
	ds 1

wMapMusicROMBank:: ; d378
	ds 1

wMapPalOffset:: ; d379
; offset subtracted from FadePal4 to get the background and object palettes for the current map
; normally, it is 0. it is 6 when Flash is needed, causing FadePal2 to be used instead of FadePal4
	ds 1

wCurMap:: ; d37a
	ds 1

wCurrentTileBlockMapViewPointer:: ; d37b
; pointer to the upper left corner of the current view in the tile block map
	ds 2

wYCoord:: ; d37d
; player’s position on the current map
	ds 1

wXCoord:: ; d37e
	ds 1

wYBlockCoord:: ; d37f
; player's y position (by block)
	ds 1

wXBlockCoord:: ; d380
	ds 1

wLastMap:: ; d381
	ds 1

wItemFinderAttributes:: ; d382	;joenote - also use this byte for improved itemfinder functions
;bit 0 - above
;bit 1 - below
;bit 2 - left
;bit 3 - right
wTempAIBattleFlags:: ; d382	;joenote - use this to track which ai pokemon have switched & shiny state
	ds 1
;bit 0: set if player mon shiny
;bit 1: 1st pkmn (position 0)
;bit 2: 2nd pkmn (position 1)
;bit 3: 3rd pkmn (position 2)
;bit 4: 4th pkmn (position 3)
;bit 5: 5th pkmn (position 4)
;bit 6: 6th pkmn (position 5)
;bit 7: set if enemy mon shiny

wCurMapTileset:: ; d383
	ds 1

wCurMapHeight:: ; d384
; blocks
	ds 1

wCurMapWidth:: ; d385
; blocks
	ds 1

wMapDataPtr:: ; d386
	ds 2

wMapTextPtr:: ; d388
	ds 2

wMapScriptPtr:: ; d38a
	ds 2

wMapConnections:: ; d38c
; connection byte
	ds 1

wMapConn1Ptr:: ; d38d
	ds 1

wNorthConnectionStripSrc:: ; d38e
	ds 2

wNorthConnectionStripDest:: ; d390
	ds 2

wNorthConnectionStripWidth:: ; d392
	ds 1

wNorthConnectedMapWidth:: ; d393
	ds 1

wNorthConnectedMapYAlignment:: ; d394
	ds 1

wNorthConnectedMapXAlignment:: ; d395
	ds 1

wNorthConnectedMapViewPointer:: ; d396
	ds 2

wMapConn2Ptr:: ; d398
	ds 1

wSouthConnectionStripSrc:: ; d399
	ds 2

wSouthConnectionStripDest:: ; d39b:
	ds 2

wSouthConnectionStripWidth:: ; d39d
	ds 1

wSouthConnectedMapWidth:: ; d39e
	ds 1

wSouthConnectedMapYAlignment:: ; d39f
	ds 1

wSouthConnectedMapXAlignment:: ; d3a0
	ds 1

wSouthConnectedMapViewPointer:: ; d3a1
	ds 2

wMapConn3Ptr:: ; d3a3
	ds 1

wWestConnectionStripSrc:: ; d3a4
	ds 2

wWestConnectionStripDest:: ; d3a6
	ds 2

wWestConnectionStripHeight:: ; d3a8
	ds 1

wWestConnectedMapWidth:: ; d3a9
	ds 1

wWestConnectedMapYAlignment:: ; d3aa
	ds 1

wWestConnectedMapXAlignment:: ; d3ab
	ds 1

wWestConnectedMapViewPointer:: ; d3ac
	ds 2

wMapConn4Ptr:: ; d3ae
	ds 1

wEastConnectionStripSrc:: ; d3af
	ds 2

wEastConnectionStripDest:: ; d3b1
	ds 2

wEastConnectionStripHeight:: ; d3b3
	ds 1

wEastConnectedMapWidth:: ; d3b4
	ds 1

wEastConnectedMapYAlignment:: ; d3b5
	ds 1

wEastConnectedMapXAlignment:: ; d3b6
	ds 1

wEastConnectedMapViewPointer:: ; d3b7
	ds 2

wSpriteSet:: ; d3b9
; sprite set for the current map (11 sprite picture ID's)
	ds 11

wSpriteSetID:: ; d3c4
; sprite set ID for the current map
	ds 1

wObjectDataPointerTemp:: ; d3c5
	ds 2

wMapBackgroundTile:: ; d3c7
; the tile shown outside the boundaries of the map
	ds 1

wNumberOfWarps:: ; d3c8
; number of warps in current map
	ds 1

wWarpEntries:: ; d3c9
; current map warp entries
	ds 128

wDestinationWarpID:: ; d449
; if $ff, the player's coordinates are not updated when entering the map
	ds 1

;wGBCFullPalBuffer moved to wram bank 3 ($d500, see w2GBCFullPalBuffer)

wNumSigns:: ; d4ca
; number of signs in the current map (up to 16)
	ds 1

wSignCoords:: ; d4cb
; 2 bytes each
; Y, X
	ds 32

wSignTextIDs:: ; d4eb
	ds 16

wNumSprites:: ; d4fb
; number of sprites on the current map
	ds 1

; these two variables track the X and Y offset in blocks from the last special warp used
; they don't seem to be used for anything
wYOffsetSinceLastSpecialWarp:: ; d4fc
	ds 1
wXOffsetSinceLastSpecialWarp:: ; d4fd
	ds 1

wMapSpriteData:: ; d4fe
; two bytes per sprite (movement byte 2, text ID)
	ds 32

wMapSpriteExtraData:: ; d51e
; two bytes per sprite (trainer class/item ID, trainer set ID)
	ds 32

wCurrentMapHeight2:: ; d53e
; map height in 2x2 meta-tiles
	ds 1

wCurrentMapWidth2:: ; d53f
; map width in 2x2 meta-tiles
	ds 1

wMapViewVRAMPointer:: ; d540
; the address of the upper left corner of the visible portion of the BG tile map in VRAM
	ds 2

; In the comments for the player direction variables below, "moving" refers to
; both walking and changing facing direction without taking a step.

wPlayerMovingDirection:: ; d542
; if the player is moving, the current direction
; if the player is not moving, zero
; map scripts write to this in order to change the player's facing direction
	ds 1

wPlayerLastStopDirection:: ; d543
; the direction in which the player was moving before the player last stopped
	ds 1

wPlayerDirection:: ; d544
; if the player is moving, the current direction
; if the player is not moving, the last the direction in which the player moved
	ds 1

wTilesetBank:: ; d545
	ds 1

wTilesetBlocksPtr:: ; d546
; maps blocks (4x4 tiles) to tiles
	ds 2

wTilesetGfxPtr:: ; d548
	ds 2

wTilesetCollisionPtr:: ; d54a
; list of all walkable tiles
	ds 2

wTilesetTalkingOverTiles:: ; d54c
	ds 3

wGrassTile:: ; d54f
	ds 1

wNumBoxItems:: ; d550
	ds 1
wBoxItems:: ; d551
; item, quantity
	ds PC_ITEM_CAPACITY * 2
	ds 1 ; end

wCurrentBoxNum:: ; d5b6
; bits 0-6: box number
; bit 7: whether the player has changed boxes before
	ds 2

wNumHoFTeams:: ; d5b8
; number of HOF teams
	ds 1

;this gets zeroed out when entering a map
;stays preserved if exiting a battle
;bit 7 is set if coming out of a battle
wTempBattleFlag:: ; d5b9	;joenote - use for the random npc win streak 
	ds 1

wPlayerCoins:: ; d5ba
	ds 2 ; BCD

wMissableObjectFlags:: ; d5bc
; bit array of missable objects. set = removed
; 24 bytes = 192 missable object slots (indexes $00-$BF)
	ds 24
wMissableObjectFlagsEnd::

; item ball flags, indexed by item ball index ($00-$7F). set = picked up
wItemBallFlags::
	ds 16

wd5cd:: ds 1 ; temp copy of c1x2 (sprite facing/anim)

wMissableObjectList:: ; d5e5
; each entry consists of 2 bytes
; * the sprite ID (depending on the current map)
; * the missable object index (global, used for wMissableObjectFlags)
; terminated with $FF
	ds 17 * 2

wGameProgressFlags:: ; d607
; $c8 bytes
	ds 0

wOaksLabCurScript:: ; d607
	ds 1
wPalletTownCurScript:: ; d608
	ds 1
wLighthouseCurScript:: ; d609
	ds 1
wBluesHouseCurScript:: ; d60a
	ds 1
wViridianCityCurScript:: ; d60b
	ds 1
wPewterCityCurScript:: ; d60c
	ds 1
wRoute3CurScript:: ; d60d
	ds 1
wRoute4CurScript:: ; d60e
	ds 1
wRoute10SouthCurScript::
	ds 1
wViridianGymCurScript:: ; d610
	ds 1
wPewterGymCurScript:: ; d611
	ds 1
wCeruleanGymCurScript:: ; d612
	ds 1
wVermilionGymCurScript:: ; d613
	ds 1
wCeladonGymCurScript:: ; d614
	ds 1
wRoute6CurScript:: ; d615
	ds 1
wRoute8CurScript:: ; d616
	ds 1
wRoute24CurScript:: ; d617
	ds 1
wRoute25CurScript:: ; d618
	ds 1
wRoute9CurScript:: ; d619
	ds 1
wRoute10CurScript:: ; d61a
	ds 1
wMtMoon1FCurScript:: ; d61b
	ds 1
wMtMoonB1FCurScript:: ; d61c
	ds 1
wSSAnne8CurScript:: ; d61d
	ds 1
wSSAnne9CurScript:: ; d61e
	ds 1
wRoute22CurScript:: ; d61f
	ds 1
wMtMoonB2FCurScript::
	ds 1
wRedsHouse2CurScript:: ; d621
	ds 1
wViridianMarketCurScript:: ; d622
	ds 1
wRoute22GateCurScript:: ; d623
	ds 1
wCeruleanCityCurScript:: ; d624
	ds 1
wSSAnne5CurScript:: ; d625
	ds 1
wViridianForestCurScript:: ; d626
	ds 1
wMuseum1fCurScript:: ; d627
	ds 1
wRoute13CurScript:: ; d628
	ds 1
wRoute14CurScript:: ; d629
	ds 1
wRoute17CurScript:: ; d62a
	ds 1
wRoute19CurScript:: ; d62b
	ds 1
wRoute21CurScript:: ; d62c
	ds 1
wSafariZoneEntranceCurScript:: ; d62d
	ds 1
wRockTunnel2CurScript:: ; d62e
	ds 1
wRockTunnel1CurScript:: ; d62f
	ds 1
wForgottenTownCurScript::
	ds 1
wRoute11CurScript:: ; d631
	ds 1
wRoute12CurScript:: ; d632
	ds 1
wRoute15CurScript:: ; d633
	ds 1
wRoute16CurScript:: ; d634
	ds 1
wRoute18CurScript:: ; d635
	ds 1
wRoute20CurScript:: ; d636
	ds 1
wSSAnne10CurScript:: ; d637
	ds 1
wVermilionCityCurScript:: ; d638
	ds 1
wPokemonTower2CurScript:: ; d639
	ds 1
wPokemonTower3CurScript:: ; d63a
	ds 1
wPokemonTower4CurScript:: ; d63b
	ds 1
wPokemonTower5CurScript:: ; d63c
	ds 1
wPokemonTower6CurScript:: ; d63d
	ds 1
wPokemonTower7CurScript:: ; d63e
	ds 1
wRocketHideout1CurScript:: ; d63f
	ds 1
wRocketHideout2CurScript:: ; d640
	ds 1
wRocketHideout3CurScript:: ; d641
	ds 1
wRocketHideout4CurScript:: ; d642
	ds 2
wRoute6GateCurScript:: ; d644
	ds 1
wRoute8GateCurScript:: ; d645
	ds 2
wCinnabarIslandCurScript:: ; d647
	ds 1
wMansion1CurScript:: ; d648
	ds 2
wMansion2FCurScript:: ; d64a
	ds 1
wMansion3FCurScript:: ; d64b
	ds 1
wCinnabarMansionB1FCurScript:: ; d64c
	ds 1
wVictoryRoad2CurScript:: ; d64d
	ds 1
wVictoryRoad3CurScript:: ; d64e
	ds 2
wFightingDojoCurScript:: ; d650
	ds 1
wSilphCo2CurScript:: ; d651
	ds 1
wSilphCo3CurScript:: ; d652
	ds 1
wSilphCo4CurScript:: ; d653
	ds 1
wSilphCo5CurScript:: ; d654
	ds 1
wSilphCo6CurScript:: ; d655
	ds 1
wSilphCo7CurScript:: ; d656
	ds 1
wSilphCo8CurScript:: ; d657
	ds 1
wSilphCo9CurScript:: ; d658
	ds 1
wHallOfFameRoomCurScript:: ; d659
	ds 1
wRivalCurScript:: ; d65a
	ds 1
wLoreleiCurScript:: ; d65b
	ds 1
wBrunoCurScript:: ; d65c
	ds 1
wAgathaCurScript:: ; d65d
	ds 1
wUnknownDungeon3CurScript:: ; d65e
	ds 1
wVictoryRoad1CurScript:: ; d65f
	ds 1
wLanceCurScript:: ; d660
	ds 1
wSilphCo10CurScript:: ; d661
	ds 1
wSilphCo11CurScript:: ; d662
	ds 1
wFuchsiaPokecenterCurScript::
	ds 1
wFuchsiaGymCurScript:: ; d664
	ds 1
wSaffronGymCurScript:: ; d665
	ds 1
wCinnabarGymCurScript:: ; d666
	ds 1
wCeladonGameCornerCurScript:: ; d667
	ds 1
wRoute16GateCurScript:: ; d668
	ds 1
wBillsHouseCurScript:: ; d669
	ds 1
wRoute5GateCurScript:: ; d66a
	ds 1
wPowerPlantCurScript:: ; d66b
wPowerPlant1FCurScript::
; overload
	ds 0
wRoute7GateCurScript:: ; d66b
; overload
	ds 1
wBillsGardenCurScript:: ; d66c
	ds 1
wSSAnne2CurScript:: ; d66d
	ds 1
wSeafoamIslands4CurScript:: ; d66e
	ds 1
wRoute23CurScript:: ; d66f
	ds 1
wSeafoamIslands5CurScript:: ; d670
	ds 1
wRoute18GateCurScript:: ; d671
	ds 1
wVolcano1FCurScript:: ; d672
wVolcanoB1FCurScript:: ; d672
wVolcanoB2FCurScript:: ; d672
	ds 1
wTempFieldMoveSlots::	;joenote - for field move slot
	ds 6
wBagBackupSpace::	;joenote - added to expand the bag space (62 bytes long)
wBagNumBackup::
	ds 1
wBagItemsBackup::
	ds BAG_ITEM_CAPACITY * 2
wBagItemsBackupTerminator::
	ds 1
wBagBackupSpaceEnd::
wGameProgressFlagsEnd::


wGBCBasePalPointers:: 
	ds NUM_ACTIVE_PALS * 2 ; 8 bytes
wGBCPal:: 
	ds PAL_SIZE ; 8 bytes
wLastBGP:: 
	ds 1
wLastOBP0:: 
	ds 1
wLastOBP1:: 
	ds 1 
wBGPPalsBuffer:: 
	ds NUM_ACTIVE_PALS * PAL_SIZE ;32 bytes

wUpdateGBCPal_Index::
	ds 1

;;; PureRGBnote: ADDED: new properties in this previously empty space
; bit 0 = set to 1 when we should mark a move as seen in the movedex flags on showing its animation, 0 otherwise
; bit 1 = set if we ran from battle
; bit 2 = the learn-move menu visited the movedex: the player back pic needs a reload
; bit 3-7 = unused
wBattleFunctionalFlags:: db

;;;;; PureRGBnote: CHANGED: this property is also used in the pokedex for some flags.
;;;;; bit 0 -> How we're displaying pokedex data. 0 = internal (from the pokedex), 1 = external (from dialog)
;;;;; bit 1 -> Which sprite is currently displayed on a pokedex data page. 0 = front sprite, 1 = back sprite 
;;;;; bit 2 -> used to indicate whether we're in the pokedex data page or not
;;;;; bit 3 -> shiny palette shown on the pokedex data page (toggled with START ; shared with the town map area flags, reset on data page entry)
wPokedexDataFlags::
;;;;; PureRGBnote: CHANGED: this property is also used in the "AREA" option in the pokedex for indicating which states are available for a pokemon
;;;;; bit 0 -> pokemon has old rod locations
;;;;; bit 1 -> pokemon has good rod locations in fresh water areas
;;;;; bit 2 -> pokemon has good rod locations in salt water areas
;;;;; bit 3 -> pokemon has super rod locations
;;;;; bit 4 -> pokemon has grass / cave / building locations
;;;;; bit 5 -> pokemon has surfing locations
wTownMapAreaTypeFlags:: db

wObtainedHiddenItemsFlags::
	ds 14

wObtainedHiddenCoinsFlags::
	ds 2

wWalkBikeSurfState:: ; d6fd
; $00 = walking
; $01 = biking
; $02 = surfing
	ds 1

wSum:: ; a temp store for 16 bit values created by addition, used with PrintNumber to display the sum on screen
	ds 2

UNION

ds 22 ; 22 of the 42 bytes of space are alotted to movedex seen flags

NEXTU

wMovedexSeen:: flag_array NUM_ATTACKS + 1 ; PureRGBnote: ADDED: flags for the movedex, uses all 22 bytes
wMovedexSeenEnd::

ENDU

wTownVisitedFlag:: ; d716
	flag_array 13

wSafariSteps:: ; d718
; starts at 502
	ds 2

wFossilItem:: ; d71a
; item given to cinnabar lab
	ds 1

wFossilMon:: ; d71b
; mon that will result from the item
	ds 1
wFossilMonDVs::	;d71c (2 bytes)	;joenote - added to store some values
	ds 2

wEnemyMonOrTrainerClass:: ; d71e
; trainer classes start at OPP_ID_OFFSET
	ds 1

wPlayerJumpingYScreenCoordsIndex:: ; d71f
	ds 1

wRivalStarter:: ; d720
	ds 1

wStatsToDisplay::
	;0 = regular
	;1 = IV
	;2 = EV
	ds 1

wPlayerStarter:: ; d722
	ds 1

wBoulderSpriteIndex:: ; d723
; sprite index of the boulder the player is trying to push
	ds 1

wLastBlackoutMap:: ; d724
	ds 1

wDestinationMap:: ; d725
; destination map (for certain types of special warps, not ordinary walking)
	ds 1

wTempCombatStats:: ; d726	;joenote - used as a backup address for a stat being raised/lowered via stat mods
	;0 = none
	;1 = attack
	;2 = defense
	;3 = speed
	;4 = special
	;5 = accuracy
	;6 = evasion
	ds 1

wTileInFrontOfBoulderAndBoulderCollisionResult:: ; d727
; used to store the tile in front of the boulder when trying to push a boulder
; also used to store the result of the collision check ($ff for a collision and $00 for no collision)
	ds 1

wDungeonWarpDestinationMap:: ; d728
; destination map for dungeon warps
	ds 1

wWhichDungeonWarp:: ; d729
; which dungeon warp within the source map was used
	ds 1

wDamageIntention:: ; d72a	;joenote - used as a backup address for the wDamage value (2 bytes)
	ds 1
wSpinnerTileFrameCount::	;d72b	;joenote - used as a counter for the spinner tiles out of battle
	ds 1							

wGraphicOptions:: ; d72c	;joenote - use to set various wram flags
	ds 1
	;bit 0 - player is female trainer if set (reserved for female trainer tagged code)
	;bit 1 - follower mon displayed
	;bit 2 - override bit 0 for specific bank switching instances (usually reserved for female trainer tagged code)
	;bit 3 - 
	;bit 4 - 60fps option flag
	;bit 5 - gammma toggle
	;bit 6 - 
	;bit 7 - enhanced GBC colors toggle
;;;;;;;;;;;;;;joenote - use these unused locations for debugging and parsing DV scores or holding temp values
wTempIVFlags:: 
wItemIconSavedTiles:: ; d72d
; 2 background tiles under the bottom row of the item icon
	ds 4
wUnusedD726::
wItemIconState:: ; d731
; item icon state for the inventory list menus
; 0 = icons inactive
; $FF = active with nothing drawn
; $01-$FA = item ID of the drawn icon
	ds 1

wGameplayOptions::
	ds 1
	;bit 0 - levelcap mode activated
	;bit 1 - Gets set when forfeiting a battle
	;bit 2 - level scaling
	;bit 3 - hardmode
	;bit 4 - new game +
	;bit 5 - nuzlocke mode activated
	;bit 6 - 
	;bit 7 - 
;;;;;;;;;;;;;;
wStatusFlags1:: ; d733
; bit 0: using Strength outside of battle
; bit 1: set by IsSurfingAllowed when surfing's allowed, but the caller resets it after checking the result
; bit 3: received Old Rod
; bit 4: received Good Rod
; bit 5: received Super Rod
; bit 6: gave one of the Saffron guards a drink
; bit 7: set by ItemUseCardKey, which is leftover code from a previous implementation of the Card Key
			;joenote - repurposed for exp all message now
	ds 1
wLowHealthTonePairs::	;d734			;joenote - in battle, used as a counter for low hp alarm tone pairs
	ds 1								; bit 7 gets set if tones are actively being played

wBeatSpecial4Flags:: ; d735
; redundant because it matches wObtainedBadges
; used to determine whether to show name on statue and in two NPC text scripts
;joenote - now repurposed to track post-game special battles
	;bit 0 - prof. oak
	;bit 1 - mr. fuji
	;bit 2 - silph chief
	;bit 3 - joelle
	ds 1

wBeatGymLeadersRematch:: ; d736
	ds 1

wStatusFlags2:: ; d737
; bit 0: if not set, the 3 minimum steps between random battles have passed
; bit 1: prevent audio fade out
; bit 7: set when FLASH is used from the party menu or SELECT, consumed by the map script light-up animation
	ds 1

wStatusFlags3:: ; d738
; This variable is used for temporary flags and as the destination map when
; warping to the Trade Center or Colosseum.
; bit 0: sprite facing directions have been initialised in the Trade Center
; bit 3: do scripted warp (used to warp back to Lavender Town from the top of the pokemon tower)
; bit 4: on a dungeon warp
; bit 5: don't make NPCs face the player when spoken to
; Bits 6 and 7 are set by scripts when starting major battles in the storyline,
; but they do not appear to affect anything. Bit 6 is reset after all battles
; and bit 7 is reset after trainer battles (but it's only set before trainer
; battles anyway).
	ds 1

wStatusFlags4:: ; d739
; bit 0: the player has received Lapras in the Silph Co. building
; bit 1: set in various places, but doesn't appear to have an effect
; bit 2: the player has healed pokemon at a pokemon center at least once
; bit 3: the player has a received a pokemon from Prof. Oak
; bit 4: disable battles
; bit 5: set when a battle ends and when the player blacks out in the overworld due to poison
; bit 6: using the link feature
; bit 7: set if scripted NPC movement has been initialised
	ds 1

wStatusFlags5:: ; d73a
; bit 0: NPC sprite being moved by script
; bit 2: Input is being ignored for half a second
; bit 5: ignore joypad input
; bit 6: print text with no delay between each letter
; bit 7: set if joypad states are being simulated in the overworld or an NPC's movement is being scripted
	ds 1

wStatusFlags6:: ; d73b
; bit 0: play time being counted
; bit 1: remnant of debug mode; only set by the debug build.
; if it is set:
; 1. skips most of Prof. Oak's speech, and uses NINTEN as the player's name and SONY as the rival's name
; 2. does not have the player start in floor two of the player's house (instead sending them to [wLastMap])
; 3. allows wild battles to be avoided by holding down B
; furthermore, in the debug build:
; 4. allows trainers to be avoided by holding down B
; 5. skips Safari Zone step counter by holding down B
; 6. skips the NPC who blocks Route 3 before beating Brock by holding down B
; 7. skips Cerulean City rival battle by holding down B
; 8. skips Pokémon Tower rival battle by holding down B
; bit 2: the target warp is a fly warp (bit 3 set or blacked out) or a dungeon warp (bit 4 set)
; bit 3: used warp pad, escape rope, dig, teleport, or fly, so the target warp is a "fly warp"
; bit 4: jumped into hole (Pokemon Mansion, Seafoam Islands, Victory Road) or went down waterfall (Seafoam Islands), so the target warp is a "dungeon warp"
; bit 5: currently being forced to ride bike (cycling road)
; bit 6: map destination is [wLastBlackoutMap] (usually the last used pokemon center, but could be the player's house)
	ds 1

wStatusFlags7:: ; d73c
; bit 0: running a test battle
; bit 1: prevent music from changing when entering new map
; bit 2: skip the joypad check in CheckWarpsNoCollision (used for the forced warp down the waterfall in the Seafoam Islands)
; bit 3: trainer wants to battle
; bit 4: use variable [wCurMapScript] instead of the provided index for next frame's map script (used to start battle when talking to trainers)
; bit 5: joenote - set if final battle against rival
; bit 6: joenote - gets set if this is a pkmn tower ghost battle
;					- also used to force a pokemon to learn skipped moves upon evolving as if in a battle
;					- and makes object sprites update when choosing a move to forget
; bit 7: used fly out of battle
	ds 1

wBeatLorelei:: ; d73d
; bit 1: set when you beat Lorelei and reset in Indigo Plateau lobby
; the game uses this to tell when Elite 4 events need to be reset
	ds 2

wMovementFlags:: ; d73f
; bit 0: check if the player is standing on a door and make him walk down a step if so
; bit 1: the player is currently stepping down from a door
; bit 2: standing on a warp
; bit 6: jumping down a ledge / fishing animation
; bit 7: player sprite spinning due to spin tiles (Rocket hideout / Viridian Gym)
	ds 1

wCompletedInGameTradeFlags:: ; d740
	ds 2

wWarpedFromWhichWarp:: ; d742
	ds 1

wWarpedFromWhichMap:: ; d743
	ds 1

wCardKeyDoorY:: ; d744
	ds 1

wCardKeyDoorX:: ; d745
	ds 1

wFirstLockTrashCanIndex:: ; d746
	ds 1

wSecondLockTrashCanIndex:: ; d747
	ds 1

wEventFlags:: ; d748
	ds 320

wLinkEnemyTrainerName:: ; d888
; linked game's trainer name

wGrassRate:: ; d888
	ds 1

wGrassMons:: ; d889
	;ds 20

	ds 11
; Overload wGrassMons
wSerialEnemyDataBlock:: ; d894
	ds 9

wEnemyPartyCount:: ds 1     ; d89d	;value of 1 to 6
wEnemyPartyMons::  ds PARTY_LENGTH + 1 ; d89e

; Overload enemy party data
UNION

wWaterRate:: db ; d8a5
wWaterMons:: db ; d8a6

NEXTU

wEnemyMons:: ; d8a5
wEnemyMon1:: party_struct wEnemyMon1
wEnemyMon2:: party_struct wEnemyMon2
wEnemyMon3:: party_struct wEnemyMon3
wEnemyMon4:: party_struct wEnemyMon4
wEnemyMon5:: party_struct wEnemyMon5
wEnemyMon6:: party_struct wEnemyMon6

wEnemyMonOT::    ds NAME_LENGTH * PARTY_LENGTH ; d9ad
wEnemyMonNicks:: ds NAME_LENGTH * PARTY_LENGTH ; d9ef

ENDU


wTrainerHeaderPtr:: ; da31
	ds 2

wOpponentAfterWrongAnswer:: ; da33
; the trainer the player must face after getting a wrong answer in the Cinnabar
; gym quiz

wUnusedDA38:: ; da33
	ds 1

wCurMapScript:: ; da34
; index of current map script, mostly used as index for function pointer array
; mostly copied from map-specific map script pointer and written back later
	ds 1

wRomHackVersion:: ;da35
;joenote - starting with version 1.24, each major update increments this by 1
	ds 1

wRandomizerSeed:: 	;da36
;joenote - generate a random seed for fisher-yates randomizer functions
	ds 1

; Pikachu's Beach high score (little-endian BCD)
; moved out of the wTileMap union (it was getting clobbered by the screen
; buffers) into this saved Main Data block, so it persists through saves
wSurfingMinigameHiScore::
	ds 2

wPlayTimeHours:: ; da39
	ds 1
wPlayTimeMaxed:: ; da3a
	ds 1
wPlayTimeMinutes:: ; da3b
	ds 1
wPlayTimeSeconds:: ; da3c
	ds 1
wPlayTimeFrames:: ; da3d
	ds 1

wSafariZoneGameOver:: ; da3e
	ds 1

wNumSafariBalls:: ; da3f
	ds 1


wDayCareInUse:: ; da40
; 0 if no pokemon is in the daycare
; 1 if pokemon is in the daycare
	ds 1

wDayCareMonName:: ds NAME_LENGTH ; da41
wDayCareMonOT::   ds NAME_LENGTH ; da4c

wDayCareMon:: box_struct wDayCareMon ; da57

wMainDataEnd::


wBoxDataStart::

wNumInBox::  ds 1 ; da78
wBoxSpecies:: ds MONS_PER_BOX + 1

wBoxMons::
wBoxMon1:: box_struct wBoxMon1 ; da8e
wBoxMon2:: ds box_struct_length * (MONS_PER_BOX + -1) ; daaf

wBoxMonOT::    ds NAME_LENGTH * MONS_PER_BOX ; dd22
wBoxMonNicks:: ds NAME_LENGTH * MONS_PER_BOX ; ddfe
wBoxMonNicksEnd:: ; deda

wBoxDataEnd::

;joenote - exp bar wram values
wEXPBarPixelLength::  ds 1
wEXPBarBaseEXP::      ds 3
wEXPBarCurEXP::       ds 3
wEXPBarNeededEXP::    ds 3
wEXPBarKeepFullFlag:: ds 1

wdeed::
ds 1

wTownMapAreaState:: ; dee6
; the wild mon area state currently displayed on the town map
; 0 = land (grass/caves), 1 = water (surfing), 2 = old rod,
; 3 = good rod, 4 = super rod
	ds 1

wMonAreaTypeFlags:: ; dee7
; used by the pokedex area function to indicate
; which kinds of locations are available for a pokemon
; bit 0: the mon has land (grass/cave) locations
; bit 1: the mon has water (surfing) locations
; bit 2: the mon has old rod locations
; bit 3: the mon has good rod locations
; bit 4: the mon has super rod locations
	ds 1
 
;adding GB_PRINTER
;GB Printer settings - placed after the last mapped label (deef) so nothing
;moves, and outside any save block
wPrinterSettings:: ; dee8
; bits 0-6: how dark to make the prints
	ds 1
wPrinterConnectionOpen:: ; dee9
; bit 0: a printer transmission is in progress
	ds 1
wPrinterOpcode:: ; deea
; current serial operation, 0 = idle
	ds 1
wPrinterDisplayOnly:: ; deeb
; set while the print screen should only be displayed on screen instead of
; being transmitted to the GB Printer (NON at the print confirmation prompt)
	ds 1
wPrinterPokedexMode:: ; deec
; set while the pokedex is opened from the printer menu: the side menu
; shows the printer options (print the selected pokedex entry) instead
; of the normal ones, and SELECT/START are disabled
	ds 1

; saved copy of the RNG seed (4 bytes), written once at boot by Init
; and read by RNG_Correction at the main menu. kept outside the saved
; MainData block on purpose: never written to SRAM
wSavedRngSeed:: ; deed
	ds 4

; per-map list of item balls: (sprite ID, item ball index) pairs, $FF-terminated
; rebuilt on every map load, not saved. max 6 balls per map
wItemBallList::
	ds 7 * 2

wMusicPlayerTrack:: ; deec
; last track selected in the music player menu, so reopening the menu
; stays on the content displayed when it was last quit. not saved
	ds 1
wMusicPlayerOverrideEnabled:: ; deed
; 0 = world music override disabled, 1 = world map music (interior/exterior/
; surf/bike) is replaced by wMusicPlayerOverrideSong. not saved
	ds 1
wMusicPlayerOverrideSong:: ; deee
; music id forced on world maps while wMusicPlayerOverrideEnabled is 1. not saved
	ds 1

wTrappingDamagePlayer:: ; deef
; damage of the player's last landed trapping hit (Wrap, Bind, Fire Spin, Clamp).
; wDamage is shared and gets overwritten while the trapped target acts,
; so this value is reloaded into wDamage on each continuation turn. not saved
	ds 2
wTrappingDamageEnemy:: ; def1
; damage of the enemy's last landed trapping hit. not saved
	ds 2

SECTION "Follower Idle", WRAM0[$df00]
wFollowerIdleScratch:: ; df00
	ds 3 ; idle look-around: line accumulator + last rLY sample + rest period count

SECTION "Stack", WRAM0[$df03]
	ds $fc
wStack:: ; dfff


INCLUDE "sram.asm"
