; This code goes right after the cutscene code in bank 3 (shares the same namespace)

.ifdef ROM_COMBO
; adding a copy of these functions so cutscenes can be split across banks
func_6e9a:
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

func_6ed6:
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
; CUTSCENE_BLACK_TOWER_ESCAPE
.ifdef ROM_COMBO
endgameCutsceneHandler_09_ages:
.else
endgameCutsceneHandler_09:
.endif
	ld de,wGenericCutscene.endingCutsceneState
	ld a,(de)
	rst_jumpTable
	.dw endgameCutsceneHandler_09_stage0_ages
	.dw endgameCutsceneHandler_09_stage1_ages


endgameCutsceneHandler_09_stage0_ages:
	call updateStatusBar
	call @runStates
	jp updateAllObjects

@runStates:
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

@state0:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call cutscene_clearCFC0ToCFDF
	call incEndingCutsceneSubstate

	; Outside black tower
	ld bc,ROOM_AGES_176
	call disableLcdAndLoadRoom
	call resetCamera

	ld a,SNDCTRL_FAST_FADEOUT
	call playSound
	call clearAllParentItems
	call dropLinkHeldItem

	ld hl,objectData.objectData_blackTowerEscape_nayruAndRalph
	call parseGivenObjectData
	ld hl,wGenericCutscene.cutsceneTimer
	ld (hl),60

	ld hl,blackTowerEscapeCutscene_doorBlockReplacement
	call cutscene_replaceListOfTiles

	call refreshObjectGfx
	ld a,$02
	call loadGfxRegisterStateIndex
	jp fadeinFromWhiteToRoom

@state1:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	ld (hl),120
	ld l,<wGenericCutscene.cbb6
	ld (hl),$10
	jp incEndingCutsceneSubstate

@state2:
	call decCutsceneTimer
	jr nz,@updateExplosionSoundsAndScreenShake
	ld (hl),60
	jp incEndingCutsceneSubstate

@updateExplosionSoundsAndScreenShake:
	ld hl,wTmpcbb6
	dec (hl)
	ret nz
	ld (hl),$10
	ld a,SND_EXPLOSION
	call playSound
	ld a,$08
	call setScreenShakeCounter
	xor a
	ret

@state3:
	call decCutsceneTimer
	ret nz
	ld (hl),30
	ld bc,TX_1d0a
	call showText
	jp incEndingCutsceneSubstate

@state4:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	ld (hl),120
	ld l,<wGenericCutscene.cbb6
	ld (hl),$10
	jp incEndingCutsceneSubstate

@state5:
	call decCutsceneTimer
	jr nz,@explosions

	ld (hl),40
	call incEndingCutsceneSubstate

	ld hl,w1Link.enabled
	ld (hl),$03
	ld l,<w1Link.yh
	ld (hl),$48
	ld l,<w1Link.xh
	ld (hl),$50
	ld l,<w1Link.direction
	ld (hl),DIR_DOWN

.ifdef ROM_COMBO
	ld hl,blackTowerEscape_simulatedInput1
	ld a,:blackTowerEscape_simulatedInput1
.else
	ld hl,cutscenesBank10.blackTowerEscape_simulatedInput1
	ld a,:cutscenesBank10.blackTowerEscape_simulatedInput1
.endif
	call setSimulatedInputAddress

	ld hl,blackTowerEscapeCutscene_doorOpenReplacement
	jp cutscene_replaceListOfTiles

@explosions:
	call @updateExplosionSoundsAndScreenShake
	ret nz
	call getFreeInteractionSlot
	ret nz
	ld (hl),INTERAC_EXPLOSION_WITH_DEBRIS
	inc l
	inc l
	inc (hl) ; [var03] = $01
	ld a,$01
	ld (wTmpcfc0.genericCutscene.cfd0),a
	ret

@state6:
	call decCutsceneTimer
	jr nz,@explosions
	jp incEndingCutsceneSubstate

@state7:
	; Wait for signal from an object?
	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $04
	ret nz

	call incEndingCutsceneSubstate
	xor a
	ld (wDisabledObjects),a
	ld (wScrollMode),a

.ifdef ROM_COMBO
	ld hl,blackTowerEscape_simulatedInput2
	ld a,:blackTowerEscape_simulatedInput2
.else
	ld hl,cutscenesBank10.blackTowerEscape_simulatedInput2
	ld a,:cutscenesBank10.blackTowerEscape_simulatedInput2
.endif
	jp setSimulatedInputAddress

@state8:
	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $05
	ret nz
	call incEndingCutsceneSubstate
	jp fadeoutToWhite

@state9:
	ld a,(wPaletteThread_mode)
	or a
	ret nz

	call incEndingCutsceneSubstate

	ld bc,ROOM_AGES_165
	call disableLcdAndLoadRoom

	call resetCamera
	ld a,MUS_DISASTER
	call playSound

	ld a,$02
	call loadGfxRegisterStateIndex

	ld hl,objectData.objectData_blackTowerEscape_ambiAndGuards
	call parseGivenObjectData

	ld hl,wTmpcbb3
	ld (hl),30
	jp fadeinFromWhiteToRoom

