; Photo album: the PHOTO_ALBUM item browses the Photo collection.
; Full width title box with the completion counter, complete list box below.
; Left side of each row: cursor, <BALL> = photo found (its event flag is
; set), "×" = still missing. A opens the full screen photo via DisplayPhoto
; (found photos only: a missing photo just shows its location hint in a
; dialog box over the album). B returns to the item flow (the bag
; loop restores the screen from wTileMapBackup2, so the exit re-saves a fresh
; map view there: the card viewer used the buffer as scratch).
; Lives in the Photo Viewer bank so DisplayPhoto and the texts are local.
; Borrows wTileMapBackup2+338 as the running list index, +339 as the found
; count and +340 as the scroll window bottom (all free between views).

PHOTO_ALBUM_X EQU 0 ; boxes start at the left screen edge
; TextBoxBorder's b/c count the interior: a box spans c+2 columns and b+2
; rows including its borders (cf. DrawStartMenu's lb bc, 10, 8)
PHOTO_ALBUM_W EQU SCREEN_WIDTH - 2 ; interior width, boxes end on col 19
PHOTO_ALBUM_ROWS EQU 13 ; visible list rows (interior of the list box)
PHOTO_ALBUM_LIST_TOP EQU 4 ; first list row (title box rows 0-2, list box
                           ; rows 3-17 attached right below it)
PHOTO_ALBUM_COUNTER_X EQU SCREEN_WIDTH - 6 ; "nn/30" ends on col 18
ASSERT PHOTO_COUNT <= PHOTO_ALBUM_MAX_CARDS, "photo album: add event flag slots"

PhotoAlbumMenu::
	callba HideFollowerForMenu
	ld a, [wListScrollOffset]
	push af
	xor a
	ld [wCurrentMenuItem], a
	ld [wListScrollOffset], a
	ld [wLastMenuItem], a
	inc a
	ldh [hJoy7], a ; joypad state update flag
	; single spaced rows (the default spacing is for the item lists)
	ldh a, [hFlags_0xFFF6]
	set 1, a
	ldh [hFlags_0xFFF6], a
.menuLoop
	xor a
	ldh [H_AUTOBGTRANSFERENABLED], a
	call ClearScreen
	call UpdateSprites
	; title box: title on the left, completion counter on the right
	coord hl, PHOTO_ALBUM_X, 0
	ld b, 1 ; one interior row
	ld c, PHOTO_ALBUM_W
	call TextBoxBorder
	coord hl, PHOTO_ALBUM_X + 1, 1
	ld de, PhotoAlbumTitleText
	call PlaceString
	; count the found photos for the "found/total" counter
	xor a
	ld [wTileMapBackup2+339], a
	ld b, PHOTO_COUNT
.countLoop
	ld a, b
	dec a
	call PhotoAlbumIsFound ; carry set = found; preserves bc
	jr nc, .notFound
	ld hl, wTileMapBackup2+339
	inc [hl]
.notFound
	dec b
	jr nz, .countLoop
	coord hl, PHOTO_ALBUM_COUNTER_X, 1
	lb bc, 1, 2 ; no LEFT_ALIGN: the 2-digit field is right-aligned, "/30" never moves
	ld de, wTileMapBackup2+339
	call PrintNumber
	ld de, PhotoAlbumCounterText ; "/" + total, follows the digits
	call PlaceString
	; complete list box for the rest of the screen
	; keep the y argument parenthesized: the coord macro splices it into
	; "wTileMap + SCREEN_WIDTH * y + x" without parens, so a bare
	; "PHOTO_ALBUM_LIST_TOP - 1" would compute 20*LIST_TOP - 1 (coord 19,3)
	coord hl, PHOTO_ALBUM_X, (PHOTO_ALBUM_LIST_TOP - 1)
	ld b, PHOTO_ALBUM_ROWS ; interior rows
	ld c, PHOTO_ALBUM_W
	call TextBoxBorder
	; list rows: [sp] = this row's marker coord, +338 = running card index,
	; +340 = one past the last index drawn: the cap below is the only live
	; stop (the offset is clamped), so the bottom border never shows a row
	ld a, [wListScrollOffset]
	ld [wTileMapBackup2+338], a
	add PHOTO_ALBUM_ROWS
	ld [wTileMapBackup2+340], a
	coord hl, PHOTO_ALBUM_X + 2, PHOTO_ALBUM_LIST_TOP
	push hl
.rowLoop
	ld a, [wTileMapBackup2+338]
	cp PHOTO_COUNT
	jr nc, .rowsDone
	; window bottom reached: stop instead of drawing past the box
	ld b, a
	inc b ; b = index + 1
	ld a, [wTileMapBackup2+340] ; one past the last index drawn
	cp b
	jr c, .rowsDone ; carry: the index is past the window bottom
	pop hl ; this row's marker coord
	ld de, SCREEN_WIDTH
	add hl, de
	push hl ; next row's marker coord
	ld a, l
	sub SCREEN_WIDTH
	ld l, a
	jr nc, .rowNoBorrow
	dec h
.rowNoBorrow
	ld b, h
	ld c, l ; marker coord; bc survives the call
	ld a, [wTileMapBackup2+338]
	call PhotoAlbumIsFound ; carry set = found; clobbers hl, de
	sbc a, a ; $FF = found, 0 = missing
	and $15 ; <BALL>($E4) = "×"($F1) xor $15
	xor $F1
	ld [bc], a ; marker
	inc bc ; name coord
	ld a, [wTileMapBackup2+338]
	add a ; card * 2
	ld e, a
	ld d, 0
	ld hl, PhotoAlbumNames
	add hl, de
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld h, b
	ld l, c
	call PlaceString
	ld hl, wTileMapBackup2+338
	inc [hl]
	jr .rowLoop
.rowsDone
	pop hl
	ld hl, wTopMenuItemY
	ld a, PHOTO_ALBUM_LIST_TOP
	ld [hli], a ; top menu item Y
	ld a, PHOTO_ALBUM_X + 1
	ld [hli], a ; top menu item X (cursor column)
	ld a, PHOTO_ALBUM_ROWS - 1
	ld [wMaxMenuItem], a
	ld a, 1
	ld [wMenuWatchMovingOutOfBounds], a ; edge up/down returns to scroll
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuWatchedKeys], a
	ld a, 1
	ldh [H_AUTOBGTRANSFERENABLED], a
	call Delay3
	; defensive: every entry path arrives with the window already open
	; (hWY = 0, the photo view keeps it like the printer menu does). After
	; a photo the screen is black/whited out (.photoShown): only install
	; the generic palettes/attributes once the window shows the album
	; again, so nothing flashes mid-redraw
	xor a
	ldh [hWY], a
	ld b, SET_PAL_GENERIC
	call RunPaletteCommand
	call GBPalNormal
	call HandleMenuInput
	bit BIT_A_BUTTON, a
	jr nz, .viewPhoto
	bit BIT_B_BUTTON, a
	jp nz, .exitAlbum
	bit BIT_D_UP, a
	jr z, .checkDown
	ld a, [wListScrollOffset]
	and a
	jp z, .menuLoop
	dec a
	ld [wListScrollOffset], a
	jp .menuLoop
