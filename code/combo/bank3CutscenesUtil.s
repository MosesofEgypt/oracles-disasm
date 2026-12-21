
;;
incCutsceneState:
	ld hl,wCutsceneState
	inc (hl)
	ret

;;
cutscene_clearObjects:
	call clearDynamicInteractions
	call clearLinkObject
	jp refreshObjectGfx

;;
; @param	bc	ID of interaction to create
createInteraction:
	call getFreeInteractionSlot
	ret nz
	ld (hl),b
	inc l
	ld (hl),c
	ret

;;
clearFadingPalettes2:
	; Clear w2FadingBgPalettes and w2FadingSprPalettes
	ld a,:w2FadingBgPalettes
	ldh (R_SVBK),a
	ld hl,w2FadingBgPalettes
	ld b,$80
	call clearMemory

	xor a
	ldh (R_SVBK),a
	dec a
	ldh (<hSprPaletteSources),a
	ldh (<hDirtySprPalettes),a
	ld a,$fd
	ldh (<hBgPaletteSources),a
	ldh (<hDirtyBgPalettes),a
	ret

disableLcdAndLoadRoom_body:
	ld (wRoomStateModifier),a
	ld a,b
	ld (wActiveGroup),a
	ld a,c
	ld (wActiveRoom),a
	call disableLcd
	call clearScreenVariablesAndWramBank1
	ld hl,wGrabbableObjectBuffer
	ld b,wGrabbableObjectBufferEnd-wGrabbableObjectBuffer
	call clearMemory
	ld hl,wLinkInAir
	ld b,wcce9-wLinkInAir
	call clearMemory

seasonsFunc_03_63eb:
	call initializeVramMaps
	call loadScreenMusicAndSetRoomPack
	call loadTilesetData
	call loadTilesetGraphics
	call func_131f
	ld a,$01
	ld (wScrollMode),a
	call loadCommonGraphics
	jp clearOam

;;
cutscene_decCBB3IfNotFadingOut:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	jp decCutsceneTimer

;;
cutscene_decCBB3IfTextNotActive:
	ld a,(wTextIsActive)
	or a
	ret nz
	jp decCutsceneTimer

cutscene_loadAObjectGfxBTimes:
	ld hl,wLoadedObjectGfx
cutscene_loadAintoHL_BTimes:
	ldi (hl),a
	inc a
	ld (hl),$01
	inc l
	dec b
	jr nz,cutscene_loadAintoHL_BTimes
	ret