@stateA:
	call cutscene_decCBB3IfNotFadingOut
	ret nz

	call incEndingCutsceneSubstate

	ld hl,w1Link.enabled
	ld (hl),$03
	ld l,<w1Link.yh
	ld (hl),$88
	ld l,<w1Link.xh
	ld (hl),$50
	ld l,<w1Link.direction
	ld (hl),DIR_UP

.ifdef ROM_COMBO
	ld hl,blackTowerEscape_simulatedInput3
	ld a,:blackTowerEscape_simulatedInput3
.else
	ld hl,cutscenesBank10.blackTowerEscape_simulatedInput3
	ld a,:cutscenesBank10.blackTowerEscape_simulatedInput3
.endif
	call setSimulatedInputAddress
	xor a
	ld (wScrollMode),a
	ret

@stateB:
	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $06
	ret nz
	call incEndingCutsceneSubstate
.ifdef ROM_COMBO
	ld hl,blackTowerEscape_simulatedInput4
	ld a,:blackTowerEscape_simulatedInput4
.else
	ld hl,cutscenesBank10.blackTowerEscape_simulatedInput4
	ld a,:cutscenesBank10.blackTowerEscape_simulatedInput4
.endif
	jp setSimulatedInputAddress

@stateC:
	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $0a
	ret nz
	call incEndingCutsceneSubstate

	; TODO: what is this?
	ld hl,wTmpcfc0.genericCutscene.cfde
	ld (hl),$08
	inc l
	ld (hl),$00

	jp fadeoutToWhite

@stateD:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
.ifdef ROM_COMBO
	callab bank3Cutscenes_3.cutscene_loadRoomObjectSetAndFadein
.else
	call cutscene_loadRoomObjectSetAndFadein
.endif
	xor a
	ld (wTmpcfc0.genericCutscene.cfd1),a
	ld (wTmpcfc0.genericCutscene.cfdf),a
	ld a,$02
	jp loadGfxRegisterStateIndex

@stateE:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	ld hl,wTmpcfc0.genericCutscene.cfdf
	ld a,(hl)
	cp $ff
	ret nz
	xor a

	ldd (hl),a ; wTmpcfc0.genericCutscene.cfdf
	inc (hl) ; wTmpcfc0.genericCutscene.cfde
	ld a,(hl)
	cp $0a
	ld a,$0d
	jr nz,+
	ld a,$0f
+
	ld hl,wGenericCutscene.endingCutsceneSubstate
	ld (hl),a
	jp fadeoutToWhite

@stateF:
	ld a,(wPaletteThread_mode)
	or a
	ret nz

	call incEndingCutsceneSubstate
.ifdef ROM_COMBO
	callab bank3Cutscenes_3.cutscene_loadRoomObjectSetAndFadein
.else
	call cutscene_loadRoomObjectSetAndFadein
.endif

	ld hl,w1Link.enabled
	ld (hl),$03
	ld l,<w1Link.yh
	ld (hl),$48
	ld l,<w1Link.xh
	ld (hl),$60
	ld l,<w1Link.direction

	ld (hl),DIR_UP
	ld a,$0b
	ld (wTmpcfc0.genericCutscene.cfd0),a
	ld a,$02
	jp loadGfxRegisterStateIndex

@state10:
	call checkIsLinkedGame
	jr nz,@@linked

	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $10
	ret nz
	call incEndingCutsceneSubstate
	jp fadeoutToWhite

@@linked:
	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $12
	ret nz
	ld hl,wGenericCutscene.endingCutsceneSubstate
	ld (hl),$14
	ret

@state11:
	ld a,(wPaletteThread_mode)
	or a
	ret nz

	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),60

	ld a,$ff
	ld (wTilesetAnimation),a
	call disableLcd

.ifdef ROM_COMBO
	ld a,GFXH_LINK_WITH_ORACLE_END_SCENE_AGES
.else
	ld a,GFXH_LINK_WITH_ORACLE_END_SCENE
.endif
	call loadGfxHeader
	ld a,PALH_9d
	call loadPaletteHeader

	call cutscene_clearObjects
	call cutscene_resetOamWithSomething2
	ld a,$04
	call loadGfxRegisterStateIndex
	jp fadeinFromWhite

@state12:
	call cutscene_resetOamWithSomething2
	call cutscene_decCBB3IfNotFadingOut
	ret nz

	call incEndingCutsceneSubstate
	ld hl,wMenuDisabled
	ld (hl),$01
	ld hl,wTmpcbb3
	ld (hl),60

	ld bc,TX_1312

@showTextDuringTwinrovaCutscene:
	ld a,TEXTBOXFLAG_NOCOLORS
	ld (wTextboxFlags),a
	jp showText

@state13:
	call cutscene_resetOamWithSomething2
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call cutscene_clearTmpCBB3
	ld a,$01
	ld (wGenericCutscene.endingCutsceneState),a
	jp fadeoutToWhite

@state14:
	ld a,(wTextIsActive)
	rlca
	ret nc
	ld a,(wKeysJustPressed)
	or a
	ret z
	call incEndingCutsceneSubstate
	ld a,$04
	jp fadeoutToWhiteWithDelay

@state15:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	xor a
	ld (wTextIsActive),a
	ld a,CUTSCENE_ZELDA_KIDNAPPED
	ld (wCutsceneTrigger),a
	ret


; Twinrova appears just before credits
endgameCutsceneHandler_09_stage1_ages:
	call @runStates
	jp updateAllObjects