.checkDown
	bit BIT_D_DOWN, a
	jp z, .menuLoop
	ld a, [wListScrollOffset]
	cp PHOTO_COUNT - PHOTO_ALBUM_ROWS ; max scroll offset
	jp z, .menuLoop
	inc a
	ld [wListScrollOffset], a
	jp .menuLoop

.viewPhoto
	ld a, [wListScrollOffset]
	ld b, a
	ld a, [wCurrentMenuItem]
	add b
	ld b, a ; b = card index

	CheckEventReuseA EVENT_COMPLETED_PHOTO_ALBUM
	jr nz, .foundPhoto

	ld a, b ; CheckEventReuseA put the event flags byte in a, not the index
	call PhotoAlbumIsFound ; a = index; carry set = found; bc preserved
	jr c, .foundPhoto
	; missing photo: no full screen view. Show the location hint in a
	; dialog box right here; the album redraws over it once the box is
	; dismissed (no fullscreen ran, so no fade/restore is needed)
	ld a, b
	add a
	ld e, a
	ld d, 0
	ld hl, PhotoAlbumTexts
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call PrintText
	jp .menuLoop
.foundPhoto
	ld d, b
	call DisplayPhoto
	ld a, [wTileMapBackup2+337] ; the viewer's own copy (b does not survive)
	add a
	ld e, a
	ld d, 0
	ld hl, PhotoAlbumCardNameTexts
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call PrintText
.photoShown
	; Hide the card and its name dialog, then redraw the album straight through
	; the text window (hWY stays 0, like the printer menu does), instead of
	; going through RestoreAfterPhoto: closing the window would expose
	; the map, and on GBC RunDefaultPaletteCommand's palette reinstall
	; (two InitGBCPalettes pumps + its own Delay3) is exactly the leftover
	; overworld flash. On GBC the card's own entry transition hides it
	; (sync its pals to the buffer, then fade all 8 BG pals to black); on
	; DMG the fade is a no-op, so the whiteout hides it instead. Nothing
	; pumps palettes until .menuLoop's SET_PAL_GENERIC + GBPalNormal,
	; which pop the colors once the album is fully drawn on screen.
	call PhotoSyncCardPalsAndFadeAllToBlack
	call GBPalWhiteOutWithDelay3
	ld a, 1
	ld [wUpdateSpritesEnabled], a ; the display froze sprite updates
	ld a, [wTileMapBackup2+336]
	ldh [hTilesetType], a ; animated tiles again: ReloadMapData at the
	                      ; album exit does not restore this
	jp .menuLoop

