.ifdef CONTEXT_SENSITIVE_AUTO_EQUIP
;;
; @param	b		The item to auto-equip or un-equip.
; @param	zflag	Equip item if set. Otherwise unequip.
; @param[out]	zflag	Set if swap occurred.
handleAutoEquipItem_body:
	ld a,b
	push hl
	push af
	ld hl,wMiscSettings+1
.ifdef ENABLE_SETTINGS_MENU
	; only check the flag for items being autoequipped, not restored
	jr nz,+++
		; ensure the flag for this auto-equip item is set
		ld b,$20

		cp ITEM_ROD_OF_SEASONS
		jr z,+
			cp ITEM_HARP
			jr z,+
				srl b
				cp ITEM_SEED_SATCHEL
				jr z,+
					cp ITEM_SHOVEL
					jr z,+
						srl b
		+
		ld a,b
		and (hl)
		jr nz,+++
			pop af
			jr ++
	+++
.endif
		dec hl
		bit 5,(hl)
		ld hl,wInventoryA
		ld b,(hl)
		dec hl
		jr z,+
			ld b,(hl)
			inc hl
		+
		pop af
		push de
		ld d,a
		jr nz,+
			; equipping. only swap if not already equipped
			cp (hl)
			jr z,++++
			cp b
			jr z,++++
				ld a,(wAutoEquipInvSlot)
				cp $ff
				jr nz,++++
					call @swapItemWithInventory
				jr +++
			++++
				or $01
				jr +++
		+
		; unequipping. only swap if it was auto-equipped
		cp (hl)
		jr nz,+++
			ld a,(wAutoEquipInvSlot)
			cp $ff
			jr z,++++
				call @swapItemWithInventory
				ld a,$ff
				ld (wAutoEquipInvSlot),a
				jr +++
		++++
			or $01
		+++
			pop de
	++
	pop hl
	ret

;;
; @param d                 The item to auto-equip or un-equip.
; @param hl                The equipped item slot to swap out
; @param wAutoEquipInvSlot The inventory item slot to swap with.
;                          If this is $ff, it must be searched for.
; @param[out] zflag        Set if swap occurred
@swapItemWithInventory:
	ld a,(wAutoEquipInvSlot)
	cp $ff
	jr nz,+
		call locateItemInInventory
		jr c,++
			or $01
			ret
		++
		ld (wAutoEquipInvSlot),a
	+

	ld a,(wAutoEquipInvSlot)
	ld e,a
	ld d,>wInventoryStorage

	ld a,(de)
.ifndef ONE_HANDED_BIGGORON_SWORD
	cp ITEM_BIGGORON_SWORD
	jr nz,+
		; biggoron sword being equipped. put it in both slots
		ld d,(hl)
		push hl
		ld l,<wInventoryB
		ldi (hl),a
		ld e,(hl)
		ldi (hl),a

		; put the swapped out item in the inventory
		ld a,(wAutoEquipInvSlot)
		ld l,a
		ld h,>wInventoryStorage
		ld (hl),d

		; fix this if unequipping harp/satchel
		ld a,d
		call restoreHarpSeedIndex

		; find a spot to put the other item(if it exists)
		ld a,e
		or a
		jr z,++
			ld d,$00
			call locateItemInInventory
			jr c,++
				or $01
				ret
			++
			ld l,a
			ld (hl),e
		++
		pop hl
		jr @@finish
	+
.endif
	ld d,a
	ld a,(hl)
.ifndef ONE_HANDED_BIGGORON_SWORD
	cp ITEM_BIGGORON_SWORD
	jr nz,+
		; biggoron sword being unequipped. remove from both slots
		push hl
		ld l,<wInventoryB
		xor a
		ldi (hl),a
		ldi (hl),a
		ld a,ITEM_BIGGORON_SWORD
		pop hl
	+
.endif
	call restoreHarpSeedIndex

	ld (hl),d ; pull out item being autoequipped
	ld d,>wInventoryStorage
	ld (de),a ; store item in inventory

@@finish:
	ld hl,(wStatusBarNeedsRefresh)
	set 0,(hl)
	set 1,(hl)
	xor a ; set flag indicating swap occurred
	ret