@runStates:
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
	call cutscene_resetOamWithSomething2
	ld a,(wPaletteThread_mode)
	or a
	ret nz

	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),60

	call disableLcd
	call clearOam
.ifdef ROM_COMBO
	ld a,GFXH_LINK_WITH_ORACLE_AND_TWINROVA_END_SCENE_AGES
.else
	ld a,GFXH_LINK_WITH_ORACLE_AND_TWINROVA_END_SCENE
.endif
	call loadGfxHeader
	ld a,PALH_9e
	call loadPaletteHeader
	ld a,$04
	call loadGfxRegisterStateIndex

	ld a,MUS_DISASTER
	call playSound
	jp fadeinFromWhite

@state1:
	ld a,TEXTBOXFLAG_NOCOLORS
	ld (wTextboxFlags),a
	ld a,60
	ld bc,TX_280b
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call incEndingCutsceneSubstate
	ld a,e
	ld (wTmpcbb3),a
	jp showText

@state2:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneSubstate

	ld hl,wTmpcbb5
	ld (hl),$d0

@loadCertainOamData1:
.ifdef ROM_COMBO
	ld hl,oamData_4d05
	ld e,:oamData_4d05
.else
	ld hl,bank16.oamData_4d05
	ld e,:bank16.oamData_4d05
.endif

@loadOamData:
	ld b,$30
	push de
	ld de,wTmpcbb5
	ld a,(de)
	pop de
	ld c,a
	jp cutscene_resetOamWithData

@state3:
	ld hl,wTmpcbb5
	inc (hl)
	jr nz,@loadCertainOamData1
	call clearOam
	ld a,UNCMP_GFXH_0a
	call loadUncompressedGfxHeader
	ld hl,wTmpcbb3
	ld (hl),30
	jp incEndingCutsceneSubstate

@state4:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb5
	ld (hl),$d0

@loadCertainOamData2:
.ifdef ROM_COMBO
	ld hl,oamData_4d9e
	ld e,:oamData_4d9e
.else
	ld hl,bank16.oamData_4d9e
	ld e,:bank16.oamData_4d9e
.endif
	jr @loadOamData

@state5:
	call @loadCertainOamData2
	ld hl,wTmpcbb5
	dec (hl)
	ld a,(hl)
	sub $a0
	ret nz

	ld (wScreenOffsetY),a ; 0
	ld (wScreenOffsetX),a

	ld a,30
	ld (wTmpcbb3),a
	ld (wOpenedMenuType),a ; TODO: ???
	jp incEndingCutsceneSubstate

@state6:
	call @loadCertainOamData2
	call decCutsceneTimer
	ret nz
	ld hl,wTmpcbb3
	ld (hl),20
	ld bc,TX_280c
	call endgameCutsceneHandler_09_stage0_ages@showTextDuringTwinrovaCutscene
	jp incEndingCutsceneSubstate

@state7:
	call @loadCertainOamData2
	call cutscene_decCBB3IfTextNotActive
	ret nz
	xor a
	ld (wOpenedMenuType),a
	dec a
	ld (wTmpcbba),a
	ld a,SND_LIGHTNING
	call playSound
	jp incEndingCutsceneSubstate

@state8:
	call @loadCertainOamData2
	ld hl,wTmpcbb3
	ld b,$02
	call flashScreen
	ret z

	; Time to load twinrova's face graphics?

	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),30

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
	ld a,GFXH_TWINROVA_CLOSEUP_AGES
.else
	ld a,GFXH_TWINROVA_CLOSEUP
.endif
	call loadGfxHeader
	ld a,PALH_9c
	call loadPaletteHeader
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,SND_LIGHTNING
	call playSound
	jp clearPaletteFadeVariablesAndRefreshPalettes

@state9:
	call decCutsceneTimer
	ret nz
	ld a,CUTSCENE_CREDITS
	ld (wCutsceneIndex),a
	call cutscene_clearTmpCBB3
	ld hl,wRoomLayout
	ld bc,$00c0
	call clearMemoryBc
	ld hl,wRoomCollisions
	ld bc,$00c0
	call clearMemoryBc
	ldh (<hCameraY),a
	ldh (<hCameraX),a
	ld hl,wTmpcbb3
	ld (hl),60
	ld a,$03
	jp fadeoutToBlackWithDelay

;;
; CUTSCENE_FLAME_OF_DESPAIR
.if defined(ROM_COMBO)
endgameCutsceneHandler_20_ages:
.else
endgameCutsceneHandler_20:
.endif
	call @runStates
	jp updateAllObjects

@runStates:
	ld de,wGenericCutscene.endingCutsceneState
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

@state0:
	ld a,$0b
	ld (wTmpcfc0.genericCutscene.cfde),a
.ifdef ROM_COMBO
	callab bank3Cutscenes_3.cutscene_loadRoomObjectSetAndFadein
.else
	call cutscene_loadRoomObjectSetAndFadein
.endif
	call hideStatusBar
	ld a,PALH_ac
	call loadPaletteHeader
	xor a
	ld (wPaletteThread_mode),a
	call clearFadingPalettes2
	ld hl,wTmpcbb3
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
	jp incEndingCutsceneState

