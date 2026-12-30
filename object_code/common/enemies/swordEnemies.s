; ==================================================================================================
; ENEMY_SWORD_MOBLIN
; ENEMY_SWORD_SHROUDED_STALFOS
; ENEMY_SWORD_MASKED_MOBLIN
;
; Shares some code with ENEMY_SWORD_DARKNUT (further down).
;
; Variables:
;   var30: Nonzero if enemyCollisionMode was changed to ignore sword damage (due to the
;          enemy's sword blocking it)
; ==================================================================================================
m_EnemyCode $3d
m_EnemyCode $49
m_EnemyCode $4a
	call ecom_checkHazards
	call @runState
	jp swordEnemy_updateEnemyCollisionMode

@runState:
	jr z,@normalStatus
	sub ENEMYSTATUS_NO_HEALTH
	ret c
	jr z,@dead
	dec a
	jp nz,ecom_updateKnockbackAndCheckHazards
	ret
@dead:
	pop hl
	jp enemyDie

@normalStatus:
	call ecom_checkScentSeedActive
	jr z,++
	ld e,Enemy.speed
	ld a,SPEED_a0
	ld (de),a
++
	ld e,Enemy.state
	ld a,(de)
	rst_jumpTable
	.dw swordEnemy_state_uninitialized
	.dw swordEnemy_state_stub
.ifdef ENABLE_RING_REDUX
	.dw ecom_stateHeld
.else
	.dw swordEnemy_state_stub
.endif
	.dw swordEnemy_state_switchHook
	.dw swordEnemy_state_scentSeed
	.dw ecom_blownByGaleSeedState
	.dw swordEnemy_state_stub
	.dw swordEnemy_state_stub
	.dw swordEnemy_state8
	.dw swordEnemy_state9
	.dw swordEnemy_stateA


swordEnemy_state_uninitialized:
	ld b,PART_ENEMY_SWORD
	call ecom_spawnProjectile
	ret nz

	call ecom_setRandomCardinalAngle
	call ecom_updateAnimationFromAngle

	ld a,SPEED_80
	call ecom_setSpeedAndState8AndVisible

	ld l,Enemy.counter1
	inc (hl)

	; Enable scent seeds
	ld l,Enemy.var3f
	set 4,(hl)

.ifdef ENABLE_NEW_GAME_PLUS
	call swordEnemy_setChaseCooldown
	ld hl,@ngpEnemy3DUpgradeTable
	cp ENEMY_SWORD_SHROUDED_STALFOS
	jr nz,+
		ld hl,@ngpEnemy49UpgradeTable
	+
	cp ENEMY_SWORD_MASKED_MOBLIN
	jr nz,+
		ld hl,@ngpEnemy4AUpgradeTable
	+
	jp tryNgpUpgradeStrongEnemy

@ngpEnemy3DUpgradeTable:
	.dw @ngpEnemy3DUpgradeSubtable1
	.dw @ngpEnemy3DUpgradeSubtable1
	.dw @ngpEnemy3DUpgradeSubtable2

@ngpEnemy3DUpgradeSubtable1:
	.dw @ngpEnemy3DRedUpgrades1
	.dw @ngpEnemy3DBlueSlowUpgrades
	.dw @ngpEnemy3DBlueFastUpgrades

@ngpEnemy3DUpgradeSubtable2:
	.dw @ngpEnemy3DRedUpgrades2
	.dw @ngpEnemy3DBlueSlowUpgrades
	.dw @ngpEnemy3DBlueFastUpgrades

	@ngpEnemy3DRedUpgrades1:
		; 06 03
		m_ngp_upgrade_p_si_d_h_s		PALETTE_RED   0 08 04 SPEED_a0
	@ngpEnemy3DRedUpgrades2:
		m_ngp_upgrade_p_si_d_h_s		PALETTE_RED   0 08 04 SPEED_a0
	@ngpEnemy3DBlueSlowUpgrades:
		; 06 05
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  1 08 07 SPEED_c0
	@ngpEnemy3DBlueFastUpgrades:
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  2 08 07 SPEED_c0
		m_ngp_upgrade_p_si_d_h_s_term	PALETTE_GREEN 2 10 10 SPEED_e0

@ngpEnemy48UpgradeTable:
	.dw @ngpEnemy48UpgradeSubtable1
	.dw @ngpEnemy48UpgradeSubtable1
	.dw @ngpEnemy48UpgradeSubtable2

@ngpEnemy48UpgradeSubtable1:
	.dw @ngpEnemy48RedUpgrades1
	.dw @ngpEnemy48BlueUpgrades
	.dw @ngpEnemy48GoldUpgrades
	.dw @ngpEnemy48RedUpgrades1

@ngpEnemy48UpgradeSubtable2:
	.dw @ngpEnemy48RedUpgrades2
	.dw @ngpEnemy48BlueUpgrades
	.dw @ngpEnemy48GoldUpgrades
	.dw @ngpEnemy48RedUpgrades2

	@ngpEnemy48RedUpgrades1:
		; 04 06
		m_ngp_upgrade_p_si_d_h_s		PALETTE_RED   0 06 08 SPEED_a0
	@ngpEnemy48RedUpgrades2:
		m_ngp_upgrade_p_si_d_h_s		PALETTE_RED   0 06 08 SPEED_a0
	@ngpEnemy48BlueUpgrades:
		; 08 09
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  1 12 11 SPEED_c0
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  1 12 11 SPEED_c0
		m_ngp_upgrade_p_si_d_h_s_term	PALETTE_GREEN 1 16 13 SPEED_c0

	@ngpEnemy48GoldUpgrades:
		m_ngp_upgrade_d_s_term						  16 SPEED_120

@ngpEnemy49UpgradeTable:
	.dw @ngpEnemy49UpgradeSubtable1
	.dw @ngpEnemy49UpgradeSubtable1
	.dw @ngpEnemy49UpgradeSubtable2

@ngpEnemy49UpgradeSubtable1:
	.dw @ngpEnemy49SlowUpgrades1
	.dw @ngpEnemy49FastUpgrades
	.dw @ngpEnemy49FastestUpgrades

@ngpEnemy49UpgradeSubtable2:
	.dw @ngpEnemy49SlowUpgrades2
	.dw @ngpEnemy49FastUpgrades
	.dw @ngpEnemy49FastestUpgrades

	@ngpEnemy49SlowUpgrades1:
		; 04 04
		m_ngp_upgrade_p_si_d_h_s		PALETTE_GREEN 0 06 06 SPEED_a0
	@ngpEnemy49SlowUpgrades2:
		m_ngp_upgrade_p_si_d_h_s		PALETTE_GREEN 0 06 06 SPEED_a0
	@ngpEnemy49FastUpgrades:
		; 04 04
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  1 06 06 SPEED_c0
	@ngpEnemy49FastestUpgrades:
		; 04 04
		m_ngp_upgrade_p_si_d_h_s_term	PALETTE_RED   2 08 08 SPEED_c0

@ngpEnemy4AUpgradeTable:
	.dw @ngpEnemy4AUpgradeSubtable1
	.dw @ngpEnemy4AUpgradeSubtable1
	.dw @ngpEnemy4AUpgradeSubtable2

@ngpEnemy4AUpgradeSubtable1:
	.dw @ngpEnemy4ARedUpgrades1
	.dw @ngpEnemy4ABlueSlowUpgrades
	.dw @ngpEnemy4ABlueFastUpgrades

@ngpEnemy4AUpgradeSubtable2:
	.dw @ngpEnemy4ARedUpgrades2
	.dw @ngpEnemy4ABlueSlowUpgrades
	.dw @ngpEnemy4ABlueFastUpgrades

	@ngpEnemy4ARedUpgrades1:
		; 04 02
		m_ngp_upgrade_p_si_d_h_s		PALETTE_RED   0 06 03 SPEED_a0
	@ngpEnemy4ARedUpgrades2:
		m_ngp_upgrade_p_si_d_h_s		PALETTE_RED   0 06 03 SPEED_a0
	@ngpEnemy4ABlueSlowUpgrades:
		; 04 03
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  1 06 05 SPEED_c0
	@ngpEnemy4ABlueFastUpgrades:
		m_ngp_upgrade_p_si_d_h_s		PALETTE_BLUE  2 06 05 SPEED_c0
		m_ngp_upgrade_p_si_d_h_s_term	PALETTE_GREEN 2 08 08 SPEED_c0
.else
	jp swordEnemy_setChaseCooldown
.endif


swordEnemy_state_switchHook:
	inc e
	ld a,(de)
	rst_jumpTable
	.dw ecom_incSubstate
	.dw @substate1
	.dw @substate2
	.dw @substate3

@substate1:
@substate2:
	ret

@substate3:
	ld b,$09
	call ecom_fallToGroundAndSetState
	ld l,Enemy.counter1
	ld (hl),$10
	ret


swordEnemy_state_scentSeed:
	ld a,(wScentSeedActive)
	or a
	ld h,d
	jp z,swordEnemy_gotoState8
	call ecom_updateAngleToScentSeed
	call ecom_updateAnimationFromAngle
	call ecom_applyVelocityForSideviewEnemy
	call enemyAnimate
	jr swordEnemy_animate


swordEnemy_state_stub:
	ret


; Moving slowly in cardinal directions until Link get close.
swordEnemy_state8:
.ifdef ENABLE_RING_REDUX
	; don't track link if befuddled
	ld a,(wBefuddlingRingFlags)
	or a
	call nz,swordEnemy_checkLinkIsClose
.else
	call swordEnemy_checkLinkIsClose
.endif
	jp c,swordEnemy_beginChasingLink

	call ecom_decCounter1
	jp z,swordEnemy_chooseRandomAngleAndCounter1

	call ecom_applyVelocityForSideviewEnemyNoHoles
	jr nz,swordEnemy_animate

	; Hit a wall
	call ecom_bounceOffWallsAndHoles
	jp nz,ecom_updateAnimationFromAngle

swordEnemy_animate:
	jp enemyAnimate


; Started chasing Link (don't adjust angle until next state).
swordEnemy_state9:
	call ecom_decCounter1
	ret nz
	ld (hl),$60
	ld l,e
	inc (hl) ; [state]
	ld l,Enemy.speed
	ld (hl),SPEED_a0
	ret


; Chasing Link for [counter1] frames (adjusts angle appropriately).
swordEnemy_stateA:
	call ecom_decCounter1
	jp z,swordEnemy_gotoState8

	ld a,(hl)
	and $03
	jr nz,++
	call objectGetAngleTowardEnemyTarget
	call objectNudgeAngleTowards
	call ecom_updateAnimationFromAngle
++
	call ecom_applyVelocityForSideviewEnemyNoHoles

	; Animate at double speed
	call enemyAnimate
	jr swordEnemy_animate


;;
; Reverts to state 8; wandering around in cardinal directions
swordEnemy_gotoState8:
	ld l,e
	ld (hl),$08 ; [state]

	ld l,Enemy.speed
	ld (hl),SPEED_80
	ld l,Enemy.angle
	ld a,(hl)
	add $04
	and $18
	ld (hl),a

	call ecom_updateAnimationFromAngle
	call swordEnemy_setChaseCooldown
	jr swordEnemy_animate


; ==================================================================================================
; ENEMY_SWORD_DARKNUT
; ==================================================================================================
m_EnemyCode $48
	call ecom_seasonsFunc_4446
	call @runState
	jp swordDarknut_updateEnemyCollisionMode

@runState:
	jr z,@normalStatus
	sub ENEMYSTATUS_NO_HEALTH
	ret c
	jr z,@dead
	dec a
	call nz,ecom_updateKnockbackAndCheckHazards
	jp swordDarknut_updateEnemyCollisionMode

@dead:
	ld e,Enemy.subid
	ld a,(de)
	cp $02
	jr nz,++
	ld hl,wKilledGoldenEnemies
	set 2,(hl)
++
	pop hl
	jp enemyDie

@normalStatus:
	ld e,Enemy.state
	ld a,(de)
	rst_jumpTable
	.dw swordDarknut_state_uninitialized
	.dw swordEnemy_state_stub
.ifdef ENABLE_RING_REDUX
	.dw ecom_stateHeld
.else
	.dw swordEnemy_state_stub
.endif
	.dw swordEnemy_state_switchHook
	.dw swordEnemy_state_stub
	.dw swordEnemy_state_stub
	.dw swordEnemy_state_stub
	.dw swordEnemy_state_stub
	.dw swordDarknut_state8
	.dw swordDarknut_state9
	.dw swordDarknut_stateA


swordDarknut_state_uninitialized:
	ld e,Enemy.subid
	ld a,(de)
	cp $02
	jr nz,++
	ld a,(wKilledGoldenEnemies)
	bit 2,a
	jp nz,swordDarknut_delete
++
	jp swordEnemy_state_uninitialized


; Moving slowly in cardinal directions until Link get close.
; Identical to swordEnemy_state8.
swordDarknut_state8:
.ifdef ENABLE_RING_REDUX
	; don't track link if befuddled
	ld a,(wBefuddlingRingFlags)
	or a
	call nz,swordDarknut_checkLinkIsClose
.else
	call swordDarknut_checkLinkIsClose
.endif
	jr c,swordEnemy_beginChasingLink

	call ecom_decCounter1
	jr z,swordEnemy_chooseRandomAngleAndCounter1

	call ecom_applyVelocityForSideviewEnemyNoHoles
	jr nz,swordDarknut_animate

	; Hit a wall
	call ecom_bounceOffWallsAndHoles
	jp nz,ecom_updateAnimationFromAngle

swordDarknut_animate:
	jp enemyAnimate


; Started chasing Link (don't adjust angle until next state).
; Identical to swordEnemy_state9 except for the speed.
swordDarknut_state9:
	call ecom_decCounter1
	ret nz
	ld (hl),$60
	ld l,e
	inc (hl) ; [state]
	ld l,Enemy.speed
	ld (hl),SPEED_c0
	ret


; Chasing Link for [counter1] frames (adjusts angle appropriately).
; Identical to swordEnemy_stateA except for how quickly it turns toward Link.
swordDarknut_stateA:
	call ecom_decCounter1
	jp z,swordEnemy_gotoState8

	ld a,(hl)
	and $01
	jr nz,++
	call objectGetAngleTowardEnemyTarget
	call objectNudgeAngleTowards
	call ecom_updateAnimationFromAngle
++
	call ecom_applyVelocityForSideviewEnemyNoHoles

	; Animate at double speed
	call enemyAnimate
	jr swordDarknut_animate

;;
swordEnemy_beginChasingLink:
	ld l,Enemy.state
	inc (hl)
	ld l,Enemy.counter1
	ld (hl),$10
	call ecom_updateAngleTowardTarget
	jp ecom_updateAnimationFromAngle

;;
swordEnemy_chooseRandomAngleAndCounter1:
	ld bc,$3f07
	call ecom_randomBitwiseAndBCE
	ld e,Enemy.counter1
	ld a,$50
	add b
	ld (de),a

	call @chooseAngle
	jp ecom_updateAnimationFromAngle

@chooseAngle:
	; 1 in 8 chance of moving toward Link
	ld a,c
	or a
	jp z,ecom_updateCardinalAngleTowardTarget
	jp ecom_setRandomCardinalAngle


;;
; @param[out]	cflag	c if Link is within 40 pixels of enemy in both directions (and
;			counter2, the timeout, has reached 0)
swordEnemy_checkLinkIsClose:
	call ecom_decCounter2
	ret nz

	; NOTE: Why does this use hFFB2, then hEnemyTargetX? It's mixing two position
	; variables.
	ld l,Enemy.yh
	ldh a,(<hFFB2)
	sub (hl)
	add $28
	cp $51
	ret nc
	ld l,Enemy.xh
	ldh a,(<hEnemyTargetX)
	sub (hl)
	add $28
	cp $51
	ret

;;
; This is identical to the above function.
swordDarknut_checkLinkIsClose:
	call ecom_decCounter2
	ret nz

	; NOTE: Why does this use hFFB2, then hEnemyTargetX? It's mixing two position
	; variables.
	ld l,Enemy.yh
	ldh a,(<hFFB2)
	sub (hl)
	add $28
	cp $51
	ret nc
	ld l,Enemy.xh
	ldh a,(<hEnemyTargetX)
	sub (hl)
	add $28
	cp $51
	ret


;;
; Sets counter2 to the number of frames to wait before chasing Link again. Higher subids
; have lower cooldowns.
swordEnemy_setChaseCooldown:
	ld e,Enemy.subid
	ld a,(de)
	ld bc,@counter2Vals
	call addAToBc
	ld e,Enemy.counter2
	ld a,(bc)
	ld (de),a
	ret

@counter2Vals:
	.db $14 $10 $0c $1e


;;
; Updates enemyCollisionMode based on Link's angle relative to the enemy. In this way,
; Link's sword doesn't damage the enemy if positioned in such a way that their sword
; should block it.
swordEnemy_updateEnemyCollisionMode:
	ld b,$00
	ld e,Enemy.stunCounter
	ld a,(de)
	or a
	jr nz,++

	call swordEnemy_checkIgnoreCollision
	ld a,ENEMYCOLLISION_STALFOS_BLOCKED_WITH_SWORD
	ld b,$00
	jr nz,@setVars
++
	inc b
	ld e,Enemy.id
	ld a,(de)
	cp ENEMY_SWORD_SHROUDED_STALFOS
	ld a,ENEMYCOLLISION_BURNABLE_ENEMY
	jr nz,@setVars
	ld a,ENEMYCOLLISION_BURNABLE_UNDEAD

@setVars:
	ld e,Enemy.enemyCollisionMode
	ld (de),a

	ld e,Enemy.var30
	ld a,b
	ld (de),a
	ret

;;
; Same as above, but with a different enemyCollisionMode for the darknut.
swordDarknut_updateEnemyCollisionMode:
	ld b,$00
	ld e,Enemy.stunCounter
	ld a,(de)
	or a
	jr nz,++

	call swordEnemy_checkIgnoreCollision
	ld a,ENEMYCOLLISION_DARKNUT_BLOCKED_WITH_SWORD
	ld b,$00
	jr nz,@setVars
++
	ld a,ENEMYCOLLISION_DARKNUT
	inc b

@setVars:
	ld e,Enemy.enemyCollisionMode
	ld (de),a

	ld e,Enemy.var30
	ld a,b
	ld (de),a
	ret

;;
; Check whether the angle between Link and the enemy is such that the collision should be
; ignored (due to the sword blocking it)
;
; Knockback is handled by PART_ENEMY_SWORD.
;
; @param[out]	zflag	z if sword hits should be ignored
swordEnemy_checkIgnoreCollision:
	ld e,Enemy.knockbackCounter
	ld a,(de)
	or a
	ret nz

	call objectGetAngleTowardEnemyTarget
	ld b,a
	ld e,Enemy.direction
	ld a,(de)
	add a
	ld hl,@angleBits
	rst_addDoubleIndex
	ld a,b
	jp checkFlag

@angleBits:
	.db $3f $00 $00 $00 ; DIR_UP
	.db $00 $3f $00 $00 ; DIR_RIGHT
	.db $00 $00 $3f $00 ; DIR_DOWN
	.db $00 $00 $f8 $01 ; DIR_LEFT


;;
swordDarknut_delete:
	call decNumEnemies
	jp enemyDelete