locateItemInInventory:
	push de
	push hl
	; find d in wInventoryStorage
	ld hl,wInventoryStorage
	ld e,$10
	-
		ldi a,(hl)
		cp d
		jr z,++
			dec e
			jr nz,-
				; failed to find it
				pop hl
				pop de
				scf
				ccf
				ret
		++
	dec l
	ld a,l
	pop hl
	pop de
	scf
	ret

restoreHarpSeedIndex:
	cp ITEM_HARP
	jr nz,++
		; harp being unequipped. restore the previously equipped tune
		push hl
		ld hl,wAutoEquipSubtypeInfo
		ld a,(hl)
		and $03
		jr z,+
			; only set if it was valid
			ld (wSelectedHarpSong),a
			ld a,(hl)
			and $fc
			ld (hl),a
		+
		pop hl
		ld a,ITEM_HARP
	++

	cp ITEM_SEED_SATCHEL
	jr nz,++
		; satchel being unequipped. restore the previously equipped seeds
		push hl
		ld hl,wAutoEquipSubtypeInfo
		ld a,(hl)
		and $e0
		jr z,+
			; only set if it was valid
			swap a
			srl a
			dec a
			ld (wSatchelSelectedSeeds),a
			ld a,(hl)
			and $1f
			ld (hl),a
		+
		pop hl
		ld a,ITEM_SEED_SATCHEL
	++
	ret
.endif

.ifdef ENABLE_RING_REDUX
applyCurseArmorDamageCap:
	; if wearing blue curse, all damage becomes 1/4 heart
	isRingEquipped CURSED_BLUE_RING
	jr nz,+
		; do reduced damage of 1/4 heart
		ld a,$fe
		ret
	+
	ld a,b
	ret

calculateArmorRingModifier:
	push de
	ld de,calculatePowerRingModifier@armorRingModifiers+5
	jr calculatePowerRingModifier@calculateRingModifier

calculatePowerRingModifier:
	push de
	ld de,@powerRingModifiers+5

@calculateRingModifier:
	push bc

	; for each power and armor ring, check if it's equipped and
	; increase or reduce the damage by the associated amount.
	ldbc $06,$00

	-
		ld a,b
		call cpActiveRing
		jr nz,+
			ld a,(de)
			add c
			ld c,a
		+

		; move to next ring
		dec de
		dec b
		jr nz,-

	pop af
	; return the modifier plus the base damage in a
	add c
	pop de
	ret

@armorRingModifiers
	.db POWER_RING_L1_DEF_MOD
	.db POWER_RING_L2_DEF_MOD
	.db POWER_RING_L3_DEF_MOD
	.db ARMOR_RING_L1_DEF_MOD
	.db ARMOR_RING_L2_DEF_MOD
	.db ARMOR_RING_L3_DEF_MOD

@powerRingModifiers
	.db POWER_RING_L1_ATK_MOD
	.db POWER_RING_L2_ATK_MOD
	.db POWER_RING_L3_ATK_MOD
	.db ARMOR_RING_L1_ATK_MOD
	.db ARMOR_RING_L2_ATK_MOD
	.db ARMOR_RING_L3_ATK_MOD

calculateGoldRingDefenseBuff:
	ld e,b
	; we compare the health after it would take this damage
	ld a,(wLinkHealth)

	; need to do this since e is in multiples of 8
	; and wLinkHealth is in multiples of 4
	sra e

	; if link's health is $40 or higher then it can't be
	; taken down to 0 in one hit, so we skip this check.
	cp $40
	jr nc,+++
		; if the health went negative or to 0 and we weren't
		; already at 1/4 heart remaining, we modify the damage
		; to bring down to exactly 1/4 of a heart remaining
		add e
		ld e,$00
		jr z,++
		bit 7,a
		jr z,+++
		++
			ld a,(wLinkHealth)
			cp $01
			jr z,+++
				dec a
				sla a
				xor $ff
				ld b,a
				ret
	+++
	add e

	ld hl,@goldRingDefenseTiers
	-
		cp (hl)
		inc hl
		jr c,++
		jr z,++
			; not at or below this health cutoff.
			; continue trying until we hit the terminator
			inc hl
			jr -
	++
	ld a,(hl)
	add b
	ld b,a
	bit 7,a
	ret nz

	; cap to minimum damage
	ld b,$ff
	ret

