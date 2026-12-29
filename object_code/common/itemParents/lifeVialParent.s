;;
; ITEM_LIFE_VIAL ($12)
parentItemCode_lifeVial:
	; Any time the shield can be used is a time the vial can be used
	call parentItemCode_shield@checkShieldIsUsable
	jp nc,clearParentItem

	; ensure there are charges to use
	ld hl,wLifeVialCharges
	ld a,(hl)
	or a
	jr nz,+
		ld a,(wKeysJustPressed)
		and BTN_BIT_A|BTN_BIT_B

		ld a,SND_ERROR
		call nz,playSound
		jp clearParentItem
	+

	; ensure health isn't already full
.if defined(ENABLE_RING_REDUX)
	call getLinkMaxHealth
.else
	ld a,(wLinkMaxHealth)
.endif
	ld l,a
	ld a,(wLinkHealth)
	cp l
	jp z,clearParentItem

	; Return if any other item is in use
	call checkNoOtherParentItemsInUse
	ret nz

	ld e,Item.state
	ld a,(de)
	rst_jumpTable
	.dw @state0
	.dw @state1

@state0:
	; exactly 17 frames between heart refills for
	; the blue life vial, and double that for red.
	; first heal should always be 17 frames though
	ld e,Item.state
	ld a,(de)
	or a
	ld a,$11
	jr z,+
		call isRedLifeVial
		jr z,+
			add a
	+
	ld e,Item.counter1
	ld (de),a

@state1:
	xor a
	ld e,Item.state
	ld (de),a

	; if link is invincible from taking damage, stop
	; healing by reverting the state back to 0
	ld a,(w1Link.invincibilityCounter)
	dec a
	cp $7f
	ret c

	; NOTE: calling this moves to state 1
	; NOTE: calling this every frame to make link
	;       continually repeat the first frame
	call parentItemLoadAnimationAndIncState

	; count down till we can heal again
	ld h,d
	ld l,Item.counter1
	ld a,(hl)
	or a
	jr z,+
		dec (hl)
		ret nz
	+
	ld hl,wLinkHealth
	ldi a,(hl)
	cp (hl)

	; make sure we don't overheal
	ret z

	ld hl,wLifeVialCharges
	ld a,(hl)
	or a

	; don't heal if no charges are left
	ret z

	; reduce charges by 1
	dec a
	daa
	ldi (hl),a

	; indicate the item count needs to be refreshed
	ld hl,wStatusBarNeedsRefresh
	set 1,(hl)

	; heal 1 heart
	push bc
	ld hl,wLinkHealth
	ldi a,(hl) ; move hl to the health cap
	ld b,4
	call isRedLifeVial
	jr z,+
		ld b,8
	+

	-
		inc a
		cp (hl) ; don't heal over the health cap
		jr z,+
		dec b
		jr nz,-
	+
	dec l
	ld (hl),a

	pop bc
	jr @state0

isRedLifeVial:
	push hl
	push af
	ld a,TREASURE_RED_LIFE_VIAL
	ld hl,wObtainedTreasureFlags
	call checkFlag
	pop hl
	ld a,h
	pop hl
	ret