.exitAlbum
	xor a
	ld [wCurrentMenuItem], a
	ld [wLastMenuItem], a
	ldh [hJoy7], a
	ld [wMenuWatchedKeys], a ; stop watching only A/B
	ld [wMenuWatchMovingOutOfBounds], a ; back to normal bounds handling
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a ; set by the viewer
	ldh a, [hFlags_0xFFF6]
	res 1, a ; back to the item lists' double spacing
	ldh [hFlags_0xFFF6], a
	pop af
	ld [wListScrollOffset], a
	call GBPalWhiteOutWithDelay3
	call RunDefaultPaletteCommand
	callba ShowFollowerAfterMenu
	; we return to the bag loop, which restores the screen from
	; wTileMapBackup2 (the card viewer used it as scratch): put a fresh
	; map view back there instead of the trashed bytes
	call ReloadMapData
	call SaveScreenTilesToBuffer2
	ret

PhotoAlbumIsFound:
; a = card index. Returns carry set if the photo's event flag is unlocked.
; Clobbers a, hl, de.
; EVENT_COMPLETED_PHOTO_ALBUM short-circuits the 30 per-card flags: once
; set, every card reads as unlocked. bit [hl] by hand,
; EVENT_PHOTO_ALBUM_0 % 8 = 2, so the flags of the 30 cards span 4 bytes
; of wEventFlags: the bit index (2..31) needs its whole carry split into a
; byte offset and a bit position, hence the loop below (a single fixup only
; reached the second byte and made cards 14+ read the wrong byte with a
; zero mask: never reported as found).
	ld hl, wEventFlags + EVENT_COMPLETED_PHOTO_ALBUM / 8
	bit EVENT_COMPLETED_PHOTO_ALBUM % 8, [hl]
	jr z, .perCardFlags
	scf
	ret
.perCardFlags
	ld hl, wEventFlags + EVENT_PHOTO_ALBUM_0 / 8
	ld e, a
	ld a, EVENT_PHOTO_ALBUM_0 % 8
	add e ; bit index
.carryLoop
	cp 8
	jr c, .bitOk
	inc hl
	sub 8
	jr .carryLoop
.bitOk
	ld e, a
	ld d, 1
	ld a, e
	and a
	jr z, .maskReady
.maskLoop
	sla d
	dec e
	jr nz, .maskLoop
.maskReady
	ld a, [hl]
	and d
	ret z
	scf
	ret

PhotoAlbumTitleText:
	db "Album Photo@"

