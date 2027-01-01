; ==================================================================================================
; PART_SEED_ON_TREE
; ==================================================================================================
m_PartCode $10
	jr z,@normalStatus
	cp PARTSTATUS_DEAD
	jp z,@dead

	; PARTSTATUS_JUST_HIT
	ld e,Part.state
	ld a,$02
	ld (de),a

@normalStatus:
	ld e,Part.state
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1
	.dw @state2
	.dw @state3
	.dw @state4

@state0:
	ld a,$01
	ld (de),a ; [state]

	ld e,Part.subid
	ld a,(de)
	ld hl,@oamData
	rst_addDoubleIndex
	ld e,Part.oamTileIndexBase
	ld a,(de)
	add (hl)
	ld (de),a ; [oamTileIndexBase]
	inc hl
	dec e
	ld a,(hl)
	ld (de),a ; [oamFlags]
	dec e
	ld (de),a ; [oamFlagsBackup]

	ld a,$01
	call partSetAnimation
	jp objectSetVisiblec3

@oamData:
	.db $12 $02
	.db $14 $03
	.db $16 $01
	.db $18 $01
	.db $1a $00

@state1:
	ret

@state2:
	ret

@state3:
	call objectCheckCollidedWithLink_notDeadAndNotGrabbing
	jr c,@giveToLink

	call objectApplySpeed
	ld c,$20
	call objectUpdateSpeedZAndBounce
	ret nc

@giveToLink:
	ld h,d
	ld l,Part.state
	ld (hl),$04
	inc l
	ld (hl),$00
	ret

@state4:
	ld e,Part.substate
	ld a,(de)
	rst_jumpTable
	.dw @substate0
	.dw @substate1

@substate0:
	ld e,Part.subid
	ld a,(de)
	ld l,a
	add TREASURE_EMBER_SEEDS
	call checkTreasureObtained
	jr c,@giveSeedAndSomething

	; First time getting this seed type
	ld e,Part.substate
	ld a,$01
	ld (de),a

	ld a,l ; [subid]
	ld hl,@textIndices
	rst_addAToHl
	ld c,(hl)
	ld b,>TX_0000
	call showText
	jr @giveSeed

@textIndices:
.if defined(ROM_COMBO)
	.db <TX_0090
.else
	.db <TX_0029
.endif
	.db <TX_0029
	.db <TX_002b
	.db <TX_002c
	.db <TX_002a

@getSeedCount:
	ld c,$06
.ifdef ENABLE_RING_REDUX
	ld e,c
	isRingEquipped GREEN_JOY_RING
	ld a,c
	jr nz,+
		add e
		daa
		ld c,a
	+
	isRingEquipped GOLD_JOY_RING
	ret nz
	ld a,c
	add e
	daa
	ld c,a
.endif
	ret

@giveSeed:
	call @getSeedCount
	ld e,Part.subid
	ld a,(de)
	add TREASURE_EMBER_SEEDS
	jp giveTreasure

@giveSeedAndSomething:
	call @giveSeed

@relatedObj2Something:
	ld a,Object.enabled
	call objectGetRelatedObject2Var
	ld a,(hl)
	or a
	jr z,@delete
	ld a,l
	add Object.var03 - Object.enabled
	ld l,a
	ld (hl),$01
@delete:
	jp partDelete

@substate1:
	call retIfTextIsActive
	jr @relatedObj2Something

@dead:
	ld h,d
	ld l,Part.collisionType
	res 7,(hl)
	ld a,(wTmpcfc0.normal.cfc0)
	or a
	ret nz

	.ifdef SEEDS_WITHOUT_SATCHEL
		isTreasureFlagSet TREASURE_SEED_SATCHEL
		jr nz,@knockOffTree
		isTreasureFlagSet TREASURE_SLINGSHOT
		jr nz,@knockOffTree
		isTreasureFlagSet TREASURE_SHOOTER
		jr nz,@knockOffTree
	.else
		ld a,TREASURE_SEED_SATCHEL
		call checkTreasureObtained
		jr c,@knockOffTree
	.endif

	; Don't have satchel
	ld a,d
	ld (wTmpcfc0.normal.cfc0),a
	ld bc,TX_0035
	jp showText

@knockOffTree:
	ld bc,-$140
	call objectSetSpeedZ
	ld l,Part.health
	ld a,$03
	ld (hl),a
	ld l,Part.state
	ldi (hl),a
	ld (hl),$00 ; [substate]
	inc l
	ld (hl),$02 ; [counter1]
	ld l,Part.speed
	ld (hl),SPEED_100
	call objectGetAngleTowardLink
	ld e,Part.angle
	ld (de),a
	ret
