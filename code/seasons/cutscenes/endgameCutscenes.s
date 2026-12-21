; TODO: Some code in this file is shared with "code/ages/cutscenes/bank10.s".

.ifdef ROM_COMBO

; these function copies were added so they're available from this bank

seasonsFunc_03_79cd:
	push hl
	call getRandomNumber
	and $07
	rst_addAToHl
	ld a,(hl)
	ld b,a
	ld a,(de)
	add b
	ld (de),a
	pop hl
	ret

fillTmpGfxBufferWithHFF8B:
	ldh (<hFF8B),a
	ld a,$01
	ldh (R_VBK),a
	ld hl,VRAM_TILEMAP_0
	ld bc,$0040
	ldh a,(<hFF8B)
	call fillMemoryBc16ByteBlocks
	xor a
	ldh (R_VBK),a
	ld hl,VRAM_TILEMAP_0
	ld bc,$0400
	jp clearMemoryBc

seasonsFunc_03_7a88:
	ldh (<hFF8B),a
	ldh a,(R_SVBK)
	push af
	ld a,$04
	ldh (R_SVBK),a
	ld hl,w4TileMap
	ld bc,$0240
	call clearMemoryBc
	ld hl,w4AttributeMap
	ld bc,$0024
	ldh a,(<hFF8B)
	call fillMemoryBc16ByteBlocks
	pop af
	ldh (R_SVBK),a
	ret
.endif


;;
; CUTSCENE_S_DIN_CRYSTAL_DESCENDING
.ifdef ROM_COMBO
endgameCutsceneHandler_09_seasons:
.else
endgameCutsceneHandler_09:
.endif
	ld de,wGenericCutscene.endingCutsceneState
	ld a,(de)
	rst_jumpTable
	.dw endgameCutsceneHandler_09_stage0_seasons
	.dw endgameCutsceneHandler_09_stage1_seasons

endgameCutsceneHandler_09_stage0_seasons:
	call updateStatusBar
	call endgameCutsceneHandler_09_stage0_body_seasons
	call updateAllObjects
	ld hl,wDeferredOperationsToRun
	set 0,(hl)
	ret

endgameCutsceneHandler_09_stage0_body_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4
	.dw @state5
	.dw @state6
	.dw @state7
	.dw @state8
	.dw @state9
	.dw @stateA
	.dw @stateB
	.dw @stateC
	.dw @stateD
	.dw @stateE
	.dw @stateF
	.dw @state10
	.dw @state11
	.dw @state12
	.dw @state13
	.dw @state14
	.dw @state15
	.dw @state16
	.dw @state17
	.dw @state18
	.dw @state19
	.dw @state1A
	.dw @state1B
	.dw @state1C
	.dw @state1D
	.dw @state1E
	.dw @state1F
	.dw @state20
	.dw @state21
	.dw @state22
	.dw @state23
	.dw @state24
	.dw @state25
	.dw @state26
	.dw @state27

@state0:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	ld b,$20
	ld hl,wTmpcfc0.normal.cfc0
	call clearMemory
	call incEndingCutsceneSubstate
	xor a
	ld bc,$0790
	call disableLcdAndLoadRoom_body
	ld a,$0d
	call playSound
	call clearAllParentItems
	call dropLinkHeldItem
	ld c,$00
@state0Func0:
	call getFreeInteractionSlot
	jr nz,+
.if defined(ROM_COMBO)
	ld a,INTERAC_DIN_SEASONS
.else
	ld a,INTERAC_DIN
.endif
	ld (wInteractionIDToLoadExtraGfx),a
	ldi (hl),a
	ld (hl),c
	ld (wLoadedTreeGfxIndex),a
+
	ld a,c
	ld hl,w1Link.enabled
	ld (hl),$03
	ld de,@state0Table_03_55f3
	call addDoubleIndexToDe
	ld a,(de)
	inc de
	ld l,<w1Link.yh
	ldi (hl),a
	inc l
	ld a,(de)
	ldi (hl),a
	ld l,<w1Link.direction
	ld (hl),$03
	ld a,c
	ld bc,$0050
	or a
	jr z,+
	ld bc,$3050
+
	ld hl,hCameraY
	ld (hl),b
	ld hl,hCameraX
	ld (hl),c
	ld a,$80
	ld (wDisabledObjects),a
	ld a,$02
	call loadGfxRegisterStateIndex
	jp fadeinFromWhiteToRoom
@state0Table_03_55f3:
	.db $99 $c8
	.db $99 $b8

@state1:
	ld hl,wccd8
	ld (hl),$ff
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	ld a,(wTmpcfc0.genericCutscene.cfdf)
	or a
	ret z
	call incEndingCutsceneSubstate
	ld bc,TX_3d00
	jp showText

@state2:
	call retIfTextIsActive
	call incEndingCutsceneSubstate
	jp fastFadeoutToWhite

@state3:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	inc l
	ld (hl),$00
	jr @state7Func0

@state4:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	ld a,SND_RESTORE
	call playSound
	jp fadeoutToWhite

@state5:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	ld a,$00
	call seasonsFunc_03_644c
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	jp fadeinFromWhite

@state6:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	jp fastFadeoutToWhite

@state7:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
@state7Func0:
	call clearDynamicInteractions
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	inc l
	ld a,(hl)
	ld hl,@state7Table0
	rst_addDoubleIndex
	ld c,(hl)
	inc hl
	ld b,(hl)
	ld a,$03
	call disableLcdAndLoadRoom_body
	call fastFadeinFromWhite
	ld hl,wGenericCutscene.cbb4
	ld a,(hl)
	ld b,a
	inc (hl)
	cp $04
	jr nc,+
	ld c,$04
	push bc
	ld a,$02
	call loadGfxRegisterStateIndex
	call resetCamera
	pop bc
	jr ++
+
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	push bc
	ld c,$01
	call @state0Func0
	pop bc
	ld c,$08
	call checkIsLinkedGame
	ld b,$ff
	jr z,++
	ld c,$0d
++
	ld hl,wGenericCutscene.endingCutsceneSubstate
	ld (hl),c
	jp seasonsFunc_03_6405
@state7Table0:
	.db $e7 $00
	.db $54 $00
	.db $d1 $00
	.db $5e $00
	.db $90 $07

@state8:
	ld e,$3c
	ld bc,TX_3d01
	jr @stateDFunc0

