DisplayExtraOptionMenu:
	xor a
	ld [wCurrentMenuItem], a
	ld [wLastMenuItem], a
	ld a, 1 ;cursor Y coordinate
	ld [wTopMenuItemY], a
	ld a, 1 ;cursor X coordinate
	ld [wTopMenuItemX], a

	ld a, BIT_TEXT_NO_DELAY
	ld [wLetterPrintingDelayFlags], a	;no delay
	ld a, $01
	ld [H_AUTOBGTRANSFERENABLED], a ; enable auto background transfer

.skipInit
;draw text box border for lite options
	coord hl, 0, 0
	ld b, 5
	ld c, 18
	call TextBoxBorder
;draw text box border for master options
	coord hl, 0, 7
	ld b, 6
	ld c, 18
	call TextBoxBorder

	call PlaceExtraOptionStrings
	
	call PlaceSoundSetting	;joenote - display the sound setting
	call Show60FPSSetting	;60fps - display current setting
	call ShowLaglessTextSetting	;joenote - display marker for lagless text or not
	call ShowGammaSetting
	call ShowEnhancedGBCSetting
	
	call ShowLevelCapSetting
	call ShowHardModeSetting	;joenote - display marker for hard mode or not
	call ShowNuzlocke
	call ShowRandomTrainers
	call ShowRandomWild
	call ShowAltStarters

	call Delay3
.loop
	call PlaceMenuCursor

.getJoypadStateLoop
	call JoypadLowSensitivity
	ld a, [hJoy5]
	ld b, a
	bit BIT_B_BUTTON, b ; B button pressed?
	jp nz, .exitMenu
	bit BIT_START, b ; Start button pressed?
	jp nz, .checkForStart
	bit BIT_SELECT, b ; Select button pressed?
	jp nz, .displayOptionMenu
	bit BIT_A_BUTTON, b ; A button pressed?
	jr nz, .cursor_section
	jp .checkDirectionKeys	;jump if d-pad pressed
.cursor_section
	ld a, [wTopMenuItemY]
	cp $1 ; cursor over audio?
	jr z, .cursorAudio
	cp $2 ; cursor over FPS?
	jr z, .cursorFPS
	cp $3 ; cursor over instant text?
	jr z, .cursorInstText
	cp $4 ;cursor over gamma shader?
	jr z, .cursorGamma
	cp $5 ;cursor over enhanced gbc?
	jr z, .cursorEnhGBC
	cp $8 ; cursor over levelcap?
	jr z, .cursorLevelCap
	cp $9 ; cursor over hard mode?
	jr z, .cursorHardMode
	cp $0a ; cursor over nuzlocke?
	jr z, .cursorNuzlocke
	cp $0b ; cursor over random trainers?
	jr z, .cursorRandomTrainers
	cp $0c ; cursor over random wild?
	jr z, .cursorRandomWild
	cp $0d ; cursor over alternate starters?
	jr z, .cursorAltStarters
	jr .getJoypadStateLoop

.displayOptionMenu
	ld a, SFX_PRESS_AB
	call PlaySound
	call ClearScreen
	callba DisplayOptionMenu
	ret ; the option menu closed with B: exit the whole options chain

.cursorAudio
	call CycleSoundSetting
	jr .getJoypadStateLoop
.cursorFPS
	call Toggle60FPSSetting
	jr .getJoypadStateLoop
.cursorInstText
	call ToggleLaglessText
	jr .getJoypadStateLoop
.cursorGamma
	call ToggleGammaShader
	jr .getJoypadStateLoop
.cursorEnhGBC
	call ToggleEnhancedGBCColors
	jr .getJoypadStateLoop
.cursorLevelCap
	call ToggleLevelCapMode
	jr .getJoypadStateLoop
.cursorHardMode
	call ToggleHardMode
	jp .getJoypadStateLoop
.cursorNuzlocke
	call ToggleNuzlocke
	jp .getJoypadStateLoop
.cursorRandomTrainers
	call ToggleRandomTrainers
	jp .getJoypadStateLoop
.cursorRandomWild
	call ToggleRandomWild
	jp .getJoypadStateLoop