; the total part of the counter: follows the found count printed by PrintNumber
PhotoAlbumCounterText:
	db "/30@" ; the total: PHOTO_COUNT is frozen at 30

; keep in step with the cards: entry i = the card on line i of the const
; list in constants/photo.asm (the master list; reordering that list
; means reordering these three tables and the unlock events with them):
; the list name is shown in the list (PlaceString, 12 chars max) and in
; the dialog box over the found card (TX_RAM): plain labels so the name
; strings stay reachable from PhotoAlbumCardNameTexts' scope below
PhotoAlbumNames:
	dw SpearowName
	dw NidoranFName
	dw AbraName
	dw BulbasaurName
	dw RapidashName
	dw PidgeyName
	dw RattataName
	dw PikachuName
	dw FossilName
	dw CuboneName
	dw MrFujiName
	dw EeveeName
	dw GrowlitheName
	dw MagnetonName
	dw HitmonchanName
	dw HitmonleeName
	dw PorygonName
	dw SquirtleName
	dw TaurosName
	dw PikachuSurferName
	dw DratiniName
	dw MoonStoneName
	dw CharmanderName
	dw GrimerName
	dw ZapdosName
	dw MoltresName
	dw ArticunoName
	dw MewName
	dw PikachuFatName
	dw MewtwoName
ASSERT (@ - PhotoAlbumNames) / 2 == PHOTO_COUNT, "photo album: add a name"
SpearowName:
	db " 1.Piafabec@"
NidoranFName:
	db " 2.Nidoran♀@"
AbraName:
	db " 3.Abra@"
BulbasaurName:
	db " 4.Bulbizarre@"
RapidashName:
	db " 5.Galopa@"
PidgeyName:
	db " 6.Roucool@"
RattataName:
	db " 7.Rattata@"
PikachuName:
	db " 8.Pikachu@"
FossilName:
	db " 9.Fossiles@"
CuboneName:
	db "10.Osselait@"
MrFujiName:
	db "11.Mr.Fuji@"
EeveeName:
	db "12.Evoli@"
GrowlitheName:
	db "13.Caninos@"
MagnetonName:
	db "14.Magnéton@"
HitmonchanName:
	db "15.Tygnon@"
HitmonleeName:
	db "16.Kicklee@"
PorygonName:
	db "17.Porygon@"
SquirtleName:
	db "18.Carapuce@"
TaurosName:
	db "19.Tauros@"
PikachuSurferName:
	db "20.Pika Surf@"
DratiniName:
	db "21.Minidraco@"
MoonStoneName:
	db "22.Pierre Lune@"
CharmanderName:
	db "23.Salamèche@"
GrimerName:
	db "24.Tadmorv@"
ZapdosName:
	db "25.Electhor@"
MoltresName:
	db "26.Sulfura@"
ArticunoName:
	db "27.Artikodin@"
MewName:
	db "28.Mew@"
PikachuFatName:
	db "29.Pika Dodu@"
MewtwoName:
	db "30.Mewtwo@"

; text box texts shown over the card when the photo is found (TX format):
; TX_RAM prints the card's list name straight out of PhotoAlbumNames above
; (same bank: no duplicated strings)
; NOTE: never put prompt/done (or any $10+ control byte) directly after
; TX_RAM here. PlaceString stops at the *name's* own "@", so the next byte
; is read by NextTextCommand as a COMMAND: prompt ($58) is >= $10 and gets
; dispatched to TextCommand_SOUND, whose TextCommandSounds scan runs off its
; table and plays a garbage SFX (drone + endless WaitForSoundToFinish, dead
; music engine). TX_WAIT ($0D, ManualTextScroll with the press beep) is the
; correct button-wait after TX_RAM (same pattern as oaks_pc/prize_menu).
PhotoAlbumCardNameTexts:
	dw .SpearowNameText
	dw .NidoranFNameText
	dw .AbraNameText
	dw .BulbasaurNameText
	dw .RapidashNameText
	dw .PidgeyNameText
	dw .RattataNameText
	dw .PikachuNameText
	dw .FossilNameText
	dw .CuboneNameText
	dw .MrFujiNameText
	dw .EeveeNameText
	dw .GrowlitheNameText
	dw .MagnetonNameText
	dw .HitmonchanNameText
	dw .HitmonleeNameText
	dw .PorygonNameText
	dw .SquirtleNameText
	dw .TaurosNameText
	dw .PikachuSurferNameText
	dw .DratiniNameText
	dw .MoonStoneNameText
	dw .CharmanderNameText
	dw .GrimerNameText
	dw .ZapdosNameText
	dw .MoltresNameText
	dw .ArticunoNameText
	dw .MewNameText
	dw .PikachuFatNameText
	dw .MewtwoNameText