@state9:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	jp fadeoutToWhite

@stateA:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld a,$ff
	ld (wTilesetAnimation),a
	call disableLcd
	ld a,GFXH_LINK_WITH_ORACLE_END_SCENE
	call loadGfxHeader
	ld a,PALH_SEASONS_9d
	call loadPaletteHeader
	call cutscene_clearObjects
	call endgameCutsceneHandler_09_stage1_body_seasons@seasonsFunc_03_5ab0
	ld a,$04
	call loadGfxRegisterStateIndex
	jp fadeinFromWhite

@stateB:
	call endgameCutsceneHandler_09_stage1_body_seasons@seasonsFunc_03_5ab0
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wMenuDisabled
	ld (hl),$01
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld bc,TX_3d02
@stateBFunc0:
	ld a,$01
	ld (wTextboxFlags),a
	jp showText

@stateC:
	call endgameCutsceneHandler_09_stage1_body_seasons@seasonsFunc_03_5ab0
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call seasonsFunc_03_646a
	ld a,$01
	ld (wGenericCutscene.endingCutsceneState),a
	call disableActiveRing
	jp fadeoutToWhite

@stateD:
	ld e,$3c
	ld bc,TX_4f00
@stateDFunc0:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	ld a,e
	ld (wGenericCutscene.cutsceneTimer),a
	jp showText

@stateE:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	xor a
	ld (wGenericCutscene.cutsceneTimer),a
	dec a
	ld (wGenericCutscene.cbba),a
	ld a,SND_LIGHTNING
	call playSound
	ld a,SNDCTRL_STOPMUSIC
	call playSound
	jp incEndingCutsceneSubstate

@stateF:
	ld hl,wGenericCutscene.cutsceneTimer
	ld b,$02
	call flashScreen
	ret z
	call incEndingCutsceneSubstate
	xor a
	ld bc,$059a
	call disableLcdAndLoadRoom_body
.if defined(ROM_COMBO)
	ld a,PALH_ac_SEASONS
.else
	ld a,PALH_ac
.endif
	call loadPaletteHeader
	call hideStatusBar
	call clearFadingPalettes2
	ld b,$06
-
	call getFreeInteractionSlot
	jr nz,+
.if defined(ROM_COMBO)
	ld (hl),INTERAC_TWINROVA_FLAME_SEASONS
.else
	ld (hl),INTERAC_TWINROVA_FLAME
.endif
	inc l
	dec b
	ld (hl),b
	jr nz,-
+
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	ld a,$13
	call loadGfxRegisterStateIndex
	ld hl,wGfxRegs1.SCY
	ldi a,(hl)
	ldh (<hCameraY),a
	ld a,(hl)
	ldh (<hCameraX),a
	ld a,$00
	ld (wScrollMode),a
	ret

@state10:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$28
	ld a,$04
	ld (wTextboxFlags),a
	ld bc,TX_4f01
	jp showText

@state11:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld a,$20
	ld hl,wGenericCutscene.cutsceneTimer
	ldi (hl),a
	xor a
	ld (hl),a
	ret

@state12:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$20
	inc hl
	ld a,(hl)
	cp $03
	jr nc,+
	ld b,a
	push hl
	ld a,SND_LIGHTTORCH
	call playSound
	pop hl
	ld a,b
+
	inc (hl)
	ld hl,@state12Table0
	rst_addAToHl
	ld a,(hl)
	or a
	ld b,a
	jr nz,+
	call fadeinFromBlack
	ld a,$01
	ld (wDirtyFadeSprPalettes),a
	ld (wFadeSprPaletteSources),a
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld a,MUS_DISASTER
	call playSound
	jp incEndingCutsceneSubstate
+
	call fastFadeinFromBlack
	ld a,b
	ld (wDirtyFadeSprPalettes),a
	ld (wFadeSprPaletteSources),a
	xor a
	ld (wDirtyFadeBgPalettes),a
	ld (wFadeBgPaletteSources),a
	ret
@state12Table0:
	.db $10 $40
	.db $80 $28
	.db $06 $00

@state13:
	ld e,$28
	ld bc,TX_4f02
	call @state13Func0
	jp @stateDFunc0
@state13Func0:
	ld a,$08
	ld (wTextboxFlags),a
	ld a,$03
	ld (wTextboxPosition),a
	ret

@state14:
	ld e,$28
	ld bc,TX_4f03
-
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),e
	call @state13Func0
	jp showText

@state15:
	ld e,$3c
	ld bc,TX_4f04
	jr -

@state16:
	ld e,$b4
@state16Func0:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),e
	ret

@state17:
	ld hl,wGfxRegs1.SCY
	ldh a,(<hCameraY)
	ldi (hl),a
	ldh a,(<hCameraX)
	ldi (hl),a
	ld hl,@state17Table0
	ld de,wGfxRegs1.SCY
	call seasonsFunc_03_79cd
	inc de
	call seasonsFunc_03_79cd
	call seasonsFunc_03_5d00
	call decCutsceneTimer
	ret nz
	dec a
	ld (wGenericCutscene.cbba),a
	ld a,SND_LIGHTNING
	call playSound
	ld a,SNDCTRL_STOPMUSIC
	call playSound
	jp incEndingCutsceneSubstate
@state17Table0:
	.db $ff $01
	.db $00 $01
	.db $00 $00
	.db $ff $00

@state18:
	ld hl,wGenericCutscene.cutsceneTimer
	ld b,$01
	call flashScreen
	ret z
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	call clearDynamicInteractions
	call clearOam
	call showStatusBar
	xor a
	ld bc,ROOM_SEASONS_790
	call disableLcdAndLoadRoom_body
	ld c,$01
	jp @state0Func0

@state19:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	ld bc,TX_3d17
	jp showText

@state1A:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	ld bc,TX_4f09
	jp showText

@state1B:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld c,$40
	ld a,TREASURE_HEART_REFILL
	call giveTreasure
	ld a,SPECIALOBJECT_LINK_CUTSCENE
	call setLinkIDOverride
	ld l,<w1Link.subid
	ld (hl),$07
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$5a
	ld a,MUS_PRECREDITS
	jp playSound

@state1C:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$b4
	ld bc,$90bd
	ld a,$ff
	jp createEnergySwirlGoingOut

@state1D:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	jp fadeoutToWhite