@goldRingDefenseTiers:
.rept GOLD_RING_TIER_COUNT index tmpi
	.define NAME_BASE {"GOLD_RING_TIER_{tmpi}"}
	.db {NAME_BASE}_HEALTH_CUTOFF
	.db {NAME_BASE}_DAMAGE_REDUCED
	.undefine NAME_BASE
.endr
	.db $ff, $00; terminator

calculateGoldRingAttackBuff:
	; calculate the gold ring buff
	isRingEquipped GOLD_RING
	ret nz

	; gold ring gives increasing attack with decreasing health
	ld a,(wLinkHealth)
	ld hl,@goldRingAttackTiers
	-
		cp (hl)
		inc hl
		jr c,++
		jr z,++
			; not at or below this health cutoff.
			; continue trying until we hit the terminator
			inc hl
			jr -
	++
	ld a,(hl)
	add b
	ld b,a
	ret

@goldRingAttackTiers:
.rept GOLD_RING_TIER_COUNT index tmpi
	.define NAME_BASE {"GOLD_RING_TIER_{tmpi}"}
	.db {NAME_BASE}_HEALTH_CUTOFF
	.db {NAME_BASE}_DAMAGE_ADDED
	.undefine NAME_BASE
.endr
	.db $ff, $00 ; terminator

fractionOf8Multiply:
	push hl
	push de
	ld a,b
	ld e,c

	; store the number of whole increments of 8 in h
	ld h,a
	srl h
	srl h
	srl h

	; copy the fractional-multiples into l for decrementing
	and $07
	ld l,a

	; store the base as a positive value in d
	ld a,e
	bit 7,a
	jr z,+
		cpl
		inc a
	+
	ld d,a

	ld b,$00
	ld c,b

	; add fractions if there are any
	ld a,l
	or a
	ld a,c
	jr z,+
		-
			add d
			jr nc,++
				inc b
			++
			dec l
			jr nz,-

		; convert the whole multiples into fractions
		srl a
		srl a
		srl a
		ld c,a

		ld a,b
		swap a
		sla a
		and $e0
		or c
		ld c,a

		srl b
		srl b
		srl b
	+

	; add the whole multiples
	ld a,h
	or a
	ld a,c
	jr z,+
		-
			add d
			jr nc,++
				inc b
			++
			dec h
			jr nz,-
		ld c,a
	+

	bit 7,e
	jr z,+
		; fix the sign
		ld a,c
		cpl
		inc a
		ld c,a
		ld a,b
		cpl
		jr nc,++
			inc a
		++
		ld b,a
	+

	pop de
	pop hl
	ret
.endif

.ifdef ENABLE_NEW_GAME_PLUS
getFlaskChargePrice:
	; price of fairy flask charges increases with how many you have
	push de
	push hl
	push af
	ld h,b
	ld l,c
	ld a,(wLifeVialMaxCharges)
	or a
	jr z,+++
		ld d,a
		-
			ld a,l
			add c
			daa
			ld l,a

			ld a,h
			adc b
			daa
			ld h,a
			and $f0
			jr z,++
				; would go over 999
				ld h,$09
				ld l,$99
				jr +++
			++

			ld a,d
			and $0f
			ld a,d
			jr nz,++
				or a
				jr z,+++
					sub $10
					or $0a
			++
			dec a
			ld d,a
			jr nz,-
	+++
	ld b,h
	ld c,l
	pop af
	pop hl
	pop de
	ret

getNgpUpgradeCount:
	push de
	push hl
	ld de,wNgpUncappedUpgradesThisRoom
	ld hl,@ngpUncappedEnemyUpgradeTimes
	jr nc,+
		ld de,wNgpEnemiesUpgradedThisRoom
		ld hl,@ngpEnemyUpgradeTimes
	+
	call getNewGamePlusCycle
	dec a	; NG+0 doesn't have values
	; multiply NG+ cycle by 8
	add a
	add a
	add a
	bit 0,b
	jr z,+
		; strong enemy, so skip the first set of 24 values
		add $18
	+
	rst_addAToHl
	ld a,(de)
	bit 0,b
	jr z,+
		; strong enemy, so grab upper nibble for count
		swap a
	+
	and $0f
	ld c,a
	srl a
	rst_addAToHl
	ld a,(hl)
	; if count is even, use upper nibble as the times
	bit 0,c
	jr nz,+
		swap a
	+
	and $0f
	pop hl
	pop de
	ret