@state1:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneState
	ld hl,wTmpcbb3
	ld (hl),$28
	ld a,TEXTBOXFLAG_ALTPALETTE1
	ld (wTextboxFlags),a
	ld bc,TX_2825
	jp showText

@state2:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneState
	ld a,$20
	ld hl,wTmpcbb3
	ldi (hl),a
	xor a
	ld (hl),a
	ret

@state3:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	ld hl,wTmpcbb3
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
	ld hl,@table_5932
	rst_addAToHl
	ld a,(hl)
	or a
	ld b,a
	jr nz,@func_5920
	call fadeinFromBlack
	ld a,$01
	ld (wDirtyFadeSprPalettes),a
	ld (wFadeSprPaletteSources),a
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld a,MUS_ROOM_OF_RITES
	call playSound
	jp incEndingCutsceneState
;;
; @param	b	values in @table_5932 one at a time
@func_5920:
	call fastFadeinFromBlack
	ld a,b
	ld (wDirtyFadeSprPalettes),a
	ld (wFadeSprPaletteSources),a
	xor a
	ld (wDirtyFadeBgPalettes),a
	ld (wFadeBgPaletteSources),a
	ret
@table_5932:
	.db $40 $10 $80 $28 $06
	.db $00

@state4:
	ld e,$28
	ld bc,TX_2826
	call @func_5943
	jp cutscene_decCBB3IfNotFadingOut_incState_setCBB3_showText

@func_5943:
	ld a,TEXTBOXFLAG_DONTCHECKPOSITION
	ld (wTextboxFlags),a
	ld a,$03
	ld (wTextboxPosition),a
	ret

@state5:
	ld e,$28
	ld bc,TX_2827
@func_5953:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneState
	ld hl,wTmpcbb3
	ld (hl),e
	call @func_5943
	jp showText

@state6:
	ld e,$3c
	ld bc,TX_2828
	jr @func_5953

@state7:
	ld e,$b4
@func_596d:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneState
	ld hl,wTmpcbb3
	ld (hl),e
	ret

@state8:
	call @func_5995
	call cutscene_rumbleSoundWhenFrameCounterLowerNibbleIs0
	call decCutsceneTimer
	ret nz
	ld a,SNDCTRL_STOPSFX
	call playSound
	ld a,SNDCTRL_MEDIUM_FADEOUT
	call playSound
	call incEndingCutsceneState
	ld a,$04
	jp fadeoutToWhiteWithDelay
@func_5995:
	ld hl,wGfxRegs1.SCY
	ldh a,(<hCameraY)
	ldi (hl),a
	ldh a,(<hCameraX)
	ldi (hl),a
	ld hl,@table_59ab
	ld de,wGfxRegs1.SCY
	call @func_59b3
	inc de
	jp @func_59b3
@table_59ab:
	.db $ff $01 $00 $01
	.db $00 $00 $ff $00
@func_59b3:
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

@state9:
	call @func_5995
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneState
	ld a,$0c
	ld (wTmpcfc0.genericCutscene.cfde),a
.ifdef ROM_COMBO
	callab bank3Cutscenes_3.cutscene_loadRoomObjectSetAndFadein
.else
	call cutscene_loadRoomObjectSetAndFadein
.endif
	ld hl,w1Link.enabled
	ld (hl),$03
	ld l,<w1Link.yh
	ld (hl),$48
	ld l,<w1Link.xh
	ld (hl),$60
	ld l,<w1Link.direction
	ld (hl),DIR_UP
	ld a,$81
	ld (wDisabledObjects),a
	ld (wMenuDisabled),a
	call cutscene_clearCFC0ToCFDF
	call showStatusBar
	ld a,SNDCTRL_STOPSFX
	call playSound
	ld a,SNDCTRL_STOPMUSIC
	call playSound
	ld a,$02
	jp loadGfxRegisterStateIndex

@stateA:
	call updateStatusBar
	ld a,(wTmpcfc0.genericCutscene.cfd0)
	cp $01
	ret nz
	call incEndingCutsceneState
	ld c,$40
	ld a,$29
	call giveTreasure
	ld a,$08
	call setLinkIDOverride
	ld l,<w1Link.subid
	ld (hl),$0c
	ld hl,wTmpcbb3
	ld (hl),$5a
	ld a,MUS_PRECREDITS
	jp playSound

@stateB:
	call updateStatusBar
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneState
	ld hl,wTmpcbb3
	ld (hl),$b4
	ld bc,$4860
	ld a,$ff
	jp createEnergySwirlGoingOut

@stateC:
	call updateStatusBar
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneState
	ld hl,wTmpcbb3
	ld (hl),$3c
	jp fadeoutToWhite

@stateD:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call incEndingCutsceneState
	call disableLcd
	call clearOam
	call clearScreenVariablesAndWramBank1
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
	call getFreeInteractionSlot
	jr nz,+
	ld (hl),INTERAC_NAYRU
	inc l
	ld (hl),$12
	call getFreeInteractionSlot
	jr nz,+
	ld (hl),INTERAC_DIN
	inc l
	ld (hl),$02
+
	ld a,$02
	ld (wOpenedMenuType),a
	call func_6e9a
	ld a,$02
	call func_6ed6
	ld hl,wTmpcbb3
	ld (hl),$1e
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,$10
	ldh (<hCameraY),a
	xor a
	ldh (<hCameraX),a
	ld a,$00
	ld (wScrollMode),a
	ld bc,TX_1d1a
	jp showText