@state1E:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	call disableLcd
	call clearOam
	call clearDynamicInteractions
	call refreshObjectGfx
	call hideStatusBar
	ld a,$02
	ldh (R_SVBK),a
	ld hl,w2TilesetBgPalettes+$10
	ld b,$08
	ld a,$ff
	call fillMemory
	xor a
	ldh (R_SVBK),a
	ld a,$07
	ldh (<hDirtyBgPalettes),a
	ld b,$02
-
	call getFreeInteractionSlot
	jr nz,+
.if defined(ROM_COMBO)
	ld (hl),INTERAC_TWINROVA_FLAME_SEASONS
.else
	ld (hl),INTERAC_TWINROVA_FLAME
.endif
	inc l
	ld a,$05
	add b
	ld (hl),a
	dec b
	jr nz,-
+
	ld a,$02
	ld (wOpenedMenuType),a
	call fillTmpGfxBufferWithHFF8B
	ld a,$02
	call seasonsFunc_03_7a88
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,$10
	ldh (<hCameraY),a
	ld (wDeleteEnergyBeads),a
	xor a
	ldh (<hCameraX),a
	ld a,$00
	ld (wScrollMode),a
	ld bc,TX_4f05
	jp showText

@state1F:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld b,$02
@state1FFunc0:
	call fadeinFromWhite
	ld a,b
	ld (wDirtyFadeSprPalettes),a
	ld (wFadeSprPaletteSources),a
	xor a
	ld (wDirtyFadeBgPalettes),a
	ld (wFadeBgPaletteSources),a
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ret

@state20:
	ld e,$1e
	ld bc,TX_4f06
	jp @stateDFunc0

@state21:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld b,$14
	jp @state1FFunc0

@state22:
	ld e,$1e
	ld bc,TX_4f07
	jp @stateDFunc0

@state23:
	ld e,$3c
	jp @state16Func0

@state24:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$f0
	ld a,$ff
	ld bc,$4850
	jp createEnergySwirlGoingOut

@state25:
	call decCutsceneTimer
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$5a
	call fadeoutToWhite
	ld a,$fc
	ld (wDirtyFadeBgPalettes),a
	ld (wFadeBgPaletteSources),a
	jp incEndingCutsceneSubstate

@state26:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	call clearDynamicInteractions
	call clearParts
	call clearOam
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld bc,TX_4f08
	jp showTextNonExitable

@state27:
	ld a,(wTextIsActive)
	rlca
	ret nc
	call decCutsceneTimer
	ret nz
	call showStatusBar
	xor a
	ld (wOpenedMenuType),a
	dec a
	ld (wActiveMusic),a
	ld a,SNDCTRL_STOPMUSIC
	call playSound
	ld hl,wWarpDestGroup
	ld a,$80|>ROOM_SEASONS_59d
	ldi (hl),a
	ld a,<ROOM_SEASONS_59d
	ldi (hl),a
	ld a,$0f
	ldi (hl),a
	ld a,$57
	ldi (hl),a
	ld (hl),$03
	ret

endgameCutsceneHandler_09_stage1_seasons:
	call endgameCutsceneHandler_09_stage1_body_seasons
	jp updateAllObjects

endgameCutsceneHandler_09_stage1_body_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4
	.dw @state5
	.dw @state6
	.dw @state7
	.dw @state8
	.dw @state9

@state0:
	call @seasonsFunc_03_5ab0
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	call disableLcd
	call clearOam
	ld a,GFXH_LINK_WITH_ORACLE_AND_TWINROVA_END_SCENE
	call loadGfxHeader
	ld a,PALH_SEASONS_9e
	call loadPaletteHeader
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,MUS_DISASTER
	call playSound
	jp fadeinFromWhite

@state1:
	ld a,$01
	ld (wTextboxFlags),a
	ld a,$3c
	ld bc,TX_3d03
	jp endgameCutsceneHandler_09_stage0_body_seasons@stateDFunc0

@state2:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cbb5
	ld (hl),$d0
--
	ld hl,seasonsOamData_03_6472
-
	ld b,$30
	ld de,wGenericCutscene.cbb5
	ld a,(de)
	ld c,a
	jr +

@seasonsFunc_03_5aa2:
	ld hl,oamData_15_4da3
	ld e,:oamData_15_4da3
	ld bc,$3038
	xor a
	ldh (<hOamTail),a
	jp addSpritesFromBankToOam_withOffset

@seasonsFunc_03_5ab0:
	ld hl,seasonsOamData_03_65a4
	ld bc,$3038
+
	xor a
	ldh (<hOamTail),a
	jp addSpritesToOam_withOffset

@state3:
	ld hl,wGenericCutscene.cbb5
	inc (hl)
	jr nz,--
	call clearOam
	ld a,UNCMP_GFXH_0a
	call loadUncompressedGfxHeader
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	jp incEndingCutsceneSubstate

@state4:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cbb5
	ld (hl),$d0
@state4Func0:
	ld hl,seasonsOamData_03_650b
	jr -

@state5:
	call @state4Func0
	ld hl,wGenericCutscene.cbb5
	dec (hl)
	ld a,(hl)
	sub $a0
	ret nz
	ld (wScreenOffsetY),a
	ld (wScreenOffsetX),a
	ld a,$1e
	ld (wGenericCutscene.cutsceneTimer),a
	ld (wOpenedMenuType),a
	jp incEndingCutsceneSubstate

@state6:
	call @state4Func0
	call decCutsceneTimer
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$14
	ld bc,TX_3d04
	call endgameCutsceneHandler_09_stage0_body_seasons@stateBFunc0
	jp incEndingCutsceneSubstate

@state7:
	call @state4Func0
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	xor a
	ld (wOpenedMenuType),a
	dec a
	ld (wGenericCutscene.cbba),a
	ld a,SND_LIGHTNING
	call playSound
	jp incEndingCutsceneSubstate

@state8:
	call @state4Func0
	ld hl,wGenericCutscene.cutsceneTimer
	ld b,$02
	call flashScreen
	ret z
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	call disableLcd
	call clearOam
	xor a
	ldh (R_VBK),a
	ld hl,VRAM_TILEDATA_0
	ld bc,$2000
	call clearMemoryBc
	xor a
	ldh (R_VBK),a
	ld hl,VRAM_TILEMAP_1
	ld bc,$0400
	call clearMemoryBc
	ld a,$01
	ldh (R_VBK),a
	ld hl,VRAM_TILEMAP_1
	ld bc,$0400
	call clearMemoryBc
