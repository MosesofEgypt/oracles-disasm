; Room sizes (in 16x16 tiles)
; LARGE_ROOM_WIDTH/LARGE_ROOM_HEIGHT shouldn't be increased because it could overflow into
; buffers used immediately after the room layout in RAM.
.define LARGE_ROOM_WIDTH	$0f
.ifdef INCREASED_ROOM_SIZES
	.define LARGE_ROOM_HEIGHT	$0f
.else
	.define LARGE_ROOM_HEIGHT	$0b
.endif
.define SMALL_ROOM_WIDTH	$0a
.define SMALL_ROOM_HEIGHT	$08

; Overworld size
.define OVERWORLD_WIDTH_AGES		14
.define OVERWORLD_HEIGHT_AGES		14
.define OVERWORLD_WIDTH_SEASONS		16
.define OVERWORLD_HEIGHT_SEASONS	16

.if defined(ROM_AGES) || defined(ROM_COMBO)
	; using the higher of the 2 values to pad RAM offsets for combo rom
	.define NUM_DUNGEONS		$10
.else
	.define NUM_DUNGEONS		$0c
.endif
.if defined(ROM_SEASONS) || defined(ROM_COMBO)
	; Subrosia size (seasons only)
	.define SUBROSIA_WIDTH	11
	.define SUBROSIA_HEIGHT	8
.endif

.if defined(ROM_AGES)
	.define STATIC_OBJECT_COUNT	$08
.else
	.define STATIC_OBJECT_COUNT	$10
.endif


; NOTE: Values between here and next NOTE are autocalculated or hardcoded.
;       Don't touch them unless you know what you're doing.
.define SCREEN_TILE_WIDTH	20
.define SCREEN_TILE_HEIGHT	18

; Screen size (in 16x16 tiles, not accounting for status bar) (same as small rooms)
.define SCREEN_WIDTH		SCREEN_TILE_WIDTH>>1
.define SCREEN_HEIGHT		(SCREEN_TILE_HEIGHT>>1)-1 ; subtract status bar tiles

.define MAX_OVERWORLD_SIZE	16

.if defined(ROM_SEASONS) || defined(ROM_COMBO)
	; The starting X/Y positions of the tile grid on the map screen
	; NOTE: using math here to ensure it stays centered
	.define SUBROSIA_MAP_START_X	(SCREEN_TILE_WIDTH-SUBROSIA_WIDTH)>>1
	.define SUBROSIA_MAP_START_Y	(SCREEN_TILE_HEIGHT-SUBROSIA_HEIGHT)>>1

	.define SUBROSIA_MAP_POPUP_SHIFT_INDEX_X	SUBROSIA_WIDTH>>1
	.define SUBROSIA_MAP_POPUP_SHIFT_INDEX_Y	SUBROSIA_HEIGHT>>1
.endif

.if !defined(ROM_COMBO)
	.if defined(ROM_AGES)
		.define OVERWORLD_WIDTH		OVERWORLD_WIDTH_AGES
		.define OVERWORLD_HEIGHT	OVERWORLD_HEIGHT_AGES
	.elif defined(ROM_SEASONS)
		.define OVERWORLD_WIDTH		OVERWORLD_WIDTH_SEASONS
		.define OVERWORLD_HEIGHT	OVERWORLD_HEIGHT_SEASONS
	.endif

	; The starting X/Y positions of the tile grid on the map screen
	; NOTE: using math here to ensure it stays centered
	.define OVERWORLD_MAP_START_X	(SCREEN_TILE_WIDTH-OVERWORLD_WIDTH)>>1
	.define OVERWORLD_MAP_START_Y	(SCREEN_TILE_HEIGHT-OVERWORLD_HEIGHT)>>1
.endif

; The first index at which to move popups on the map screen to the opposite side
; of the screen. Ie. when cursor X is from 0-7 it's on the right; from 8-15 it's
; on the left.
.define OVERWORLD_MAP_POPUP_SHIFT_INDEX_X	MAX_OVERWORLD_SIZE>>1
.define OVERWORLD_MAP_POPUP_SHIFT_INDEX_Y	MAX_OVERWORLD_SIZE>>1