@stateE:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneState
	ld b,$04
@func_5ac2:
	call fadeinFromWhite
	ld a,b
	ld (wDirtyFadeSprPalettes),a
	ld (wFadeSprPaletteSources),a
	xor a
	ld (wDirtyFadeBgPalettes),a
	ld (wFadeBgPaletteSources),a
	ld hl,wTmpcbb3
	ld (hl),$3c
	ret

@stateF:
	ld e,$1e
	ld bc,TX_1d1b
	jp cutscene_decCBB3IfNotFadingOut_incState_setCBB3_showText

@state10:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneState
	ld b,$12
	jp @func_5ac2

@state11:
	ld e,$1e
	ld bc,TX_1d1c
	jp cutscene_decCBB3IfNotFadingOut_incState_setCBB3_showText

@state12:
	ld e,$3c
	jp @func_596d

@state13:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneState
	ld hl,wTmpcbb3
	ld (hl),$f0
	ld a,$ff
	ld bc,$4850
	jp createEnergySwirlGoingOut

@state14:
	call decCutsceneTimer
	ret nz
	ld hl,wTmpcbb3
	ld (hl),$5a
	call fadeoutToWhite
	ld a,$fc
	ld (wDirtyFadeBgPalettes),a
	ld (wFadeBgPaletteSources),a
	jp incEndingCutsceneState

@state15:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call incEndingCutsceneState
	call clearDynamicInteractions
	call clearParts
	call clearOam
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld bc,TX_1d1d
	jp showTextNonExitable

@state16:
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
	ld a,SNDCTRL_FAST_FADEOUT
	call playSound
	ld hl,@warpDest
	jp setWarpDestVariables

@warpDest:
	m_HardcodedWarpA ROOM_AGES_5f4, $0f, $57, $03


;;
; CUTSCENE_ROOM_OF_RITES_COLLAPSE
.ifdef ROM_COMBO
endgameCutsceneHandler_0f_ages:
.else
endgameCutsceneHandler_0f:
.endif
	ld de,wMapMenu.drawWarpDestinations
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1

@state0:
	call updateStatusBar
	call @@runSubstates
	jp updateAllObjects

@@runSubstates:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @@substate0
	.dw @@substate1
	.dw @@substate2
	.dw @@substate3
	.dw @@substate4
	.dw @@substate5
	.dw @@substate6
	.dw @@substate7
	.dw @@substate8
	.dw @@substate9
	.dw @@substateA
	.dw @@substateB
	.dw @@substateC
	.dw @@substateD

@@substate0:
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
	ld hl,wTmpcbb3
	ld (hl),$0a
	ret
@@substate1:
	call decCutsceneTimer
	ret nz
	ld hl,wTmpcbb3
	ld (hl),$1e
	ld a,SNDCTRL_STOPMUSIC
	call playSound
	jp incEndingCutsceneSubstate
@@substate2:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$96
	jp @@func_5cb0
@@substate3:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld a,SNDCTRL_STOPSFX
	call playSound
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld bc,TX_3d0e
	jp showText
@@substate4:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneSubstate
	ld a,MUS_DISASTER
	call playSound
	ld hl,wTmpcbb3
	ld (hl),$3c
	jp @@func_5cb0
@@substate5:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	ld hl,wTmpcbb3
	ld (hl),$5a
	jp incEndingCutsceneSubstate
@@substate6:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld a,SNDCTRL_STOPSFX
	jp playSound
@@substate7:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld bc,TX_3d0f
	jp showText
@@substate8:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$68
	inc hl
	ld (hl),$01
	jp @@func_5cb7
@@substate9:
	ld hl,wTmpcbb3
	call decHlRef16WithCap
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld bc,TX_0563
	jp showText
@@substateA:
	ld e,$1e
	jp cutscene_incCutsceneSubstatesetCBB3whenCBB3is0
@@substateB:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	call @@func_5cb0
	ld a,$8c
	ld (wTmpcbb3),a
	ld a,$ff
	ld bc,$4478
	jp createEnergySwirlGoingOut
@@substateC:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$3c
	jp @@func_5cb0
@@substateD:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneState
	inc l
	xor a
	ld (hl),a
	ld a,$03
	jp fadeoutToWhiteWithDelay
@@func_5cb0:
	call getFreePartSlot
	ret nz
	ld (hl),PART_ROOM_OF_RITES_FALLING_BOULDER
	ret
@@func_5cb7:
	call getFreeInteractionSlot
	ret nz
	ld (hl),INTERAC_MAKU_CONFETTI
	ret

@state1:
	call updateStatusBar
	call @@runSubstates
	jp updateAllObjects

@@runSubstates:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @@substate0
	.dw @@substate1
	.dw @@substate2
	.dw @@substate3
	.dw @@substate4
	.dw @@substate5
	.dw @@substate6
	.dw @@substate7
	.dw @@substate8
	.dw @@substate9
	.dw @@substateA
@@substate0:
	call cutscene_setScreenShakeCounterTo4RumbleAt0
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	ld a,$11
	ld (wTmpcfc0.genericCutscene.cfde),a