.ifdef ROM_COMBO
	ld a,GFXH_TWINROVA_CLOSEUP_SEASONS
.else
	ld a,GFXH_TWINROVA_CLOSEUP
.endif
	call loadGfxHeader
	ld a,PALH_SEASONS_9c
	call loadPaletteHeader
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,SND_LIGHTNING
	call playSound
	jp clearPaletteFadeVariablesAndRefreshPalettes

@state9:
	call decCutsceneTimer
	ret nz
	ld a,CUTSCENE_S_CREDITS
	ld (wCutsceneIndex),a
	call seasonsFunc_03_646a
	ld hl,wRoomLayout
	ld bc,$00c0
	call clearMemoryBc
	ld hl,wRoomCollisions
	ld bc,$00c0
	call clearMemoryBc
	ldh (<hCameraY),a
	ldh (<hCameraX),a
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld a,$03
	jp fadeoutToBlackWithDelay

;;
; CUTSCENE_S_ROOM_OF_RITES_COLLAPSE
.ifdef ROM_COMBO
endgameCutsceneHandler_0f_seasons:
.else
endgameCutsceneHandler_0f:
.endif
	ld de,wGenericCutscene.endingCutsceneState
	ld a,(de)
	rst_jumpTable
	.dw endgameCutsceneHandler_0f_stage0_seasons
	.dw endgameCutsceneHandler_0f_stage1_seasons

endgameCutsceneHandler_0f_stage0_seasons:
	call updateStatusBar
	call endgameCutsceneHandler_0f_stage0_body_seasons
	jp updateAllObjects

endgameCutsceneHandler_0f_stage0_body_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4
	.dw @state5
	.dw @state6
	.dw @state7
	.dw @state8
	.dw @state9
	.dw @stateA
	.dw @stateB
	.dw @stateC
	.dw @stateD

@state0:
	ld a,$01
	ld (de),a
.ifdef ENABLE_MULTI_RING
	call disableActiveRing
.else
	ld hl,wActiveRing
	ld (hl),$ff
.endif
	xor a
	ldh (<hActiveObjectType),a
	ld de,w1Link.enabled
	ld bc,$f8f0
	ld a,$28
	call objectCreateExclamationMark
	ld a,$28
	call objectCreateExclamationMark
	ld l,Interaction.yh
	ld (hl),$30
	inc l
	inc l
	ld (hl),$78
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$0a
	ret

@state1:
	call decCutsceneTimer
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$1e
	ld a,SNDCTRL_STOPMUSIC
	call playSound
	jp incEndingCutsceneSubstate

@state2:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$96
	jp seasonsFunc_03_5d0b

@state3:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld a,SNDCTRL_STOPSFX
	call playSound
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld bc,TX_3d0e
	jp showText

@state4:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld a,MUS_DISASTER
	call playSound
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	jp seasonsFunc_03_5d0b

@state5:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$5a
	jp incEndingCutsceneSubstate

@state6:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld a,SNDCTRL_STOPSFX
	jp playSound

@state7:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld bc,TX_3d0f
	jp showText

@state8:
	call seasons_decCutsceneTimerUnlessTextActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$2c
	inc hl
	ld (hl),$01
	ld b,$03
	jp seasonsFunc_03_5d12

@state9:
	ld hl,wGenericCutscene.cutsceneTimer
	call decHlRef16WithCap
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld bc,TX_3d10
	jp showText

@stateA:
	ld e,$1e
	jp endgameCutsceneHandler_09_stage0_body_seasons@state16Func0

@stateB:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	call seasonsFunc_03_5d0b
	ld a,$8c
	ld (wGenericCutscene.cutsceneTimer),a
	ld a,$ff
	ld bc,$4478
	jp createEnergySwirlGoingOut

@stateC:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	jp seasonsFunc_03_5d0b

@stateD:
	call seasonsFunc_03_5cfb
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneState
	inc l
	xor a
	ld (hl),a
	ld a,$03
	jp fadeoutToWhiteWithDelay

seasonsFunc_03_5cfb:
	ld a,$04
	call setScreenShakeCounter

seasonsFunc_03_5d00:
	ld a,(wFrameCounter)
	and $0f
	ld a,SND_RUMBLE2
	jp z,playSound
	ret

seasonsFunc_03_5d0b:
	call getFreePartSlot
	ret nz
	ld (hl),PART_48
	ret

seasonsFunc_03_5d12:
	call getFreeInteractionSlot
	ret nz
	ld (hl),INTERAC_MAKU_LEAF
	inc l
	ld (hl),$00
	inc l
	ld (hl),b
	ret

endgameCutsceneHandler_0f_stage1_seasons:
	call updateStatusBar
	call endgameCutsceneHandler_0f_stage1_body_seasons
	jp updateAllObjects

endgameCutsceneHandler_0f_stage1_body_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4
	.dw @state5
	.dw @state6
	.dw @state7
	.dw @state8
	.dw @state9
	.dw @stateA

@state0:
	call seasonsFunc_03_5cfb
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	xor a
	ld bc,ROOM_SEASONS_22b
	call disableLcdAndLoadRoom_body
	call refreshObjectGfx
	ld b,$0c
	call getEntryFromObjectTable1
	ld d,h
	ld e,l
	call parseGivenObjectData
	ld a,$04
	ld b,$02
	call seasonsFunc_03_642e
	ld a,SNDCTRL_STOPSFX
	call playSound
	ld a,SNDCTRL_FAST_FADEOUT
	call playSound
	ld a,$02
	call loadGfxRegisterStateIndex
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	jp fadeinFromWhiteToRoom

@state1:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	ld a,$3c
	ld (wGenericCutscene.cutsceneTimer),a
	ld a,$64
	ld bc,$5850
	jp createEnergySwirlGoingIn

@state2:
	call decCutsceneTimer
	ret nz
	xor a
	ld (wGenericCutscene.cutsceneTimer),a
	dec a
	ld (wGenericCutscene.cbba),a
	jp incEndingCutsceneSubstate

@state3:
	ld hl,wGenericCutscene.cutsceneTimer
	ld b,$01
	call flashScreen
	ret z
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld a,$01
	ld (wTmpcfc0.normal.cfc0),a
	ld a,$03
	jp fadeinFromWhiteWithDelay

