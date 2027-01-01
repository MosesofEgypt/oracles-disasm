; ==================================================================================================
; INTERAC_LOST_WOODS_DEKU_SCRUB
; ==================================================================================================
m_InteractionCode $5b
	ld e,$44
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
@state0:
	call interactionInitGraphics
	ld a,$86
	call loadPaletteHeader
	call interactionSetAlwaysUpdateBit
	ld a,>TX_0b00
	call interactionSetHighTextIndex
.if defined(ENABLE_NEW_GAME_PLUS) && defined(RANDOMIZE_NGP_LOST_WOODS_SWORD_PATH)
	call getIsNewGamePlus
	jr z,+
		push bc
		push de
		ld d,$04
		ld bc,wTextSubstitutions
		-
			ld a,$04
			sub d
			ld (wLostWoodsTransitionCounter2),a
			callabaf bank1.getNgpLostWoodsTransitionDir
			add <TX_0b61
			ld (bc),a

			inc bc
			dec d
			jr nz,-
		pop de
		pop bc
	+
.endif
	ld h,d
	ld l,$44
	ld (hl),$01
	ld l,$49
	ld (hl),$04
	ld hl,{SCRIPTS_1}.lostWoodsDekuScrubScript
	call interactionSetScript
@state1:
	call interactionRunScript
	call @func_7f55
	jp interactionAnimateAsNpc
@func_7f55:
	ld e,$79
	ld a,(de)
	rst_jumpTable
	.dw @@var39_00
	.dw @@var39_01
@@var39_00:
	ld h,d
	ld l,$77
	ld a,(hl)
	cp $04
	ret nz
	ld l,$79
	ld (hl),$01
	ld a,$3d
	jp playSound
@@var39_01:
	ret
