;;
; NOTE: This file contains the config definitions for controlling various
;		aspects of the redux mod and things associated with it.
; NOTE: Disabling a feature is done by commenting out a line with ';'.
;		Setting the define value to '0' or something won't disable it.
;;

; prints information about each dynamically created object
; code section and the object code references within it
;.define DEBUG_SECTION_PRINTOUT
;.define I_LIKE_BIG_ROMS_AND_I_CANNOT_LIE

; causes game to go into a panic loop if the size
; the vblank function queue would be overflowed.
; queue requests will be dropped otherwise.
;.define DEBUG_PANIC_ON_DMA_BUFFER_OVERFLOW

; displays fps in rupee counter
;.define DEBUG_FPS_DISPLAY

; displays fps as a 0-100 percentage, rather than frame count
;.define DEBUG_FPS_AS_PERCENTAGE

; determines whether we record the number of cycles
; the CPU waited for the vblank of each frame
;.define COUNT_CPU_IDLE_CYCLES

; number of frames to clock the FPS at
.define FPS_INTERVAL 30

; bumps large the room size to 15x15, but requires remaking rooms
; NOTE: this isn't fully implemented yet, so don't expect much
;.define INCREASED_ROOM_SIZES

; allows collecting seeds without a satchel as long
; as you have either the slingshot or seed shooter.
;.define SEEDS_WITHOUT_SATCHEL

; randomizes the lost woods path to the noble sword in NG+
.define RANDOMIZE_NGP_LOST_WOODS_SWORD_PATH

.ifdef ENABLE_FULL_REDUX
	; if ENABLE_FULL_REDUX is enabled, the options below will
	; be enabled. This is the easiest way to enable everything.
	.ifndef RESIZE_RING_BOX
		; determines whether to update the ring box sizes with
		; the values under the RESIZE_RING_BOX define below.
		.define RESIZE_RING_BOX
	.endif
	.ifndef EXTENDED_RING_BOX
		; determines whether the set of "extended" values
		; will be used when RESIZE_RING_BOX is defined
		.define EXTENDED_RING_BOX
	.endif
	.ifndef ENABLE_REDUX_EXTRAS
		; whether to enable all the extra redux features below
		.define ENABLE_REDUX_EXTRAS
	.endif
.endif