@state4:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	ld a,$01
	ld (wLoadedTreeGfxIndex),a
	ld a,MUS_CREDITS_1
	call playSound
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	jp incEndingCutsceneSubstate

@state5:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$2c
	inc hl
	ld (hl),$01
	ld b,$00
	jp seasonsFunc_03_5d12

@state6:
	ld hl,wGenericCutscene.cutsceneTimer
	call decHlRef16WithCap
	ret nz
	ld a,$01
	ld (wLoadedTreeGfxIndex),a
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld hl,wTmpcfc0.normal.cfc0
	ld (hl),$02
	jp incEndingCutsceneSubstate

@state7:
	ld a,(wTmpcfc0.normal.cfc0)
	cp $09
	ret nz
	call incEndingCutsceneSubstate
	ld a,$03
	jp fadeoutToWhiteWithDelay

@state8:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	call disableLcd
	call clearScreenVariablesAndWramBank1
	call hideStatusBar
.ifdef ROM_COMBO
	ld a,GFXH_SCENE_CREDITS_MAKUTREE_SEASONS
.else
	ld a,GFXH_SCENE_CREDITS_MAKUTREE
.endif
	call loadGfxHeader
	ld a,PALH_SEASONS_ad
	call loadPaletteHeader
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$f0
	ld a,$04
	call loadGfxRegisterStateIndex
	call endgameCutsceneHandler_09_stage1_body_seasons@seasonsFunc_03_5aa2
	ld a,$03
	jp fadeinFromWhiteWithDelay

@state9:
	call endgameCutsceneHandler_09_stage1_body_seasons@seasonsFunc_03_5aa2
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$10
	ld a,$03
	jp fadeoutToBlackWithDelay

@stateA:
	call endgameCutsceneHandler_09_stage1_body_seasons@seasonsFunc_03_5aa2
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	ld a,CUTSCENE_S_CREDITS
	ld (wCutsceneIndex),a
	call seasonsFunc_03_646a
	ld hl,wRoomLayout
	ld bc,$00c0
	call clearMemoryBc
	ld hl,wRoomCollisions
	ld bc,$00c0
	call clearMemoryBc
	xor a
	ldh (<hCameraY),a
	ldh (<hCameraX),a
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	ld a,SNDCTRL_MEDIUM_FADEOUT
	jp playSound

;;
; CUTSCENE_S_CREDITS
.ifdef ROM_COMBO
endgameCutsceneHandler_0a_seasons:
.else
endgameCutsceneHandler_0a:
.endif
	call endgameCutsceneHandler_0a_body
	jp creditsUpdateAllObjects

endgameCutsceneHandler_0a_body:
	ld de,wGenericCutscene.endingCutsceneState
	ld a,(de)
	rst_jumpTable
	.dw endgameCutsceneHandler_0a_stage0_seasons
	.dw endgameCutsceneHandler_0a_stage1_seasons
	.dw endgameCutsceneHandler_0a_stage2_seasons
	.dw endgameCutsceneHandler_0a_stage3_seasons

endgameCutsceneHandler_0a_stage0_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2

@state0:
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	call seasonsFunc_03_66dc
	call incEndingCutsceneSubstate
	call clearOam
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$b4
	inc hl
	ld (hl),$00
	ld hl,wGfxRegs1.LCDC
	set 3,(hl)
	ld a,MUS_CREDITS_2
	jp playSound

@state1:
	ld hl,wGenericCutscene.cutsceneTimer
	call decHlRef16WithCap
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$48
	inc hl
	ld (hl),$03
	ld a,PALH_04
	call loadPaletteHeader
	ld a,$06
	jp fadeinFromBlackWithDelay

@state2:
	ld hl,wGenericCutscene.cutsceneTimer
	call decHlRef16WithCap
	ret nz
	call incEndingCutsceneState
	inc l
	ld (hl),a
	ld b,$04
	call checkIsLinkedGame
	jr z,+
	ld b,$08
+
	ld hl,wGenericCutscene.cbb4
	ld (hl),b
	jp fadeoutToWhite

endgameCutsceneHandler_0a_stage1_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4

@state0:
	xor a
	ldh (<hOamTail),a
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call disableLcd
	call incEndingCutsceneSubstate
	call clearDynamicInteractions
	call clearOam
	ld a,$10
	ldh (<hOamTail),a
	ld a,(wGenericCutscene.cbb4)
	sub $04
	ld hl,@state0Table0
	rst_addDoubleIndex
	ld b,(hl)
	inc hl
	ld a,(hl)
	or a
	jr z,++
	ld c,a
	ld a,$00
	call forceLoadRoom
	ld b,$2d
	ld a,(wGenericCutscene.cbb4)
	cp $04
	jr nz,+
	ld b,UNCMP_GFXH_0f
+
	ld a,b
	call loadUncompressedGfxHeader
++
	ld a,(wGenericCutscene.cbb4)
	sub $04
	ld hl,@@creditsSceneGfxHeaders
	rst_addAToHl
	ld a,(hl)
	call loadGfxHeader
	ld a,PALH_0f
	call loadPaletteHeader
	call reloadObjectGfx
	call checkIsLinkedGame
	jr nz,+
	ld a,(wGenericCutscene.cbb4)
	ld b,PALH_TILESET_OVERWORLD_SPRING_A
	ld c,$00
	cp $05
	jr nz,++
.if defined(ROM_COMBO)
	ld b,PALH_TILESET_MAKU_TREE_SEASONS
.else
	ld b,PALH_TILESET_MAKU_TREE
.endif
	ld c,$0e
	jr ++
+
	ld a,(wGenericCutscene.cbb4)
	ld b,PALH_TILESET_OVERWORLD_SPRING_A
	ld c,$00
	cp $0b
	jr nz,++
	ld b,PALH_SEASONS_ae
	ld c,$ff
++
	ld a,b
	push bc
	call loadPaletteHeader
	pop bc
	ld a,c
	ld (wTilesetAnimation),a
	call loadAnimationData
	ld a,$01
	ld (wScrollMode),a
	xor a
	ldh (<hCameraX),a
	ld b,$20
	ld hl,wTmpcfc0.normal.cfc0
	call clearMemory
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$f0
	inc l
	ld b,(hl)
	call seasonsFunc_03_6405
	ld a,$04
	call loadGfxRegisterStateIndex
	jp fadeinFromWhite