@ngpUncappedEnemyUpgradeTimes:
	; same structure and function as @ngpEnemyUpgradeTimes
	; under the getEnemyUpgradeCount function. the difference
	; is that since this is for respawning objects, the count
	; should be more or less consistent since we're going to
	; loop back around to the beginning once we hit the end
	.db $11 $21 $11 $21 $11 $21 $11 $21; NG+1 enemy
	.db $23 $41 $21 $31 $21 $31 $21 $31; NG+2 enemy
	.db $42 $31 $32 $31 $42 $31 $32 $31; NG+3 enemy

	.db $11 $11 $11 $11 $11 $11 $11 $11; NG+1 projectile
	.db $11 $21 $11 $21 $11 $21 $11 $21; NG+2 projectile
	.db $21 $21 $21 $21 $21 $21 $21 $21; NG+3 projectile

@ngpEnemyUpgradeTimes:
	; dictates how many times an enemy can be upgraded.
	; each set of 8 bytes corresponds to how many times
	; enemies have already been upgraded this screen.

	; each nibble corresponds to one of the 16 times an
	; upgrade occurs per screen. to make it easy to read,
	; the high nibble represents an even numbered count
	; while low nibble represents an odd numbered count.

	; this table is critical to creating variety in how
	; many enemies are upgraded per screen. this helps
	; prevent straight converting a room of red darknuts
	; into a room of a blue/green.

	; to prevent players killing weak enemies to get weak
	; ones to spawn on reloading the room, the low indices
	; should be the highest upgrade counts. these values
	; should approach and reach 0 at higher indices, but
	; take longer to do so on higher NG+ cycles.
	.db $22 $22 $31 $11 $00 $00 $00 $00; NG+1 weak enemy
	.db $33 $22 $23 $22 $11 $11 $00 $00; NG+2 weak enemy
	.db $43 $14 $21 $32 $11 $11 $11 $10; NG+3 weak enemy

	.db $21 $11 $00 $00 $00 $00 $00 $00; NG+1 strong enemy
	.db $21 $22 $10 $00 $00 $00 $00 $00; NG+2 strong enemy
	.db $43 $23 $21 $10 $00 $00 $00 $00; NG+3 strong enemy
.endif

;;
; Loads variables related to each of the 3 files (heart display, etc)
loadFileDisplayVariables:
	ld a,$02
	ldh (<hActiveFileSlot),a
@nextFile:
	call loadFile
	ldh a,(<hActiveFileSlot)
	ld d,FileDisplayStruct.fileLoadResult
	ld e,a
	ld a,e
	swap a
	rrca
	add d
	ld hl,w4FileDisplayVariables
	rst_addAToHl

	ld a,c
	ldi (hl),a
	ld a,(wWhichGame)
	and $01
	xor $01
	ldi (hl),a
.ifdef FILE_MENU_SHOW_CURRENT_HEARTS
	ld a,(wLinkHealth)
	or a
	jr nz,+
		ld a,(wLinkMaxHealth)
		srl a
		and $fc
		cp $0c
		jr nc,++
			ld a,$0c
		++
	+
	ldi (hl),a
	ld a,(wLinkMaxHealth)
.else
	ld a,(wLinkMaxHealth)
	ldi (hl),a
.endif
	ldi (hl),a
	ld a,(wDeathCounter)
	ldi (hl),a
	ld a,(wDeathCounter+1)
	ldi (hl),a
	ld a,(wFileIsLinkedGame)
	ldi (hl),a
.if defined(ROM_COMBO)
	ld a,(wFileIsCompleted)
	and $f3
.else
	ld a,(wFileIsHeroGame)
	add a
	and $02
	ld e,a
	ld a,(wFileIsCompleted)
	and $f1
	or e
.endif
	ldi (hl),a
	ldh a,(<hActiveFileSlot)
	add a
	ld e,a
	add a
	add e
	ld hl,w4NameBuffer
	rst_addAToHl
	ld de,wLinkName
	ld b,$06
	call copyMemoryReverse
	ld hl,hActiveFileSlot
	dec (hl)
	bit 7,(hl)
	jr z,@nextFile
	inc (hl)
	ret