.ifdef ENABLE_REDUX_EXTRAS
	; if ENABLE_REDUX_EXTRAS is enabled, the options below will
	; be enabled(except the commented-out ones starting with ';')
	.ifndef ENABLE_PUNCH_WITH_ITEM
		; determines whether the Fist/Expert's Ring requires
		; only one empty hand to punch instead of both
		.define ENABLE_PUNCH_WITH_ITEM
	.endif
	.ifndef PUNCH_WITH_BRACELET
		; converts bracelet use into punches if nothing is grabbable
		; nearby. requires either fist or experts ring though.
		.define PUNCH_WITH_BRACELET
	.endif
	.ifndef ONE_HANDED_BIGGORON_SWORD
		; determines whether the Biggoron's Sword occupies 1 hand instead of 2
		.define ONE_HANDED_BIGGORON_SWORD
	.endif
	.ifndef ADVANCE_SHOP_ALWAYS_OPEN
		; determines whether the advance shop is open even on GBC
		.define ADVANCE_SHOP_ALWAYS_OPEN
	.endif
	.ifndef NEW_GAME_PLUS_NEEDS_COMPLETION
		; determines whether a NG+ file can only be started from a completed file.
		.define NEW_GAME_PLUS_NEEDS_COMPLETION
	.endif
	.ifndef ENABLE_PASSIVE_SHIELD
		; determines whether your shield can be used passively on the side
		.define ENABLE_PASSIVE_SHIELD
	.endif
	.ifndef CONTEXT_SENSITIVE_AUTO_EQUIP
		; determines whether to automatically equip certain items
		; if you are standing/pushing on the tile they are used on
		.define CONTEXT_SENSITIVE_AUTO_EQUIP
	.endif
	.ifndef WIDE_INVENTORY_SPRITES
		; determines whether inventory items are 2 or 3 tiles wide
		.define WIDE_INVENTORY_SPRITES
	.endif
	.ifndef ULTRAWIDE_INVENTORY_SPRITES
		; determines whether to use extra horizontal space for inventory items.
		; also enables 4-tile wide items to be drawn in the inventory
		.define ULTRAWIDE_INVENTORY_SPRITES
	.endif
	.ifndef ENABLE_ALT_BIGGORON_SPRITES
		; determines whether to make the biggoron sword appear
		; more akin to its Ocarina of Time incarnation
		.define ENABLE_ALT_BIGGORON_SPRITES
	.endif
	.ifndef RESTOCK_SHOP_ON_PURCHASE
		; when buying an item in the shop, it will be
		; restocked without needing to reload the room.
		.define RESTOCK_SHOP_ON_PURCHASE
	.endif
	.ifndef FILE_MENU_SHOW_CURRENT_HEARTS
		; determines whether the save menu shows the number of
		; hearts link actually has full instead of the default
		; behavior of showing them all full
		.define FILE_MENU_SHOW_CURRENT_HEARTS
	.endif
	.ifndef MORE_RUPEE_TYPES
		; determines whether a 10 rupee and 30 rupee are added to the drop tables.
		.define MORE_RUPEE_TYPES
	.endif
	.ifndef ENABLE_QUICK_ITEM_DROP
		; determines whether holding the item button after pulling out a
		; bomb or picking something up causes link to instantly drop it.
		; if the ring redux is also enabled, this effect is limited to
		; only occuring if the Haste Ring is equipped
		.define ENABLE_QUICK_ITEM_DROP
	.endif
	.ifndef ENABLE_DOUBLETAP_PEGASUS_SEEDS
		; determines whether you can use pegasus seeds simply by
		; tapping the same direction twice in quick succession.
		.define ENABLE_DOUBLETAP_PEGASUS_SEEDS
	.endif
	.ifndef ENABLE_PORTAL_RING_BOX
		; determines whether to allow entering the ring list from
		; the inventory by clicking the ring box. if the ring redux
		; is enabled, this is on by default, as Vasu's Ring does this.
		.define ENABLE_PORTAL_RING_BOX
	.endif
	.ifndef PORTAL_RING_BOX_LEVEL
		; determines what ring box level will allow you to open the ring
		; list without needing Vasu's Ring to be equipped. If you want
		; to stick with a 5-ring box, you could have level 3 be a portal box
		; NOTE: Setting to a value other than 0, 1, 2, 3, or 4 is unsupported.
		.if defined(ROM_COMBO)
			.define PORTAL_RING_BOX_LEVEL			4
		.else
			.define PORTAL_RING_BOX_LEVEL			3
		.endif
	.endif
	.ifndef INCREASE_WALLET_SIZE
		; determines whether or not the wallet size gets increased from
		; 999 rupees/ore chunks to the MAX_WALLET_SIZE amount defined below
		.define INCREASE_WALLET_SIZE
	.endif
	.ifndef REMAP_RING_LIST
		; determines whether or not the ring list gets updated to
		; use a more aesthetically pleasing and logical arrangement
		.define REMAP_RING_LIST
	.endif
	.ifndef ENABLE_COLORFUL_GANON
		; determines whether or not ganon uses a much wider color palette
		.define ENABLE_COLORFUL_GANON
	.endif
	.ifndef UNRESTRICTED_TRANSFORMS
		; normally the transforms swap link with a different SpecialObject
		; which has a very limited set of actions it can perform, and is
		; prevented from using any items. we remove this restriction by
		; never swapping link out, and instead remapping his sprites on
		; a case-by-case basis for each action he may be performing.
		; determines whether to enable this or now
		.define UNRESTRICTED_TRANSFORMS
	.endif
	.ifndef ENABLE_RUMBLE
		; enables rumble(if the cart supports it)
		.define ENABLE_RUMBLE
	.endif
	.ifndef POWER_GLOVE_THROWN_DAMAGE_BUFF
		; determines how much to increase the damage of objects
		; thrown with the power glove
		.define POWER_GLOVE_THROWN_DAMAGE_BUFF 2
	.endif
	.ifndef MAGNET_GLOVES_CAN_PUSH_ENEMIES
		; normally the magnet gloves are restricted to pulling enemies, but
		; being able to push them away is a nice feature sometimes.
		.define MAGNET_GLOVES_CAN_PUSH_ENEMIES
	.endif
	.ifndef SWORD_SLASH_FULL_COVERAGE
		; determines if sword slashes cover the bottom-right
		; corner of link when slashing to the right
;		.define SWORD_SLASH_FULL_COVERAGE
	.endif
	.ifndef ENABLE_EVIL_BULLSHIT_BEAMOS
		; makes beamos fire homing beams.
		; trust me, just don't. it's bullshit
;		.define ENABLE_EVIL_BULLSHIT_BEAMOS
	.endif
	.ifndef ENABLE_SPRITE_FLICKERING
		; determines whether sprite flickering is enabled.
		; only has an effect when more than 40 sprites are onscreen
		; or when more than 10 sprites are on a single scanline
		.define ENABLE_SPRITE_FLICKERING
	.endif
	.ifndef AUTO_SPRITE_FLICKERING
		; determines whether sprite flickering is automatically
		; enabled when more than 40 sprites are onscreen
		.define AUTO_SPRITE_FLICKERING
	.endif
	.ifndef USE_VANILLA_ITEM_LEVEL_CAPS
		; determines whether items with no additional levels in a game
		; will be displayed without a level in that game specifically
		.define USE_VANILLA_ITEM_LEVEL_CAPS
	.endif
.endif