@@creditsSceneGfxHeaders:
.if defined(ROM_COMBO)
	.db GFXH_CREDITS_SCENE1_SEASONS
	.db GFXH_CREDITS_SCENE2_SEASONS
	.db GFXH_CREDITS_SCENE3_SEASONS
	.db GFXH_CREDITS_SCENE4_SEASONS
	.db GFXH_CREDITS_LINKED_SCENE1_SEASONS
	.db GFXH_CREDITS_LINKED_SCENE2_SEASONS
	.db GFXH_CREDITS_LINKED_SCENE3_SEASONS
	.db GFXH_CREDITS_LINKED_SCENE4_SEASONS
.else
	.db GFXH_CREDITS_SCENE1
	.db GFXH_CREDITS_SCENE2
	.db GFXH_CREDITS_SCENE3
	.db GFXH_CREDITS_SCENE4
	.db GFXH_CREDITS_LINKED_SCENE1
	.db GFXH_CREDITS_LINKED_SCENE2
	.db GFXH_CREDITS_LINKED_SCENE3
	.db GFXH_CREDITS_LINKED_SCENE4
.endif

@state0Table0:
	dwbe ROOM_SEASONS_0c6
	dwbe ROOM_SEASONS_12b
	dwbe ROOM_SEASONS_0b6
	dwbe ROOM_SEASONS_0d6
	dwbe $0000
	dwbe ROOM_SEASONS_12b
	dwbe $0000
	dwbe $0000

@state1:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	ld a,(wTmpcfc0.genericCutscene.cfdf)
	or a
	ret z
	call incEndingCutsceneSubstate
	ld a,$ff
	ld (wTilesetAnimation),a
	jp fadeoutToWhite

@state2:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	call disableLcd
	call clearWramBank1
	ld a,(wGenericCutscene.cbb4)
	sub $04
	ld hl,@@creditsImageGfxHeaders
	rst_addAToHl
	ld a,(hl)
	call loadGfxHeader
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$5a
	inc l
	ld a,(hl)
	add PALH_SEASONS_9d
	call loadPaletteHeader
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,(wGenericCutscene.cbb4)
	sub $04
	ld hl,@state2Table0
	rst_addAToHl
	ld a,(hl)
	ld (wGfxRegs1.SCX),a
	ld a,$10
	ldh (<hCameraX),a
	jp fadeinFromWhite

@@creditsImageGfxHeaders:
.if defined(ROM_COMBO)
	.db GFXH_CREDITS_IMAGE1_SEASONS
	.db GFXH_CREDITS_IMAGE2_SEASONS
	.db GFXH_CREDITS_IMAGE3_SEASONS
	.db GFXH_CREDITS_IMAGE4_SEASONS
.else
	.db GFXH_CREDITS_IMAGE1
	.db GFXH_CREDITS_IMAGE2
	.db GFXH_CREDITS_IMAGE3
	.db GFXH_CREDITS_IMAGE4
.endif
	.db GFXH_CREDITS_LINKED_IMAGE1
	.db GFXH_CREDITS_LINKED_IMAGE2
	.db GFXH_CREDITS_LINKED_IMAGE3
	.db GFXH_CREDITS_LINKED_IMAGE4

@state2Table0:
	.db $00 $d0
	.db $00 $d0
	.db $00 $d0
	.db $00 $d0

@state3:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	call getFreeInteractionSlot
	ret nz
	ld (hl),INTERAC_CREDITS_TEXT_HORIZONTAL
	inc l
	ld a,(wGenericCutscene.cbb4)
	sub $04
	ldi (hl),a
	ld (hl),$00
	ret

@state4:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	xor a
	ldh (<hOamTail),a
	ld a,(wTmpcfc0.genericCutscene.cfde)
	or a
	ret z
	ld b,$07
	call checkIsLinkedGame
	jr z,+
	ld b,$0b
+
	ld hl,wGenericCutscene.cbb4
	ld a,(hl)
	cp b
	jr nc,+
	inc (hl)
	xor a
	ld (wGenericCutscene.endingCutsceneSubstate),a
	jr ++
+
	call seasonsFunc_03_646a
	call enableActiveRing
	ld a,$02
	ld (wGenericCutscene.endingCutsceneState),a
	ld hl,wLinkMaxHealth
	ldd a,(hl)
	ld (hl),a ; [wLinkHealth]
	xor a
	ld l,<wInventoryB
	ldi (hl),a
	ld (hl),a ; [wInventoryA]
.ifdef ENABLE_MULTI_RING
	call disableActiveRing
.else
	ld l,<wActiveRing
	ld (hl),$ff
.endif
++
	jp fadeoutToWhite

endgameCutsceneHandler_0a_stage2_seasons:
	xor a
	ldh (<hOamTail),a
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4
	.dw @state5
	.dw @state6
	.dw @state7
	.dw @state8

@state0:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	call disableLcd
	call clearDynamicInteractions
	call clearOam
	xor a
	ld (wTmpcfc0.genericCutscene.cfde),a
	ld a,GFXH_CREDITS_SCROLL
	call loadGfxHeader
	ld a,PALH_SEASONS_a0
	call loadPaletteHeader
	ld a,$09
	call loadGfxRegisterStateIndex
	call fadeinFromWhite
	call getFreeInteractionSlot
	ret nz
	ld (hl),INTERAC_CREDITS_TEXT_VERTICAL
	ld l,Interaction.yh
	ld (hl),$e8
	inc l
	inc l
	ld (hl),$50
	ret

@state1:
	ld a,(wTmpcfc0.genericCutscene.cfde)
	or a
	ret z
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$e0
	inc hl
	ld (hl),$01
	jp incEndingCutsceneSubstate

@state2:
	ld hl,wGenericCutscene.cutsceneTimer
	call decHlRef16WithCap
	ret nz
	call checkIsLinkedGame
	jr nz,+
	call seasonsFunc_03_646a
	ld a,$03
	ld (wGenericCutscene.endingCutsceneState),a
	ld a,$04
	jp fadeoutToWhiteWithDelay
+
	ld a,$04
	ld (wGenericCutscene.cutsceneTimer),a
	ld a,(wGfxRegs1.SCY)
	ldh (<hCameraY),a
	ld a,UNCMP_GFXH_01
	call loadUncompressedGfxHeader
	ld a,PALH_0b
	call loadPaletteHeader
	ld b,$03