.define OVERWORLD_MAP_START_X_AGES		(SCREEN_TILE_WIDTH-OVERWORLD_WIDTH_AGES)>>1
.define OVERWORLD_MAP_START_Y_AGES		(SCREEN_TILE_HEIGHT-OVERWORLD_HEIGHT_AGES)>>1
.define OVERWORLD_MAP_START_X_SEASONS	(SCREEN_TILE_WIDTH-OVERWORLD_WIDTH_SEASONS)>>1
.define OVERWORLD_MAP_START_Y_SEASONS	(SCREEN_TILE_HEIGHT-OVERWORLD_HEIGHT_SEASONS)>>1

.define NUM_DUNGEONS_DIV_8	(NUM_DUNGEONS+7)>>3
; NOTE: Values between here and previous NOTE are autocalculated or hardcoded.
;       Don't touch them unless you know what you're doing.

.assert OVERWORLD_WIDTH_AGES <= MAX_OVERWORLD_SIZE
.assert OVERWORLD_HEIGHT_AGES <= MAX_OVERWORLD_SIZE
.assert OVERWORLD_WIDTH_SEASONS <= MAX_OVERWORLD_SIZE
.assert OVERWORLD_HEIGHT_SEASONS <= MAX_OVERWORLD_SIZE


; First 4 map groups are small
.define NUM_SMALL_GROUPS	$04
.define FIRST_SIDESCROLL_GROUP	$06

; For wScrollMode
.define SCROLLMODE_01		$01
.define SCROLLMODE_02		$02
.define SCROLLMODE_04		$04
.define SCROLLMODE_08		$08

.define NUM_GASHA_SPOTS		$10

; Amount used for heart refills (great fairy)
.ifdef ENABLE_DOUBLE_HEART_CAP
.define MAX_LINK_HEALTH		$80
.else
.define MAX_LINK_HEALTH		$40
.endif

; Number of items the inventory can hold (not including A and B buttons)
.define INVENTORY_CAPACITY	$10


.define NUM_SEED_TREES_AGES		$10
.define NUM_SEED_TREES_SEASONS	$08
.if defined(ROM_AGES) || defined(ROM_COMBO)
	; Should be multiple of 8. Used for seed tree refill stuff
	.define NUM_SEED_TREES $10
.else
	.define NUM_SEED_TREES $08
.endif

.if defined(ROM_COMBO)
.enum 0
	COMBO_FLAG_BIT_LINKED_STARTED		db
	COMBO_FLAG_BIT_LINKED_BEATEN		db
	COMBO_FLAG_BIT_GAVE_LINKED_HEART	db
	COMBO_FLAG_BIT_3					db
	COMBO_FLAG_BIT_4					db
	COMBO_FLAG_BIT_5					db
	COMBO_FLAG_BIT_6					db
	COMBO_FLAG_BIT_PREVIOUS_GAME		db ; set for seasons, unset for ages
.ende

.enum 0
	COMBO_GLOBALFLAG_BIT_LAST_INTRO_SEEN	db
.ende
.endif

.enum 0
	FILE_FLAG_BIT_FILE_COMPLETED		db
	FILE_FLAG_BIT_LINKED_BEATEN			db
	FILE_FLAG_BIT_2						db
	FILE_FLAG_BIT_LINKED_STARTED		db
.ende

.define COMBO_FLAGS_ADDRESS		$bff0


; Bits for wDisabledObjects
.define DISABLE_LINK			$01
.define DISABLE_INTERACTIONS		$02
.define DISABLE_ENEMIES			$04
.define DISABLE_8			$08
.define DISABLE_ITEMS			$10
.define DISABLE_COMPANION		$20
.define DISABLE_40			$40
.define DISABLE_ALL_BUT_INTERACTIONS	$80

; Menu types (for "openMenu" function & "wOpenedMenuType" variable)
.enum $01
	MENU_INVENTORY		db ; $01
	MENU_MAP		db ; $02
	MENU_SAVEQUIT		db ; $03
	MENU_RING_APPRAISAL	db ; $04
	MENU_WARP		db ; $05
	MENU_SECRET_INPUT	db ; $06
	MENU_CHILD_NAME_INPUT	db ; $07
	MENU_RING_LINK		db ; $08
	MENU_FAKE_RESET		db ; $09
	MENU_FARORES_SECRETS	db ; $0a
.ende