.cursorAltStarters
	call ToggleAltStarters
	jp .getJoypadStateLoop

.checkDirectionKeys
	ld a, [wTopMenuItemY]
	bit BIT_D_DOWN, b ; Down pressed?
	jr nz, .downPressed
	bit BIT_D_UP, b ; Up pressed?
	jr nz, .upPressed
	bit BIT_D_LEFT, b ; Left pressed?
	jp nz, .cursor_section
	bit BIT_D_RIGHT, b ; Right pressed?
	jp nz, .cursor_section
	jp .getJoypadStateLoop
.downPressed
	cp 5
	ld b, 3
	jr z, .updateMenuVariables
	cp 13
	ld b, -12
	jr z, .updateMenuVariables
	;else
	ld b, 1
	jr .updateMenuVariables
.upPressed
	cp 1
	ld b, 12
	jr z, .updateMenuVariables
	cp 8
	ld b, -3
	jr z, .updateMenuVariables
	;else
	ld b, -1
.updateMenuVariables
	add b
	ld [wTopMenuItemY], a
	ld a, 1
	ld [wTopMenuItemX], a
	call PlaceExtraOptionStrings
	jp .loop

.exitMenu
	ld a, SFX_PRESS_AB
	call PlaySound
	call ClearScreen
	ret

.checkForStart
	ld a, [wTopMenuItemY]
	cp $1 ; cursor over audio?
	jr z, .displayAudioInfo
	cp $2 ; cursor over FPS?
	jr z, .displayFPSInfo
	cp $3 ; cursor over instant text?
	jr z, .displayInstantTextInfo
	cp $4 ;cursor over gamma shader?
	jr z, .displayGammaInfo
	cp $5 ;cursor over enhanced gbc?
    jr z, .displayEnhancedGBCInfo
	cp $8 ; cursor over levelcap?
	jr z, .displayLevelCapInfo
	cp $9 ; cursor over hard mode?
	jr z, .displayHardModeInfo
	cp $0a ; cursor over nuzlocke?
	jr z, .displayNuzlockeInfo
	cp $0b ; cursor over random trainers?
	jr z, .displayRandomTrainersInfo
	cp $0c ; cursor over random wild?
	jr z, .displayRandomWildInfo
	cp $0d ; cursor over alternate starters?
	jr z, .displayAltStartersInfo
	jp .getJoypadStateLoop
.displayAudioInfo
	ld hl, DisplayAudioInfoText
	jr .endScript
.displayFPSInfo
	ld hl, DisplayFPSInfoText
	jr .endScript
.displayInstantTextInfo
	ld hl, DisplayInstantTextText
	jr .endScript
.displayGammaInfo
	ld hl, DisplayGammaInfoText
	jr .endScript
.displayEnhancedGBCInfo
	ld hl, DisplayEnhancedGBCInfoText
	jr .endScript
.displayLevelCapInfo
	ld hl, DisplayLevelCapInfoText
	jr .endScript
.displayHardModeInfo
	ld hl, DisplayHardModeInfoText
	jr .endScript
.displayNuzlockeInfo
	ld hl, DisplayNuzlockeInfoText
	jr .endScript
.displayRandomTrainersInfo
	ld hl, DisplayRandomTrainersInfoText
	jr .endScript
.displayAltStartersInfo
	ld hl, DisplayAltStartersInfoText
	jr .endScript
.displayRandomWildInfo
	ld hl, DisplayRandomWildInfoText
; fallthrough
.endScript
	call PrintText
	call ClearScreen
	jp DisplayExtraOptionMenu.skipInit

DisplayAudioInfoText:
	TX_FAR _DisplayAudioInfoText
	db "@"
DisplayFPSInfoText:
	TX_FAR _DisplayFPSInfoText
	db "@"
DisplayInstantTextText:
	TX_FAR _DisplayInstantTextText
	db "@"
DisplayGammaInfoText:
	TX_FAR _DisplayGammaInfoText
	db "@"
DisplayEnhancedGBCInfoText:
	TX_FAR _DisplayEnhancedGBCInfoText
	db "@"