; Each number here corresponds to a value in constants/common/rupeeValues.s.
rupeeValues:
	.dw $0000 ; $00
	.dw $0001 ; $01
	.dw $0002 ; $02
	.dw $0005 ; $03
	.dw $0010 ; $04
	.dw $0020 ; $05
	.dw $0040 ; $06
	.dw $0030 ; $07
	.dw $0060 ; $08
	.dw $0070 ; $09
	.dw $0025 ; $0a
	.dw $0050 ; $0b
	.dw $0100 ; $0c
	.dw $0200 ; $0d
	.dw $0400 ; $0e
	.dw $0150 ; $0f
	.dw $0300 ; $10
	.dw $0500 ; $11
	.dw $0900 ; $12
	.dw $0080 ; $13
	.dw $0999 ; $14
	.dw $1000 ; $15
	.dw $2000 ; $16
	.dw $4000 ; $17

.ifdef DEBUG_FPS_DISPLAY
fpsConversionTable:
.rept 256 index tmpi
	.ifdef DEBUG_FPS_AS_PERCENTAGE
		.define val 100*FPS_INTERVAL/(FPS_INTERVAL+tmpi)
	.else
		.define val FPS_RATE*FPS_INTERVAL/(FPS_INTERVAL+tmpi)
	.endif
	.define ones val#10
	.define tens ((val#100)-ones)/10
	.db (tens*16)|ones
	.undefine val
	.undefine ones
	.undefine tens
.endr
.endif

;;
; Set Link's death respawn point based on the current room / position variables.
setDeathRespawnPoint:
	ld hl,wDeathRespawnBuffer
	ld a,(wActiveGroup)
	ldi (hl),a
	ld a,(wActiveRoom)
	ldi (hl),a
	ld a,(wRoomStateModifier)
	ldi (hl),a
	ld a,(w1Link.direction)
	ldi (hl),a
	ld a,(w1Link.yh)
	ldi (hl),a
	ld a,(w1Link.xh)
	ldi (hl),a
	ld a,(wRememberedCompanionId)
	ldi (hl),a
	ld a,(wRememberedCompanionGroup)
	ldi (hl),a
	ld a,(wRememberedCompanionRoom)
	ldi (hl),a
	ld a,(wLinkObjectIndex)
	ldi (hl),a
	inc l
	ld a,(wRememberedCompanionY)
	ldi (hl),a
	ld a,(wRememberedCompanionX)
	ldi (hl),a
	ret

gfxRegisterStates:
	.db $c3 $00 $00 $c7 $c7 $c7 ; 0x00: DMG mode screen, capcom intro, ...
	.db $c3 $00 $00 $c7 $c7 $c7

	.db $c7 $00 $00 $c7 $c7 $c7 ; 0x01
	.db $00 $00 $00 $c7 $c7 $c7

	.db $ef $f0 $00 $8f $8f $0f ; 0x02: Post-d3 cutscene, twinrova/ganon fight, CUTSCENE_BLACK_TOWER_ESCAPE
	.db $e7 $00 $00 $c7 $c7 $c7

	.db $ef $f0 $00 $10 $c7 $0f ; 0x03
	.db $f7 $f0 $00 $10 $c7 $75

	.db $c7 $00 $00 $c7 $c7 $c7 ; 0x04: titlescreen
	.db $00 $00 $00 $c7 $c7 $c7

	.db $cf $00 $00 $c7 $c7 $c7 ; 0x05
	.db $00 $00 $00 $c7 $c7 $c7

	.db $a7 $00 $b0 $c7 $c7 $1f ; 0x06
	.db $8f $00 $00 $c7 $c7 $c7

	.db $c7 $00 $00 $c7 $c7 $c7 ; 0x07: map screens (both overworld and dungeon)?
	.db $00 $00 $00 $c7 $c7 $c7

	.db $a7 $00 $00 $90 $07 $00 ; 0x08
	.db $a7 $40 $00 $90 $07 $c7

	.db $c7 $70 $00 $c7 $c7 $c7 ; 0x09: temple in intro
	.db $c7 $00 $00 $c7 $c7 $c7

	.db $cf $70 $00 $c7 $c7 $c7 ; 0x0a: scrolling up the tree in the intro
	.db $cf $00 $00 $c7 $c7 $c7

	.db $cf $00 $20 $c7 $c7 $c7 ; 0x0b
	.db $cf $00 $00 $c7 $c7 $c7

	.db $a7 $00 $00 $78 $07 $27 ; 0x0c
	.db $af $f0 $00 $78 $07 $c7

	.db $c7 $10 $30 $c7 $c7 $c7 ; 0x0d
	.db $c7 $00 $00 $c7 $c7 $c7

	.db $e7 $01 $00 $4c $4c $c7 ; 0x0e
	.db $c7 $00 $00 $c7 $c7 $c7

	.db $af $f0 $00 $10 $07 $17 ; 0x0f: ring appraisal menu
	.db $f7 $f0 $00 $10 $c7 $57

	.db $b7 $f0 $00 $10 $07 $1f ; 0x10: ring list menu
	.db $f7 $f0 $00 $10 $c7 $47

	.db $ef $f0 $00 $8f $8f $0f ; 0x11
	.db $e7 $00 $00 $40 $57 $c7

	.db $ef $f0 $00 $8f $8f $0f ; 0x12
	.db $e7 $00 $00 $90 $47 $c7

	.db $e7 $00 $28 $c7 $c7 $c7 ; 0x13
	.db $e7 $00 $28 $c7 $c7 $c7

	.db $ef $f0 $00 $8f $8f $00 ; 0x14
	.db $e7 $00 $00 $c7 $c7 $c7

	.db $e7 $00 $00 $c7 $c7 $c7 ; 0x15
	.db $e7 $00 $00 $c7 $c7 $c7

	.db $ff $30 $00 $60 $07 $18 ; 0x16: farore's secret list
	.db $ff $30 $00 $60 $07 $c7

	.db $ef $00 $00 $90 $07 $00 ; 0x17: intro cinematic screen 1
	.db $e7 $00 $00 $90 $07 $c7

	.db $ef $98 $00 $68 $07 $40 ; 0x18
	.db $ef $98 $00 $68 $07 $c7

	.db $ef $00 $00 $90 $07 $30 ; 0x19
	.db $e7 $98 $00 $60 $07 $c7


.ifdef ENABLE_QUICK_SWAP
quickSwapHeldItems_body:
	ld hl,wInventoryStorage
	ld de,wInventoryB

.ifndef ONE_HANDED_BIGGORON_SWORD
	; if either the first or second items are the
	; biggorons sword, we need to swap both with it
	ld a,(hl)
	cp ITEM_BIGGORON_SWORD
	jp z,@swapToBiggoron

	inc l
	ld a,(hl)
	cp ITEM_BIGGORON_SWORD
	jp z,@swapToBiggoron
	dec l

	ld a,(de)
	cp ITEM_BIGGORON_SWORD
	jp z,@swapFromBiggoron
.endif
	call @swapItems
	inc de
	inc hl

@swapItems:
	ld a,(de)
	ld c,a
	ld a,(hl)
	ld (de),a
	ld (hl),c
	ret

.ifndef ONE_HANDED_BIGGORON_SWORD
@swapFromBiggoron:
	; swap with the overflowed item
	ld a,(wBiggoronSwordOverflowItem)
	inc e
	ld (de),a
	dec e
	xor a
	ld (wBiggoronSwordOverflowItem),a

	call @swapItems
	inc de
	inc hl
	call @swapItems
	ret

@swapToBiggoron:
	xor a
	ld (hl),a

	ld a,(wInventoryB)
	call @putItemInFirstBlankSlot

	ld a,(wInventoryA)
	call @putItemInFirstBlankSlot

	ld a,ITEM_BIGGORON_SWORD
	ld (de),a
	inc e
	ld (de),a
	ret
.endif

;;
; @param a Item to put in a blank slot
@putItemInFirstBlankSlot:
	or a
	ret z

	ld c,a
	ld l,<wInventoryStorage
-
	ld a,<wInventoryStorage+$10
	cp l
	jr nz,+
		; overflowing out of inventory.
		; put in overflow location
		ld a,c
		ld (wBiggoronSwordOverflowItem),a
		ret
	+
	ldi a,(hl)
	or a
	jr nz,-

	; clear this
	xor a
	ld (wBiggoronSwordOverflowItem),a

	dec l
	ld (hl),c
	ret
.endif

.ifdef REDUX_UTIL_FUNCS
;;
; Removes the specified ring from the players ring list and unequips it
;
; @param	b	The ring to remove
;
removeRing:
	push hl
	push bc
	ld a,b
	ld hl,wRingsObtained
	call unsetFlag
	ld a,b

	; remove from primary ring box
	ld hl,wRingBoxContents
	call @removeRingLoop

.ifdef EXTENDED_RING_BOX
	; remove from extended ring box
	ld hl,wRingBoxContentsExt
	call @removeRingLoop
.endif

.ifndef ENABLE_MULTI_RING
	; remove from active ring
	ld hl,(wActiveRing)
	cp (hl)
	jr nz,+
		ld (hl),$ff
	+
.endif
	pop bc
	pop hl
	ret

@removeRingLoop:
	ld b,$05
	-
		cp (hl)
		jr nz,+
			ld (hl),$ff
		+
		inc l
		dec b
		jr nz,-
	ret

.endif

.if defined(ROM_COMBO)
getGlobalFlagForSisterSecret_body:
	; check the sister secret
	ld e,b
	set 7,e
	ld hl,sisterSecretMap
	call lookupKey

	ld e,a
	ld hl,secretToGlobalFlagMap
	call c,lookupKey
	ret c

	; couldn't find the flag
	xor a
	ret

setGlobalFlagForSisterSecret_body:
	ld a,b
	cp GLOBALFLAG_FIRST_AGES_BEGAN_SECRET
	ret c
	cp GLOBALFLAG_DONE_SYMMETRY_SECRET+1
	ret nc

	cp GLOBALFLAG_FIRST_SEASONS_BEGAN_SECRET
	jr nc,+
		add 20
		jr ++
	+
		sub 20
	++
	ld hl,wGlobalFlags
	jp setFlag

sisterSecretMap:
	.db $80|KING_ZORA_SECRET,	$80|CLOCK_SHOP_SECRET
	.db $80|FAIRY_SECRET,		$80|GRAVEYARD_SECRET
	.db $80|TROY_SECRET,		$80|SUBROSIAN_SECRET
	.db $80|PLEN_SECRET,		$80|DIVER_SECRET
	.db $80|LIBRARY_SECRET,		$80|SMITH_SECRET
	.db $80|TOKAY_SECRET,		$80|PIRATE_SECRET
	.db $80|MAMAMU_SECRET,		$80|TEMPLE_SECRET
	.db $80|TINGLE_SECRET,		$80|DEKU_SECRET
	.db $80|ELDER_SECRET, 		$80|BIGGORON_SECRET
	.db $80|SYMMETRY_SECRET,	$80|RUUL_SECRET
	.db $80|CLOCK_SHOP_SECRET,	$80|KING_ZORA_SECRET
	.db $80|GRAVEYARD_SECRET,	$80|FAIRY_SECRET
	.db $80|SUBROSIAN_SECRET,	$80|TROY_SECRET
	.db $80|DIVER_SECRET,		$80|PLEN_SECRET
	.db $80|SMITH_SECRET,		$80|LIBRARY_SECRET
	.db $80|PIRATE_SECRET,		$80|TOKAY_SECRET
	.db $80|TEMPLE_SECRET,		$80|MAMAMU_SECRET
	.db $80|DEKU_SECRET,		$80|TINGLE_SECRET
	.db $80|BIGGORON_SECRET,	$80|ELDER_SECRET
	.db $80|RUUL_SECRET,		$80|SYMMETRY_SECRET
	.db $00 ; terminator

secretToGlobalFlagMap:
	.db $80|KING_ZORA_SECRET,	GLOBALFLAG_BEGAN_KING_ZORA_SECRET
	.db $80|FAIRY_SECRET,		GLOBALFLAG_BEGAN_FAIRY_SECRET
	.db $80|TROY_SECRET,		GLOBALFLAG_BEGAN_TROY_SECRET
	.db $80|PLEN_SECRET,		GLOBALFLAG_BEGAN_PLEN_SECRET
	.db $80|LIBRARY_SECRET,		GLOBALFLAG_BEGAN_LIBRARY_SECRET
	.db $80|TOKAY_SECRET,		GLOBALFLAG_BEGAN_TOKAY_SECRET
	.db $80|MAMAMU_SECRET,		GLOBALFLAG_BEGAN_MAMAMU_SECRET
	.db $80|TINGLE_SECRET,		GLOBALFLAG_BEGAN_TINGLE_SECRET
	.db $80|ELDER_SECRET,		GLOBALFLAG_BEGAN_ELDER_SECRET
	.db $80|SYMMETRY_SECRET,	GLOBALFLAG_BEGAN_SYMMETRY_SECRET
	.db $80|CLOCK_SHOP_SECRET,	GLOBALFLAG_BEGAN_CLOCK_SHOP_SECRET
	.db $80|GRAVEYARD_SECRET,	GLOBALFLAG_BEGAN_GRAVEYARD_SECRET
	.db $80|SUBROSIAN_SECRET,	GLOBALFLAG_BEGAN_SUBROSIAN_SECRET
	.db $80|DIVER_SECRET,		GLOBALFLAG_BEGAN_DIVER_SECRET
	.db $80|SMITH_SECRET,		GLOBALFLAG_BEGAN_SMITH_SECRET
	.db $80|PIRATE_SECRET,		GLOBALFLAG_BEGAN_PIRATE_SECRET
	.db $80|TEMPLE_SECRET,		GLOBALFLAG_BEGAN_TEMPLE_SECRET
	.db $80|DEKU_SECRET,		GLOBALFLAG_BEGAN_DEKU_SECRET
	.db $80|BIGGORON_SECRET,	GLOBALFLAG_BEGAN_BIGGORON_SECRET
	.db $80|RUUL_SECRET,		GLOBALFLAG_BEGAN_RUUL_SECRET
	.db $00
.endif

.ifdef ENABLE_RUMBLE
;;
; @param b Parameter to pass to the rumble operation
; @param c What rumble operation to do
rumbleFunction:
	ld a,c
	rst_jumpTable
	.dw applyRumble
	.dw setRumbleStrength
	.dw setRumbleDuration
	.dw setRumbleDurationIndefinite
	.dw clearRumbleDuration
	.dw disableRumble
	.dw enableRumble

applyRumble:
	ld a,b
	ld hl,wRumbleSettings
	bit 7,(hl)
	jr z,+
		; check that the rumble timer is not zero
		ld a,(hl)
		and $1f
		jr z,+
			; rumble strength works by being turned on for 1, 2, 3, or all
			; frames out of every 4 frame cycle. if the current frame is less
			; than or equal to the strength, the rumble is enabled this frame.
			ld a,(hl)
			swap a
			srl a
			and $03
			inc a
			ld c,a

			ld a,(wFrameCounter)
			and $03

			; decrement the timer every 4 frames
			push af
			jr nz,+++
				ld a,(hl)
				and $1f
				cp $1f
				jr z,+++
					; only decrement if timer isn't $1f
					dec (hl)
			+++
			pop af

			; check if rumble should be on this frame
			cp c
			jr nc,+
				ld a,$08 ; enable rumble
				jr ++
	+
		xor a
	++
	; update the rumble flag(and coincidentally the SRAM bank)
	ld ($4444),a
	ret

setRumbleStrength:
	ld a,b
	and $03
	swap a
	sla a
	ld c,a
	ld a,(wRumbleSettings)
	and $9f
	or c
	ld (wRumbleSettings),a
	ret

setRumbleDuration:
	ld a,b
	and $1f
	cp $1f
	jr nz,+
		ld a,$1e
	+
	ld c,a
	ld a,(wRumbleSettings)
	and $e0
	or c
	ld (wRumbleSettings),a
	ret

setRumbleDurationIndefinite:
	ld a,(wRumbleSettings)
	or $1f
	ld (wRumbleSettings),a
	ret

clearRumbleDuration:
	xor a
	jr setRumbleStrength

disableRumble:
	ld hl,wRumbleSettings
	res 7,(hl)
	ret

enableRumble:
	ld hl,wRumbleSettings
	set 7,(hl)
	ret
.endif