; NOTE: if you change these, you MUST update the text that
;       describes the boxes in text/redux/combo_text.yaml
;       and text/redux/ring_box_text.yaml, as otherwise the
;       descriptions won't match the actual size
.define RING_BOX_L1_SIZE		1
.define RING_BOX_L2_SIZE		3
.define RING_BOX_L3_SIZE		5
.define RING_BOX_L4_SIZE		5
.ifdef RESIZE_RING_BOX
	; NOTE: These are the sizes of each level of ring box.
	;		Do not go over 5 rings for non-extended box
	;		sizes, nor 10 rings for extended box sizes.
	.ifdef EXTENDED_RING_BOX
		.redefine RING_BOX_L1_SIZE		3
		.redefine RING_BOX_L2_SIZE		5
		.redefine RING_BOX_L3_SIZE		10
		.redefine RING_BOX_L4_SIZE		10 ; for combo rom
	.else
		.redefine RING_BOX_L1_SIZE		2
		.redefine RING_BOX_L2_SIZE		4
		.redefine RING_BOX_L3_SIZE		5
		.redefine RING_BOX_L4_SIZE		5 ; for combo rom
	.endif
.endif

.ifdef INCREASE_WALLET_SIZE
	; NOTE: do not go over $9999
	.define MAX_WALLET_SIZE 			$9999
.endif


;--------------------------------------------------------------------
;  WARNING: DO NOT TOUCH ANYTHING BELOW THIS LINE
;			Code below here is not meant to be configued.
;			We're simply setting up dependent defines.
;--------------------------------------------------------------------

.ifdef ENABLE_FULL_REDUX
.ifndef ENABLE_RING_REDUX
	.define ENABLE_RING_REDUX
.endif
.endif

.ifdef ENABLE_MULTI_RING
.ifndef ENABLE_RING_REDUX
	.define ENABLE_RING_REDUX
.endif
.endif

.ifdef ENABLE_SETTINGS_MENU
.ifndef ENABLE_QUICK_SWAP
	.define ENABLE_QUICK_SWAP
.endif
.ifndef ENABLE_QUICK_ITEM_DROP
	.define ENABLE_QUICK_ITEM_DROP
.endif
.ifndef ENABLE_DOUBLETAP_PEGASUS_SEEDS
	.define ENABLE_DOUBLETAP_PEGASUS_SEEDS
.endif
.ifndef CONTEXT_SENSITIVE_AUTO_EQUIP
	.define CONTEXT_SENSITIVE_AUTO_EQUIP
.endif
.ifndef ENABLE_PASSIVE_SHIELD
	.define ENABLE_PASSIVE_SHIELD
.endif
.ifndef PUNCH_WITH_BRACELET
	.define PUNCH_WITH_BRACELET
.endif
.ifndef ENABLE_RUMBLE
	.define ENABLE_RUMBLE
.endif
.ifndef MORE_MESSAGE_SPEEDS
	.define MORE_MESSAGE_SPEEDS
.endif
.endif

.if defined(ULTRAWIDE_INVENTORY_SPRITES) || defined(ENABLE_ALT_BIGGORON_SPRITES)
.ifndef WIDE_INVENTORY_SPRITES
	.define WIDE_INVENTORY_SPRITES
.endif
.endif

.ifdef AUTO_SPRITE_FLICKERING
.ifndef ENABLE_SPRITE_FLICKERING
	.define ENABLE_SPRITE_FLICKERING
.endif
.endif

.ifndef MAX_RING_BOX_LEVEL
	.if defined(ROM_COMBO)
		.define MAX_RING_BOX_LEVEL 			4
		.if !defined(PORTAL_RING_BOX_LEVEL)
			.define PORTAL_RING_BOX_LEVEL	4
		.endif
	.else
		.define MAX_RING_BOX_LEVEL 			3
	.endif
.endif

.ifndef MAX_SEED_SATCHEL_LEVEL
	.if defined(ROM_COMBO)
		.define MAX_SEED_SATCHEL_LEVEL 		4
	.else
		.define MAX_SEED_SATCHEL_LEVEL		3
	.endif
.endif

.ifdef I_LIKE_BIG_ROMS_AND_I_CANNOT_LIE
	.define I_LIKE_BIG_ROMS_AND_I_CANNOT_LIE_SND
	; WLA refuses to work with me on banks 256 and higher
	;.define I_LIKE_BIG_ROMS_AND_I_CANNOT_LIE_GFX
.endif

.ifdef USE_VANILLA_ITEM_LEVEL_CAPS
	; display no level
	.define LEVELED_ITEM_DISPLAY_MODE	$ff
.elif defined(WIDE_INVENTORY_SPRITES)
	; display vertical level
	.define LEVELED_ITEM_DISPLAY_MODE	$06
.else
	; display horizontal level
	.define LEVELED_ITEM_DISPLAY_MODE	$00
.endif