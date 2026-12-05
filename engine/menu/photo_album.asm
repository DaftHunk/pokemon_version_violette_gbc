; Photo album: the PHOTO_ALBUM item browses the TCG card collection.
; Full width title box with the completion counter, complete list box below.
; Left side of each row: cursor, <BALL> = photo found (its event flag is
; set), "×" = still missing. A opens the full screen photo via DisplayTCGCard
; (found photos only: a missing photo just shows its location hint in a
; dialog box over the album). B returns to the item flow (the bag
; loop restores the screen from wTileMapBackup2, so the exit re-saves a fresh
; map view there: the card viewer used the buffer as scratch).
; Lives in the TCG Viewer bank so DisplayTCGCard and the texts are local.
; Borrows wTileMapBackup2+338 as the running list index and +339 as the found
; count (both free between views).

PHOTO_ALBUM_X EQU 0 ; boxes start at the left screen edge
; TextBoxBorder's b/c count the interior: a box spans c+2 columns and b+2
; rows including its borders (cf. DrawStartMenu's lb bc, 10, 8)
PHOTO_ALBUM_W EQU SCREEN_WIDTH - 2 ; interior width, boxes end on col 19
PHOTO_ALBUM_ROWS EQU 13 ; visible list rows (interior of the list box)
PHOTO_ALBUM_LIST_TOP EQU 4 ; first list row (title box rows 0-2, list box
                           ; rows 3-17 attached right below it)
IF TCG_CARD_COUNT < 10
PHOTO_ALBUM_COUNTER_X EQU SCREEN_WIDTH - 4 ; "n/9" ends on col 18
ELSE
PHOTO_ALBUM_COUNTER_X EQU SCREEN_WIDTH - 6 ; "nn/16" ends on col 18
ENDC
ASSERT TCG_CARD_COUNT <= PHOTO_ALBUM_MAX_CARDS, "photo album: add event flag slots"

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
	ld b, TCG_CARD_COUNT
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
	lb bc, LEFT_ALIGN | 1, 2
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
	; list rows: [sp] = this row's marker coord, +338 = running card index
	ld a, [wListScrollOffset]
	ld [wTileMapBackup2+338], a
	coord hl, PHOTO_ALBUM_X + 2, PHOTO_ALBUM_LIST_TOP
	push hl
.rowLoop
	ld a, [wTileMapBackup2+338]
	cp TCG_CARD_COUNT
	jr nc, .rowsDone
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
	ld a, TCG_CARD_COUNT
	cp PHOTO_ALBUM_ROWS + 1
	jr c, .maxItem
	ld a, PHOTO_ALBUM_ROWS
.maxItem
	dec a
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
	ld a, TCG_CARD_COUNT
	cp PHOTO_ALBUM_ROWS + 1
	jp c, .menuLoop ; the whole list is visible
	sub PHOTO_ALBUM_ROWS ; max scroll offset
	ld b, a
	ld a, [wListScrollOffset]
	cp b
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
	call DisplayTCGCard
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
	; going through RestoreAfterTCGCard: closing the window would expose
	; the map, and on GBC RunDefaultPaletteCommand's palette reinstall
	; (two InitGBCPalettes pumps + its own Delay3) is exactly the leftover
	; overworld flash. On GBC the card's own entry transition hides it
	; (sync its pals to the buffer, then fade all 8 BG pals to black); on
	; DMG the fade is a no-op, so the whiteout hides it instead. Nothing
	; pumps palettes until .menuLoop's SET_PAL_GENERIC + GBPalNormal,
	; which pop the colors once the album is fully drawn on screen.
	call TCGSyncCardPalsAndFadeAllToBlack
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
	ld hl, wEventFlags + EVENT_PHOTO_ALBUM_0 / 8
	ld e, a
	ld a, EVENT_PHOTO_ALBUM_0 % 8
	add e ; bit index
	cp 8
	jr c, .bitOk
	inc hl
	sub 8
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
	db "/"
IF TCG_CARD_COUNT >= 10
	db "0" + TCG_CARD_COUNT / 10
ENDC
	db "0" + (TCG_CARD_COUNT % 10)
	db "@"

; keep in step with the cards (gfx/tcg/*.png, alphabetical order):
; the list name is shown in the list (PlaceString, 12 chars max) and in
; the dialog box over the found card (TX_RAM): plain labels so the name
; strings stay reachable from PhotoAlbumCardNameTexts' scope below
PhotoAlbumNames:
	dw ArticunoName
	dw HitmonleeName
	dw PikachuSurfName
ASSERT (@ - PhotoAlbumNames) / 2 == TCG_CARD_COUNT, "photo album: add a name"
ArticunoName:
	db "Artikodin@"
HitmonleeName:
	db "Kicklee@"
PikachuSurfName:
	db "Pikachu Surfeur@"

; text box texts shown over the card when the photo is found (TX format):
; TX_RAM prints the card's list name straight out of PhotoAlbumNames above
; (same bank: no duplicated strings)
PhotoAlbumCardNameTexts:
	dw .ArticunoNameText
	dw .HitmonleeNameText
	dw .PikachuSurfNameText
ASSERT (@ - PhotoAlbumCardNameTexts) / 2 == TCG_CARD_COUNT, "photo album: add a name text"
.ArticunoNameText:
	TX_RAM ArticunoName
	prompt
	db "@"
.HitmonleeNameText:
	TX_RAM HitmonleeName
	prompt
	db "@"
.PikachuSurfNameText:
	TX_RAM PikachuSurfName
	prompt
	db "@"

; location hints (TX format): shown in the text box when the photo is not
; found yet
PhotoAlbumTexts:
	dw .ArticunoHint
	dw .HitmonleeHint
	dw .PikachuHint
ASSERT (@ - PhotoAlbumTexts) / 2 == TCG_CARD_COUNT, "photo album: add a hint text"
.ArticunoHint:
	text "Indice a completer"
	line "pour Artikodin"
	prompt
	db "@"
.HitmonleeHint:
	text "Indice a completer"
	line "pour Kicklee"
	prompt
	db "@"
.PikachuHint:
	text "Indice a completer"
	line "pour Pikachu Surf"
	prompt
	db "@"