.ifdef ROM_COMBO
	callab bank3Cutscenes_3.cutscene_loadRoomObjectSetAndFadein
.else
	call cutscene_loadRoomObjectSetAndFadein
.endif
	ld a,$04
	ld b,$02
	call cutscene_loadAObjectGfxBTimes_andReload
	ld a,SNDCTRL_STOPSFX
	call playSound
	ld a,SNDCTRL_FAST_FADEOUT
	call playSound
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld a,$02
	jp loadGfxRegisterStateIndex
@@substate1:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call incEndingCutsceneSubstate
	ld a,$3c
	ld (wTmpcbb3),a
	ld a,$64
	ld bc,$4850
	jp createEnergySwirlGoingIn
@@substate2:
	call decCutsceneTimer
	ret nz
	xor a
	ld (wTmpcbb3),a
	dec a
	ld (wTmpcbba),a
	jp incEndingCutsceneSubstate
@@substate3:
	ld hl,wTmpcbb3
	ld b,$01
	call flashScreen
	ret z
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld a,$01
	ld (wTmpcfc0.normal.cfc0),a
	ld a,$03
	jp fadeinFromWhiteWithDelay
@@substate4:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call refreshObjectGfx
	ld a,$04
	ld b,$02
	call cutscene_loadAObjectGfxBTimes
	ld a,MUS_CREDITS_1
	call playSound
	ld hl,wTmpcbb3
	ld (hl),$3c
	jp incEndingCutsceneSubstate
@@substate5:
	call decCutsceneTimer
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$1e
	ret
@@substate6:
	call decCutsceneTimer
	ret nz
	call refreshObjectGfx
	ld a,$04
	ld b,$02
	call cutscene_loadAObjectGfxBTimes
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld hl,wTmpcfc0.normal.cfc0
	ld (hl),$02
	jp incEndingCutsceneSubstate
@@substate7:
	ld a,(wTmpcfc0.normal.cfc0)
	cp $09
	ret nz
	call incEndingCutsceneSubstate
	ld a,$03
	jp fadeoutToWhiteWithDelay
@@substate8:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	call disableLcd
	call clearScreenVariablesAndWramBank1
	call hideStatusBar
.ifdef ROM_COMBO
	ld a,GFXH_SCENE_CREDITS_MAKUTREE_AGES
.else
	ld a,GFXH_SCENE_CREDITS_MAKUTREE
.endif
	call loadGfxHeader
	ld a,PALH_c9
	call loadPaletteHeader
	ld hl,wTmpcbb3
	ld (hl),$f0
	ld a,$04
	call loadGfxRegisterStateIndex
	call cutscene_resetOamWithSomething1
	ld a,$03
	jp fadeinFromWhiteWithDelay
@@substate9:
	call cutscene_resetOamWithSomething1
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$10
	ld a,$03
	jp fadeoutToBlackWithDelay
@@substateA:
	call cutscene_resetOamWithSomething1
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	ld a,CUTSCENE_CREDITS
	ld (wCutsceneIndex),a
	call cutscene_clearTmpCBB3
	ld hl,wRoomLayout
	ld bc,$00c0
	call clearMemoryBc
	ld hl,wRoomCollisions
	ld bc,$00c0
	call clearMemoryBc
	xor a
	ldh (<hCameraY),a
	ldh (<hCameraX),a
	ld hl,wTmpcbb3
	ld (hl),$3c
	ld a,SNDCTRL_MEDIUM_FADEOUT
	jp playSound

;;
; CUTSCENE_CREDITS
.ifdef ROM_COMBO
endgameCutsceneHandler_0a_ages:
.else
endgameCutsceneHandler_0a:
.endif
	call @runStates
	jp creditsUpdateAllObjects

@runStates:
	ld de,wMapMenu.drawWarpDestinations
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
@state0:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @@substate0
	.dw @@substate1
	.dw @@substate2
@@substate0:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call func_60e0
	call incEndingCutsceneSubstate
	call clearOam
	ld hl,wTmpcbb3
	ld (hl),$b4
	inc hl
	ld (hl),$00
	ld hl,wGfxRegs1.LCDC
	set 3,(hl)
	ld a,MUS_CREDITS_2
	jp playSound
@@substate1:
	ld hl,wTmpcbb3
	call decHlRef16WithCap
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),$48
	inc hl
	ld (hl),$03
	ld a,PALH_04
	call loadPaletteHeader
	ld a,$06
	jp fadeinFromBlackWithDelay
@@substate2:
	ld hl,wTmpcbb3
	call decHlRef16WithCap
	ret nz
	call incEndingCutsceneState
	inc l
	ld (hl),a
	ld b,$00
	call checkIsLinkedGame
	jr z,+
	ld b,$04
+
	ld hl,wTmpcfc0.genericCutscene.cfde
	ld (hl),b
	inc l
	ld (hl),$00
	jp fadeoutToWhite

@state1:
	ld de,wGenericCutscene.endingCutsceneSubstate
	ld a,(de)
	rst_jumpTable
	.dw @@substate0
	.dw @@substate1
	.dw @@substate2
	.dw @@substate3
	.dw @@substate4