DisplayLevelCapInfoText:
	TX_FAR _DisplayLevelCapInfoText
	db "@"
DisplayHardModeInfoText:
	TX_FAR _DisplayHardModeInfoText
	db "@"
DisplayNuzlockeInfoText:
	TX_FAR _DisplayNuzlockeInfoText
	db "@"
DisplayRandomTrainersInfoText:
	TX_FAR _DisplayRandomTrainersInfoText
	db "@"
DisplayRandomWildInfoText:
	TX_FAR _DisplayRandomWildInfoText
	db "@"
DisplayAltStartersInfoText:
	TX_FAR _DisplayAltStartersInfoText
	db "@"

PlaceExtraOptionStrings:
;place audio text
	coord hl, 1, 1
	ld de, TextAudio
	call PlaceString
	
;place 60fps text
	coord hl, 1, 2
	ld de, TextFPS
	call PlaceString
	
;place instant text
	coord hl, 1, 3
	ld de, TextInstant
	call PlaceString

;place gamma shader text
	coord hl, 1, 4
	ld de, TextGamma
	call PlaceString

;place enhanced GBC color text
	coord hl, 1, 5
	ld de, TextEnhancedGBC
	call PlaceString

;place levelcap text
	coord hl, 1, 8
	ld de, TextLevelCap
	call PlaceString

;place hard mode text
	coord hl, 1, 9
	ld de, TextHardMode
	call PlaceString

;place nuzlocke text
	coord hl, 1, 10
	ld de, TextNuzlocke
	call PlaceString

;place random trainers text
	coord hl, 1, 11
	ld de, TextRandomTrainer
	call PlaceString

;place random wild text
	coord hl, 1, 12
	ld de, TextRandomWild
	call PlaceString

;place alternate starters text
	coord hl, 1, 13
	ld de, TextAltStarters
	call PlaceString

;place back text
	coord hl, 0, 16
	ld de, TextBack
	call PlaceString

	ret


;joenote - show the sound setting on the menu
CycleSoundSetting:	;joenote - cycle through mono, earphone 1, 2, and 3
	ld a, [wOptions]
	push bc
	ld b, a
	ld c, a
	
	ld a, (BITS_OPTIONS_SOUND_STEREO ^ $FF)
	and b
	ld b, a
	
	ld a, c
	and BITS_OPTIONS_SOUND_STEREO
	swap a
	inc a
	swap a
	and BITS_OPTIONS_SOUND_STEREO
	or b
	pop bc
	ld [wOptions], a
	;fall through
PlaceSoundSetting:
	ld hl, OptionMenuSoundText
	ld a, [wOptions]
	and BITS_OPTIONS_SOUND_STEREO
	swap a
.loop
	and a
	jr z, .done
	dec a
	inc hl
	inc hl
	jr .loop
.done
	ld e, [hl]
	inc hl
	ld d, [hl]
	coord hl, $A, $1
	call PlaceString
	ret
OptionMenuSoundText:
	dw OptionMenuMono
	dw OptionMenuEar1
	dw OptionMenuEar2
	dw OptionMenuEar3
OptionMenuMono:
	db "     Mono@"
OptionMenuEar1:
	db "Ecouteur1@"
OptionMenuEar2:
	db "Ecouteur2@"
OptionMenuEar3:
	db "Ecouteur3@"


;60fps - show the fps setting on the menu when activated
Toggle60FPSSetting:
	ld a, [wGraphicOptions]
	xor 1 << BIT_GRAPHIC_60_FPS
	ld [wGraphicOptions], a
	;fall through
Show60FPSSetting:
	ld hl, OptionMenuFPSText
	ld a, [wGraphicOptions]
	bit BIT_GRAPHIC_60_FPS, a
	jr nz, .done
	inc hl
	inc hl
.done
	ld e, [hl]
	inc hl
	ld d, [hl]
	coord hl, $11, $2
	call PlaceString
	ret
OptionMenuFPSText:
	dw OptionMenu60FPS
	dw OptionMenu30FPS
OptionMenu60FPS:
	db "60@"
OptionMenu30FPS:
	db "30@"

	