ASSERT (@ - PhotoAlbumCardNameTexts) / 2 == PHOTO_COUNT, "photo album: add a name text"
.SpearowNameText:
	TX_RAM SpearowName
	TX_WAIT
	db "@"
.NidoranFNameText:
	TX_RAM NidoranFName
	TX_WAIT
	db "@"
.AbraNameText:
	TX_RAM AbraName
	TX_WAIT
	db "@"
.BulbasaurNameText:
	TX_RAM BulbasaurName
	TX_WAIT
	db "@"
.RapidashNameText:
	TX_RAM RapidashName
	TX_WAIT
	db "@"
.PidgeyNameText:
	TX_RAM PidgeyName
	TX_WAIT
	db "@"
.RattataNameText:
	TX_RAM RattataName
	TX_WAIT
	db "@"
.PikachuNameText:
	TX_RAM PikachuName
	TX_WAIT
	db "@"
.FossilNameText:
	TX_RAM FossilName
	TX_WAIT
	db "@"
.CuboneNameText:
	TX_RAM CuboneName
	TX_WAIT
	db "@"
.MrFujiNameText:
	TX_RAM MrFujiName
	TX_WAIT
	db "@"
.EeveeNameText:
	TX_RAM EeveeName
	TX_WAIT
	db "@"
.GrowlitheNameText:
	TX_RAM GrowlitheName
	TX_WAIT
	db "@"
.MagnetonNameText:
	TX_RAM MagnetonName
	TX_WAIT
	db "@"
.HitmonchanNameText:
	TX_RAM HitmonchanName
	TX_WAIT
	db "@"
.HitmonleeNameText:
	TX_RAM HitmonleeName
	TX_WAIT
	db "@"
.PorygonNameText:
	TX_RAM PorygonName
	TX_WAIT
	db "@"
.SquirtleNameText:
	TX_RAM SquirtleName
	TX_WAIT
	db "@"
.TaurosNameText:
	TX_RAM TaurosName
	TX_WAIT
	db "@"
.PikachuSurferNameText:
	TX_RAM PikachuSurferName
	TX_WAIT
	db "@"
.DratiniNameText:
	TX_RAM DratiniName
	TX_WAIT
	db "@"
.MoonStoneNameText:
	TX_RAM MoonStoneName
	TX_WAIT
	db "@"
.CharmanderNameText:
	TX_RAM CharmanderName
	TX_WAIT
	db "@"
.GrimerNameText:
	TX_RAM GrimerName
	TX_WAIT
	db "@"
.ZapdosNameText:
	TX_RAM ZapdosName
	TX_WAIT
	db "@"
.MoltresNameText:
	TX_RAM MoltresName
	TX_WAIT
	db "@"
.ArticunoNameText:
	TX_RAM ArticunoName
	TX_WAIT
	db "@"
.MewNameText:
	TX_RAM MewName
	TX_WAIT
	db "@"
.PikachuFatNameText:
	TX_RAM PikachuFatName
	TX_WAIT
	db "@"
.MewtwoNameText:
	TX_RAM MewtwoName
	TX_WAIT
	db "@"

