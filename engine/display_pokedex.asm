_DisplayPokedex:
	ld a, [wPokedexNum]
	push af
; skip the scan if the mon was already seen
	predef IndexToPokedex
	ld a, [wPokedexNum]
	dec a
	ld c, a
	ld b, FLAG_TEST
	ld hl, wPokedexSeen
	predef FlagActionPredef
	ld a, c
	and a
	jr z, .scan
; the dex screen plays its own cry, so play it here only
	pop af
	call PlayCry
	ret
.scan
	pop af
	ld [wPokedexNum], a
	ld hl, wStatusFlags5
	set 6, [hl]
	predef ShowPokedexData
	ld hl, wStatusFlags5
	res 6, [hl]
	call ReloadMapData
	ld c, 10
	call DelayFrames
	predef IndexToPokedex
	ld a, [wPokedexNum]
	dec a
	ld c, a
	ld b, FLAG_SET
	ld hl, wPokedexSeen
	predef FlagActionPredef
	ld a, $1
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ret