-
	call getFreeInteractionSlot
	jr nz,+
	ld (hl),INTERAC_INTRO_SPRITES_1
	inc l
	ld (hl),$09
	inc l
	dec b
	ld (hl),b
	jr nz,-
+
	jp incEndingCutsceneSubstate

@state3:
	ld a,(wGfxRegs1.SCY)
	or a
	jr nz,+
	ld a,$78
	ld (wGenericCutscene.cutsceneTimer),a
	jp incEndingCutsceneSubstate
+
	call decCutsceneTimer
	ret nz
	ld (hl),$04
	ld hl,wGfxRegs1.SCY
	dec (hl)
	ld a,(hl)
	ldh (<hCameraY),a
	ret

@state4:
	call decCutsceneTimer
	ret nz
	ld a,$ff
	ld (wGenericCutscene.cbba),a
	jp incEndingCutsceneSubstate

@state5:
	ld hl,wGenericCutscene.cutsceneTimer
	ld b,$01
	call flashScreen
	ret z
	call disableLcd
	ld a,GFXH_CREDITS_LINKED_WAVING_GOODBYE
	call loadGfxHeader
	ld a,PALH_SEASONS_9f
	call loadPaletteHeader
	call clearDynamicInteractions
	ld b,$03
-
	call getFreeInteractionSlot
	jr nz,+
	ld (hl),INTERAC_cf
	inc l
	dec b
	ld (hl),b
	jr nz,-
+
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,$04
	call fadeinFromWhiteWithDelay
	call incEndingCutsceneSubstate
	ld a,$f0
	ld (wGenericCutscene.cutsceneTimer),a

@seasonsFunc_03_616f:
	xor a
	ldh (<hOamTail),a
	ld a,(wGfxRegs1.SCY)
	cp $60
	jr nc,+
	cpl
	inc a
	ld b,a
	ld a,(wFrameCounter)
	and $01
	jr nz,+
	ld c,a
	ld hl,seasonsOamData_03_6641
	call addSpritesToOam_withOffset
+
	ld a,(wGfxRegs1.SCY)
	cpl
	inc a
	ld b,$c7
	add b
	ld b,a
	ld c,$38
	ld hl,seasonsOamData_03_668a
	push bc
	call addSpritesToOam_withOffset
	pop bc
	ld a,(wGfxRegs1.SCY)
	cp $60
	ret c
	ld hl,seasonsOamData_03_66bf
	jp addSpritesToOam_withOffset

@state6:
	call @seasonsFunc_03_616f
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	ld a,$04
	ld (wGenericCutscene.cutsceneTimer),a
	jp incEndingCutsceneSubstate

@state7:
	ld a,(wGfxRegs1.SCY)
	cp $98
	jr nz,+
	ld a,$f0
	ld (wGenericCutscene.cutsceneTimer),a
	call incEndingCutsceneSubstate
	jr ++
+
	call decCutsceneTimer
	jr nz,++
	ld (hl),$04
	ld hl,wGfxRegs1.SCY
	inc (hl)
	ld a,(hl)
	ldh (<hCameraY),a
	cp $60
	jr nz,++
	call clearDynamicInteractions
	ld a,UNCMP_GFXH_2c
	call loadUncompressedGfxHeader
++
	jp @seasonsFunc_03_616f

@state8:
	call @seasonsFunc_03_616f
	call decCutsceneTimer
	ret nz
	call seasonsFunc_03_646a
	ld a,$03
	ld (wGenericCutscene.endingCutsceneState),a
	ld a,$04
	jp fadeoutToWhiteWithDelay

endgameCutsceneHandler_0a_stage3_seasons:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4
	.dw @state5
	.dw @state6
	.dw @state7
	.dw @state8
	.dw @state9
	.dw @stateA
	.dw @stateB

@state0:
	call checkIsLinkedGame
	call nz,endgameCutsceneHandler_0a_stage2_seasons@seasonsFunc_03_616f
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call disableLcd
	call incEndingCutsceneSubstate
	call seasonsFunc_03_66ed
	call clearDynamicInteractions
	call clearOam
	call checkIsLinkedGame
	jp z,@state0Func0
	ld a,GFXH_CREDITS_LINKED_THE_END
	call loadGfxHeader
	ld a,PALH_SEASONS_aa
	call loadPaletteHeader
.ifdef ROM_COMBO
	ld hl,objectData_seasons.objectData5887
.else
	ld hl,objectData.objectData5887
.endif
	call parseGivenObjectData
	jr +
@state0Func0:
	ld a,GFXH_CREDITS_THE_END
	call loadGfxHeader
	ld a,PALH_SEASONS_a9
	call loadPaletteHeader
+
	ld a,$04
	call loadGfxRegisterStateIndex
	xor a
	ld hl,hCameraY
	ldi (hl),a
	ldi (hl),a
	ldi (hl),a
	ld (hl),a
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$f0
	ld (hl),a
	ld a,SNDCTRL_MEDIUM_FADEOUT
	call playSound
	ld a,$04
	jp fadeinFromWhiteWithDelay

@state1:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
@state1Func0:
	call checkIsLinkedGame
	ret z
	ld hl,wGenericCutscene.cbb4
	ld a,(hl)
	or a
	jr z,+
	dec (hl)
	ret
+
	ld a,SND_WAVE
	call playSound
	call getRandomNumber_noPreserveVars
	and $03
	ld hl,@state1Table0
	rst_addAToHl
	ld a,(hl)
	ld (wGenericCutscene.cbb4),a
	ret
@state1Table0:
	.db $a0 $c8
	.db $10 $f0

@state2:
	call @state1Func0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate

@state3:
	call @state1Func0
	ld hl,wFileIsLinkedGame
	ldi a,(hl)
	add (hl)
	cp $02
	ret z
	ld a,(wKeysJustPressed)
	and (BTN_START|BTN_A|BTN_B)
	ret z
	call incEndingCutsceneSubstate
	jp fadeoutToWhite

@state4:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	ld a,$ff
	ld (wGenericCutscene.cbba),a
	call incEndingCutsceneSubstate
	call disableLcd
.if !defined(ROM_COMBO) || !defined(ENABLE_NEW_GAME_PLUS)
	call bank3.generateGameTransferSecret
	ldh a,(R_SVBK)
	push af
	ld a,:w7d800
	ldh (R_SVBK),a
	ld hl,w7SecretText1
	ld de,w7d800
	ld bc,$1800