; location hints (TX format): shown in the text box when the photo is not
; found yet
PhotoAlbumTexts:
	dw .SpearowHint
	dw .NidoranFHint
	dw .AbraHint
	dw .BulbasaurHint
	dw .RapidashHint
	dw .PidgeyHint
	dw .RattataHint
	dw .PikachuHint
	dw .FossilHint
	dw .CuboneHint
	dw .MrFujiHint
	dw .EeveeHint
	dw .GrowlitheHint
	dw .MagnetonHint
	dw .HitmonchanHint
	dw .HitmonleeHint
	dw .PorygonHint
	dw .SquirtleHint
	dw .TaurosHint
	dw .PikachuSurferHint
	dw .DratiniHint
	dw .MoonStoneHint
	dw .CharmanderHint
	dw .GrimerHint
	dw .ZapdosHint
	dw .MoltresHint
	dw .ArticunoHint
	dw .MewHint
	dw .PikachuFatHint
	dw .MewtwoHint
ASSERT (@ - PhotoAlbumTexts) / 2 == PHOTO_COUNT, "photo album: add a hint text"
.SpearowHint:
	text "Indice a completer"
	line "pour Piafabec"
	prompt
	db "@"
.NidoranFHint:
	text "Indice a completer"
	line "pour Nidoran♀"
	prompt
	db "@"
.AbraHint:
	text "Indice a completer"
	line "pour Abra"
	prompt
	db "@"
.BulbasaurHint:
	text "Indice a completer"
	line "pour Bulbizarre"
	prompt
	db "@"
.RapidashHint:
	text "Indice a completer"
	line "pour Galopa"
	prompt
	db "@"
.PidgeyHint:
	text "Indice a completer"
	line "pour Roucool"
	prompt
	db "@"
.RattataHint:
	text "Indice a completer"
	line "pour Rattata"
	prompt
	db "@"
.PikachuHint:
	text "Indice a completer"
	line "pour Pikachu"
	prompt
	db "@"
.FossilHint:
	text "Indice a completer"
	line "pour Fossiles"
	prompt
	db "@"
.CuboneHint:
	text "Indice a completer"
	line "pour Osselait"
	prompt
	db "@"
.MrFujiHint:
	text "Indice a completer"
	line "pour Mr. Fuji"
	prompt
	db "@"
.EeveeHint:
	text "Indice a completer"
	line "pour Evoli"
	prompt
	db "@"
.GrowlitheHint:
	text "Indice a completer"
	line "pour Caninos"
	prompt
	db "@"
.MagnetonHint:
	text "Indice a completer"
	line "pour Magnéton"
	prompt
	db "@"
.HitmonchanHint:
	text "Indice a completer"
	line "pour Tygnon"
	prompt
	db "@"
.HitmonleeHint:
	text "Indice a completer"
	line "pour Kicklee"
	prompt
	db "@"
.PorygonHint:
	text "Indice a completer"
	line "pour Porygon"
	prompt
	db "@"
.SquirtleHint:
	text "Indice a completer"
	line "pour Carapuce"
	prompt
	db "@"
.TaurosHint:
	text "Indice a completer"
	line "pour Tauros"
	prompt
	db "@"
.PikachuSurferHint:
	text "Indice a completer"
	line "pour Pikachu Surf"
	prompt
	db "@"
.DratiniHint:
	text "Indice a completer"
	line "pour Minidraco"
	prompt
	db "@"
.MoonStoneHint:
	text "Indice a completer"
	line "pour Pierre Lune"
	prompt
	db "@"
.CharmanderHint:
	text "Indice a completer"
	line "pour Salamèche"
	prompt
	db "@"
.GrimerHint:
	text "Indice a completer"
	line "pour Tadmorv"
	prompt
	db "@"
.ZapdosHint:
	text "Indice a completer"
	line "pour Electhor"
	prompt
	db "@"
.MoltresHint:
	text "Indice a completer"
	line "pour Sulfura"
	prompt
	db "@"
.ArticunoHint:
	text "Indice a completer"
	line "pour Artikodin"
	prompt
	db "@"
.MewHint:
	text "Indice a completer"
	line "pour Mew"
	prompt
	db "@"
.PikachuFatHint:
	text "Indice a completer"
	line "pour Pika dodu"
	prompt
	db "@"
.MewtwoHint:
	text "Indice a completer"
	line "pour Mewtwo"
	prompt
	db "@"