@@substate0:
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
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ld c,a
	call cutscene_clearCFC0ToCFDF
	ld a,c
	ld (wTmpcfc0.genericCutscene.cfde),a
	cp $04
	jr nc,+
	ld hl,@@table_5f1c
	rst_addDoubleIndex
	ld b,(hl)
	inc hl
	ld c,(hl)
	ld a,$00
	call forceLoadRoom
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ld hl,@@table_5f24
	rst_addAToHl
	ldi a,(hl)
	call loadUncompressedGfxHeader
+
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ld hl,@@creditsSceneGfxHeaders
	rst_addAToHl
	ld a,(hl)
	call loadGfxHeader
	ld a,PALH_0f
	call loadPaletteHeader
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ld b,$ff
	or a
	jr z,+
	cp $07
	jr z,+
	ld b,$01
+
	ld c,a
	ld a,b
	ld (wTilesetAnimation),a
	call loadAnimationData
	ld a,c
	ld hl,@@table_5f28
	rst_addAToHl
	ldi a,(hl)
	call loadPaletteHeader
	call reloadObjectGfx
	ld a,$01
	ld (wScrollMode),a
	xor a
	ldh (<hCameraX),a
	ld hl,wTmpcfc0.genericCutscene.cfde
	ld b,(hl)
	call cutscene_parseObjectData_andLoadObjectGfx
	ld a,$04
	call loadGfxRegisterStateIndex
	jp fadeinFromWhite

@@table_5f1c:
	dwbe ROOM_AGES_038
	dwbe ROOM_AGES_03a
	dwbe ROOM_AGES_04a
	dwbe ROOM_AGES_116

@@table_5f24:
	.db UNCMP_GFXH_2d
	.db UNCMP_GFXH_0f
	.db UNCMP_GFXH_2d
	.db UNCMP_GFXH_0f

@@table_5f28:
.if defined(ROM_COMBO)
	.db PALH_TILESET_MAKU_TREE_AGES
.else
	.db PALH_TILESET_MAKU_TREE
.endif
	.db PALH_TILESET_FOREST_OF_TIME
	.db PALH_TILESET_FOREST_OF_TIME
	.db PALH_TILESET_AMBIS_PALACE_OUTSIDE
	.db PALH_ca
	.db PALH_ca
	.db PALH_ca
	.db PALH_ae

@@creditsSceneGfxHeaders:
.if defined(ROM_COMBO)
	.db GFXH_CREDITS_SCENE1_AGES
	.db GFXH_CREDITS_SCENE2_AGES
	.db GFXH_CREDITS_SCENE3_AGES
	.db GFXH_CREDITS_SCENE4_AGES
	.db GFXH_CREDITS_LINKED_SCENE1_AGES
	.db GFXH_CREDITS_LINKED_SCENE2_AGES
	.db GFXH_CREDITS_LINKED_SCENE3_AGES
	.db GFXH_CREDITS_LINKED_SCENE4_AGES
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

@@substate1:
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
@@substate2:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	call incEndingCutsceneSubstate
	call disableLcd
	call clearWramBank1
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ld hl,@@creditsImageGfxHeaders
	rst_addAToHl
	ld a,(hl)
	call loadGfxHeader
	ld hl,wTmpcbb3
	ld (hl),$5a
	ld a,PALH_a1
	call loadPaletteHeader
	ld a,$04
	call loadGfxRegisterStateIndex
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ld hl,@@table_5f81
	rst_addAToHl
	ld a,(hl)
	ld (wGfxRegs1.SCX),a
	ld a,$10
	ldh (<hCameraX),a
	xor a
	ld (wTmpcfc0.genericCutscene.cfdf),a
	jp fadeinFromWhite

@@creditsImageGfxHeaders:
.if defined(ROM_COMBO)
	.db GFXH_CREDITS_IMAGE1_AGES
	.db GFXH_CREDITS_IMAGE2_AGES
	.db GFXH_CREDITS_IMAGE3_AGES
	.db GFXH_CREDITS_IMAGE4_AGES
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

@@table_5f81:
	.db $00 $d0 $00 $d0
	.db $00 $d0 $00 $d0
@@substate3:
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
	ld a,(wTmpcfc0.genericCutscene.cfde)
	ldi (hl),a
	ld (hl),$00
	ret
@@substate4:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	xor a
	ldh (<hOamTail),a
	ld a,(wTmpcfc0.genericCutscene.cfdf)
	or a
	ret z
	ld b,$03
	call checkIsLinkedGame
	jr z,+
	ld b,$07
+
	ld hl,wTmpcfc0.genericCutscene.cfde
	ld a,(hl)
	cp b
	jr nc,@@func_5fc7
	inc (hl)
	xor a
	ld (wGenericCutscene.endingCutsceneSubstate),a
	jr ++
@@func_5fc7:
	call cutscene_clearTmpCBB3
	call cutscene_clearCFC0ToCFDF
	ld a,$02
	ld (wGenericCutscene.endingCutsceneState),a
++
	jp fadeoutToWhite

@state2:
.ifdef ROM_COMBO
	jp agesFunc_10_70f6
.else
	jpab cutscenesBank10.agesFunc_10_70f6
.endif

@state3:
.ifdef ROM_COMBO
	jp agesFunc_10_7298
.else
	jpab cutscenesBank10.agesFunc_10_7298
.endif