;joenote - for lagless text option
ToggleLaglessText:
	ld a, [wOptions]
	and %11111001
	xor BITS_OPTIONS_TEXT_DELAY_FAST
	ld [wOptions], a
	;fall through
ShowLaglessTextSetting:
	ld hl, OptionMenuOnOffText
	ld a, [wOptions]
	and BITS_OPTIONS_TEXT_DELAY
	jr z, .print
	inc hl
	inc hl
.print
	ld e, [hl]
	inc hl
	ld d, [hl]
	coord hl, $10, $03
	call PlaceString
	ret

;joenote - for toggling the color correction
ToggleGammaShader:
	ld a, [hGBC]
	and a
	ret z	;do nothing if on dmg or sgb
	xor %00000011
	ld [hGBC], a

	ld a, [wGraphicOptions]
	xor 1 << BIT_GRAPHIC_GAMMA
	ld [wGraphicOptions], a
	bit BIT_GRAPHIC_GAMMA, a
;GBCNote - RunDefaultPaletteCommand which messes up enhanced GBC colors
;set a flag for prevent this from happening
	ld hl, hFlagsFFFA
	set 5, [hl]
	call RunDefaultPaletteCommand
	ld hl, hFlagsFFFA
	res 5, [hl]
	;fall through
ShowGammaSetting:
	ld hl, OptionMenuOnOffText
	ld a, [hGBC]
	cp 2
	jr z, .print
	inc hl
	inc hl
.print
	ld e, [hl]
	inc hl
	ld d, [hl]
	coord hl, $10, $4
	call PlaceString
	ret


;joenote - for enhanced GBC colors option
ToggleEnhancedGBCColors:
	ld a, [hGBC]
	and a
	ret z	;do nothing if on dmg or sgb
	ld a, [wGraphicOptions]
	xor 1 << BIT_GRAPHIC_ENHANCED_GBC
	ld [wGraphicOptions], a
	call RunDefaultPaletteCommand
	;fall through
ShowEnhancedGBCSetting:
	ld hl, OptionMenuOnOffText
	ld a, [hGBC]
	and a
	jr z, .off
	ld a, [wGraphicOptions]
	bit BIT_GRAPHIC_ENHANCED_GBC, a
	jr nz, .print
.off
	inc hl
	inc hl
.print
	ld e, [hl]
	inc hl
	ld d, [hl]
	coord hl, $10, $5
	call PlaceString
	ret

;joenote - for levelcap mode option
ToggleLevelCapMode:
	ld a, [wGameplayOptions]
	xor 1 << BIT_GAMEPLAY_LEVEL_CAP
	ld [wGameplayOptions], a
	bit BIT_GAMEPLAY_LEVEL_CAP, a
	;fall through
ShowLevelCapSetting:
	ld de, OptionMenuTextOFF
	ld a, [wGameplayOptions]	;check if levelcap is active
	bit BIT_GAMEPLAY_LEVEL_CAP, a
	jr z, .print
	ld de, OptionMenuTextON
.print
	coord hl, $10, $8
	call PlaceString
	ret

;joenote - for hard mode option
ToggleHardMode:
	ld a, [wGameplayOptions]
	xor 1 << BIT_GAMEPLAY_HARDMODE
	ld [wGameplayOptions], a
	;fall through
ShowHardModeSetting:
	ld hl, OptionMenuOnOffText
	ld a, [wGameplayOptions]
	bit BIT_GAMEPLAY_HARDMODE, a
	jr nz, .print
	inc hl
	inc hl
.print
	ld e, [hl]
	inc hl
	ld d, [hl]
	coord hl, $10, $9
	call PlaceString
	ret

;joenote - show /toggle nuzlocke mode
ToggleNuzlocke:
	ld a, [wGameplayOptions]
	xor 1 << BIT_GAMEPLAY_NUZLOCKE
	ld [wGameplayOptions], a
	bit BIT_GAMEPLAY_NUZLOCKE, a
	;fall through
ShowNuzlocke:
	ld de, OptionMenuTextOFF
	ld a, [wGameplayOptions]	;check if nuzlocke is active
	bit BIT_GAMEPLAY_NUZLOCKE, a
	jr z, .print
	ld de, OptionMenuTextON