-
	ldi a,(hl)
	call copyTextCharacterGfx
	dec b
	jr nz,-
	pop af
	ldh (R_SVBK),a
.endif

	ld a,GFXH_SECRET_FOR_LINKED_GAME
	call loadGfxHeader
	ld a,UNCMP_GFXH_2b
	call loadUncompressedGfxHeader
	ld a,PALH_05
	call loadPaletteHeader
	call checkIsLinkedGame
.if defined(ENABLE_NEW_GAME_PLUS) && defined(ROM_COMBO)
	ld a,GFXH_NEW_GAME_PLUS_BANNER
.else
	ld a,GFXH_HEROS_SECRET_TEXT
.endif
	call nz,loadGfxHeader
	call clearDynamicInteractions
	call clearOam
	ld a,$04
	call loadGfxRegisterStateIndex
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$3c
	call fileSelect_redrawDecorations
.if defined(ENABLE_NEW_GAME_PLUS)
	call checkIsLinkedGame
	jr nz,+
		ld a,MUS_ESSENCE_ROOM
		call playSound
	+
.endif
	jp fadeinFromWhite

@state5:
	call fileSelect_redrawDecorations
	call seasons_decCutsceneTimerUnlessPaletteChanging
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
.if defined(ROM_COMBO) && defined(ENABLE_NEW_GAME_PLUS)
	ld b,$01
.else
	ld b,$3c
	call checkIsLinkedGame
	jr z,+
	ld b,$b4
+
.endif
	ld (hl),b
	jp incEndingCutsceneSubstate

@state6:
	call fileSelect_redrawDecorations
	call decCutsceneTimer
	ret nz
.if !defined(ROM_COMBO) && !defined(ENABLE_NEW_GAME_PLUS)
	call checkIsLinkedGame
	jr nz,+
.endif
	call getFreeInteractionSlot
	jr nz,+
	ld (hl),INTERAC_GAME_COMPLETE_DIALOG
	xor a
	ld (wTmpcfc0.genericCutscene.cfde),a
+
	jp incEndingCutsceneSubstate

@state7:
	call fileSelect_redrawDecorations
.if defined(ROM_COMBO) || defined(ENABLE_NEW_GAME_PLUS)
	ld a,(wTextIsActive)
	or a
	ret nz

	ld a,(wTmpcfc0.genericCutscene.cfde)
	or a
	ret z
.else
	call checkIsLinkedGame
	jr z,+
	ld a,(wKeysJustPressed)
	and BTN_A
	jr nz,++
	ret
+
	ld a,(wTmpcfc0.genericCutscene.cfde)
	or a
	ret z
++
.endif
	call incEndingCutsceneSubstate
	ld a,SNDCTRL_FAST_FADEOUT
	call playSound
	jp fadeoutToWhite

@state8:
	call fileSelect_redrawDecorations
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call checkIsLinkedGame
	jp nz,resetGame
	call disableLcd
	call clearOam
	call incEndingCutsceneSubstate
.ifdef ROM_COMBO
	ld a,GFXH_TO_BE_CONTINUED_SEASONS
.else
	ld a,GFXH_TO_BE_CONTINUED
.endif
	call loadGfxHeader
	ld a,PALH_SEASONS_8f
	call loadPaletteHeader
	call fadeinFromWhite
	ld a,$04
	jp loadGfxRegisterStateIndex

@state9:
	call @state9Func0
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),$b4
	jp incEndingCutsceneSubstate
@state9Func0:
	ld hl,oamData_15_4e0c
	ld e,:oamData_15_4e0c
	ld bc,$3038
	xor a
	ldh (<hOamTail),a
	jp addSpritesFromBankToOam_withOffset

@stateA:
	call @state9Func0
	ld hl,wGenericCutscene.cutsceneTimer
	ld a,(hl)
	or a
	jr z,+
	dec (hl)
	ret
+
	ld a,(wKeysJustPressed)
	and BTN_A
	ret z
	call incEndingCutsceneSubstate
	jp fadeoutToWhite

@stateB:
	call @state9Func0
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	jp resetGame

;;
; Similar to ages' version of this function
;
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

seasonsFunc_03_6405:
	ld a,b
	cp $ff
	ret z
	push bc
	call refreshObjectGfx
	pop bc
	call getEntryFromObjectTable1
	ld d,h
	ld e,l
	call parseGivenObjectData
	xor a
	ld (wTmpcfc0.normal.cfc0),a
	ld a,(wGenericCutscene.cbb4)
	cp $05
	jr z,+
	cp $06
	jr z,++
	cp $07
	jr z,+++
	ret
+
	ld a,$04
	ld b,$03

seasonsFunc_03_642e:
	call seasonsFunc_03_6434
	jp reloadObjectGfx

seasonsFunc_03_6434:
	ld hl,wLoadedObjectGfx
-
	ldi (hl),a
	inc a
	ld (hl),$01
	inc l
	dec b
	jr nz,-
	ret
++
	ld a,$0f
	ld b,$06
	jr seasonsFunc_03_642e
+++
	ld a,$13
	ld b,$02
	jr seasonsFunc_03_642e

seasonsFunc_03_644c:
	ld (wRoomStateModifier),a
	call disableLcd
	call seasonsFunc_03_63eb
	ld a,$02
	jp loadGfxRegisterStateIndex

seasons_decCutsceneTimerUnlessTextActive:
	ld a,(wTextIsActive)
	or a
	ret nz
	jp decCutsceneTimer

seasons_decCutsceneTimerUnlessPaletteChanging:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	jp decCutsceneTimer

seasonsFunc_03_646a:
	ld hl,wGenericCutscene.cutsceneTimer
	ld b,$10
	jp clearMemory

.include "data/seasons/creditsOamData.s"

seasonsFunc_03_66dc:
	ld hl,wLinkHealth
	ld (hl),$04
	ld l,<wInventoryB
	ldi a,(hl)
	ld b,(hl)
	ld hl,wcc1f
	ldi (hl),a
	ld (hl),b
	jp disableActiveRing

seasonsFunc_03_66ed:
	ld hl,wLinkMaxHealth
	ldd a,(hl)
	ld (hl),a
	ld hl,wcc1f
	ldi a,(hl)
	ld b,(hl)
	ld hl,wInventoryB
	ldi (hl),a
	ld (hl),b
	jp enableActiveRing