;;
; Called from disableLcdAndLoadRoom in bank 0.
;
.ifdef ROM_COMBO
disableLcdAndLoadRoom_body_ages:
.else
disableLcdAndLoadRoom_body:
.endif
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
	call initializeVramMaps
	call loadScreenMusicAndSetRoomPack
	call loadTilesetData
	call loadTilesetGraphics
	call func_131f
	ld a,$01
	ld (wScrollMode),a
	call loadCommonGraphics
	call clearOam
	ld a,$10
	ldh (<hOamTail),a
	ret

cutscene_parseObjectData_andLoadObjectGfx:
	call getEntryFromObjectTable1
	call parseGivenObjectData
	call refreshObjectGfx
	jp cutsceneFunc_6026

cutsceneFunc_6026:
	ld a,(wTmpcfc0.genericCutscene.cfde)
	cp $00
	jr z,cutscene_load_04_ObjectGfx2Times_andReload
	cp $01
	jr z,cutscene_load_26_ObjectGfx2Times_andReload
	cp $02
	jr z,cutscene_load_24_ObjectGfx2Times_andReload
	cp $04
	jr z,cutscene_load_26_ObjectGfx2Times_andReload
	ret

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

cutscene_load_24_ObjectGfx2Times_andReload:
	ld a,$24
	ld b,$02
	jr cutscene_loadAObjectGfxBTimes_andReload
cutscene_load_26_ObjectGfx2Times_andReload:
	ld a,$26
	ld b,$02
	jr cutscene_loadAObjectGfxBTimes_andReload
cutscene_load_04_ObjectGfx2Times_andReload:
	ld a,$04
	ld b,$02

cutscene_loadAObjectGfxBTimes_andReload:
	call cutscene_loadAObjectGfxBTimes
	jp reloadObjectGfx

cutscene_incCutsceneSubstatesetCBB3whenCBB3is0:
	call cutscene_decCBB3IfTextNotActive
	ret nz
	call incEndingCutsceneSubstate
	ld hl,wTmpcbb3
	ld (hl),e
	ret

;;
cutscene_decCBB3IfTextNotActive:
	ld a,(wTextIsActive)
	or a
	ret nz
	jp decCutsceneTimer

;;
cutscene_decCBB3IfNotFadingOut:
	ld a,(wPaletteThread_mode)
	or a
	ret nz
	jp decCutsceneTimer


cutscene_decCBB3IfNotFadingOut_incState_setCBB3_showText:
	call cutscene_decCBB3IfNotFadingOut
	ret nz
	call incEndingCutsceneState
	ld a,e
	ld (wTmpcbb3),a
	jp showText

;;
cutscene_clearTmpCBB3:
	ld hl,wTmpcbb3
	ld b,$10
	jp clearMemory

;;
cutscene_clearCFC0ToCFDF:
	ld b,$20
	ld hl,wTmpcfc0.normal.cfc0
	jp clearMemory

cutscene_setScreenShakeCounterTo4RumbleAt0:
	ld a,$04
	call setScreenShakeCounter
cutscene_rumbleSoundWhenFrameCounterLowerNibbleIs0:
	ld a,(wFrameCounter)
	and $0f
	ld a,SND_RUMBLE2
	jp z,playSound
	ret


;;
cutscene_resetOamWithSomething1:
.ifdef ROM_COMBO
	ld hl,oamData_4f73
	ld e,:oamData_4f73
.else
	ld hl,bank16.oamData_4f73
	ld e,:bank16.oamData_4f73
.endif
	ld bc,$3038
	jr cutscene_resetOamWithData

;;
cutscene_resetOamWithSomething2:
.ifdef ROM_COMBO
	ld hl,oamData_4e37
	ld e,:oamData_4e37
.else
	ld hl,bank16.oamData_4e37
	ld e,:bank16.oamData_4e37
.endif
	ld bc,$3038

;;
; @param	bc	Sprite offset
; @param	hl	OAM data to load
cutscene_resetOamWithData:
	xor a
	ldh (<hOamTail),a
	jp addSpritesFromBankToOam_withOffset

;;
; @param	hl	List of tiles (see below for example of format)
cutscene_replaceListOfTiles:
	ld b,(hl)
	inc hl
@loop:
	ld c,(hl)
	inc hl
	ldi a,(hl)
	push bc
	push hl
	call setTile
	pop hl
	pop bc
	dec b
	jr nz,@loop
	ret

blackTowerEscapeCutscene_doorBlockReplacement:
	.db $04     ; # of entries
	.db $44 $83 ; Position, New Tile Value
	.db $45 $83
	.db $54 $83
	.db $55 $83

blackTowerEscapeCutscene_doorOpenReplacement:
	.db $04
	.db $44 $df
	.db $45 $ed
	.db $54 $80
	.db $55 $80

;;
func_60e0:
	ld hl,wLinkHealth
	ld (hl),$04
	ld l,<wInventoryB
	ldi a,(hl)
	ld b,(hl)
	ld hl,wcde3
	ldi (hl),a
	ld (hl),b
	jp disableActiveRing

;;
func_60f1:
	ld hl,wLinkMaxHealth
	ldd a,(hl)
	ld (hl),a
	ld hl,wcde3
	ldi a,(hl)
	ld b,(hl)
	ld hl,wInventoryB
	ldi (hl),a
	ld (hl),b
	jp enableActiveRing