.print
	coord hl, $10, $0A
	call PlaceString
	ret

;joenote - show /toggle random trainers
ToggleRandomTrainers:
	CheckEvent EVENT_ENABLE_NORMAL_TRAINER_RANDOMIZATION
	jr nz, .setOff
	; else fallthough
.setOn
	SetEvent EVENT_ENABLE_NORMAL_TRAINER_RANDOMIZATION
	jr ShowRandomTrainers
.setOff
	ResetEvent EVENT_ENABLE_NORMAL_TRAINER_RANDOMIZATION
	;fall through
ShowRandomTrainers:
	ld de, OptionMenuTextOFF
	CheckEvent EVENT_ENABLE_NORMAL_TRAINER_RANDOMIZATION
	jr z, .print
	ld de, OptionMenuTextON
.print
	coord hl, $10, $0B
	call PlaceString
	ret

;joenote - show /toggle random wilderness
ToggleRandomWild:
	; is wild random disabled 
	CheckEvent EVENT_ENABLE_WILD_RANDOM
	jr z, .setTiers ; from off to tiers
	; else is wild random tiers disabled
	CheckEvent EVENT_ENABLE_WILD_RANDOM_TIERS
	jr nz, .setChaos ; from tiers to chaos
	; else from chaos to off
.setOff
	ResetEvent EVENT_ENABLE_WILD_RANDOM
	ResetEvent EVENT_ENABLE_WILD_RANDOM_TIERS
	jr ShowRandomWild
.setTiers
	SetEvent EVENT_ENABLE_WILD_RANDOM
	SetEvent EVENT_ENABLE_WILD_RANDOM_TIERS
	jr ShowRandomWild
.setChaos
	SetEvent EVENT_ENABLE_WILD_RANDOM
	ResetEvent EVENT_ENABLE_WILD_RANDOM_TIERS
	;fall through
ShowRandomWild:
	ld de, OptionMenuRandomWildOff
	CheckEvent EVENT_ENABLE_WILD_RANDOM
	jr z, .print
	ld de, OptionMenuRandomWillTier
	CheckEvent EVENT_ENABLE_WILD_RANDOM_TIERS
	jr nz, .print
	ld de, OptionMenuRandomWildChaos
	;fall through
.print
	coord hl, $0E, $0C
	call PlaceString
	ret

;for the alternate starters option
ToggleAltStarters:
	ld a, [wGameplayOptions]
	xor 1 << BIT_GAMEPLAY_ALT_STARTERS
	ld [wGameplayOptions], a
	bit BIT_GAMEPLAY_ALT_STARTERS, a
	;fall through
ShowAltStarters:
	ld de, OptionMenuTextOFF
	ld a, [wGameplayOptions]	;check if alternate starters are active
	bit BIT_GAMEPLAY_ALT_STARTERS, a
	jr z, .print
	ld de, OptionMenuTextON
.print
	coord hl, $10, $0D
	call PlaceString
	ret

OptionMenuRandomWildOff:
	db "  Non@"
OptionMenuRandomWillTier:
	db "Tiers@"
OptionMenuRandomWildChaos:
	db "Chaos@"

TextAudio:
	db " Audio@"
TextFPS:
	db " FPS@"
TextInstant:
	db " Texte inst.@"
TextHardMode:
	db " Mode diffi.@"
TextGamma:
	db " Gamma@"
TextEnhancedGBC:
	db " Palette comp.@"
TextBack:
	db $C6, $C7, "Retour   ",$C3,$C4,$C5,$E6," ",$C0,$C1,$C2,$ED,"@"

TextLevelCap:
	db " Niveau max@"
TextNuzlocke:
	db " Nuzlocke@"
TextRandomTrainer:
	db " Dres. aléa.@"
TextRandomWild:
	db " <PK><MN> aléa.@"
TextAltStarters:
	db " Choix <PK><MN> alt.@"

OptionMenuOnOffText:
	dw OptionMenuTextON
	dw OptionMenuTextOFF
OptionMenuTextON:
	db "Oui@"
OptionMenuTextOFF:
	db "Non@"
