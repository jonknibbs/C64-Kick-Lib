VIC: {
	// VIC-II sprite registers
	.label	VIC_BASE  = $D000
	//screen colors
	.label	BORDER_COLOR = $D020
	.label	SCREEN_COLOR = $D021
	//raster line
	.label	RASTER_LINE = $D012                  // bits 0-7
	.label	RASTER_LINE_MSB = $D011                  // bit 7 is MSB
	//sprite colors registers
	.label	SPRITE_MULTICOLOR_1 = $D025
	.label	SPRITE_MULTICOLOR_2 = $D026
	.label	SPRITE_MULTICOLOR_3_0 = $D027
	.label	SPRITE_MULTICOLOR_3_1 = $D028
	.label	SPRITE_MULTICOLOR_3_2 = $D029
	.label	SPRITE_MULTICOLOR_3_3 = $D02A
	.label	SPRITE_MULTICOLOR_3_4 = $D02B
	.label	SPRITE_MULTICOLOR_3_5 = $D02C
	.label	SPRITE_MULTICOLOR_3_6 = $D02D
	.label	SPRITE_MULTICOLOR_3_7 = $D02E
	//sprite enable
	.label	SPRITE_ENABLE = $D015
	//address holding pointer info to graphics area
	.label	GRAPHICS_POINTER = $D018
	//sprite pointers - relative to GRAPHICS_POINTER
	//sprite data address / 64
	.label	SPRITE_POINTER_0 = $07F8
	.label	SPRITE_POINTER_1 = $07F9
	.label	SPRITE_POINTER_2 = $07FA
	.label	SPRITE_POINTER_3 = $07FB
	.label	SPRITE_POINTER_4 = $07FC
	.label	SPRITE_POINTER_5 = $07FD
	.label	SPRITE_POINTER_6 = $07FE
	.label	SPRITE_POINTER_7 = $07FF
	//sprite screen locations
	.label	SPRITE_0_X = $D000
	.label	SPRITE_0_Y = $D001
	.label	SPRITE_1_X = $D002
	.label	SPRITE_1_Y = $D003
	.label	SPRITE_2_X = $D004
	.label	SPRITE_2_Y = $D005
	.label	SPRITE_3_X = $D006
	.label	SPRITE_3_Y = $D007
	.label	SPRITE_4_X = $D008
	.label	SPRITE_4_Y = $D009
	.label	SPRITE_5_X = $D00A
	.label	SPRITE_5_Y = $D00B
	.label	SPRITE_6_X = $D00C
	.label	SPRITE_6_Y = $D00D
	.label	SPRITE_7_X = $D00E
	.label	SPRITE_7_Y = $D00F
	.label	SPRITE_MSB_X = $D010
	//high res or multicolor
	.label	SPRITE_HIRES = $D01C
	//sprite size expanders
	.label	SPRITE_DOUBLE_X = $D01D
	.label	SPRITE_DOUBLE_Y = $D017
	//sprite color settings
	.label	SPRITE_SOLID_ALL_1 = $D025
	.label	SPRITE_SOLID_ALL_2 = $D026
	.label	SPRITE_SOLID_0 = $D027
	.label	SPRITE_SOLID_1 = $D028
	.label	SPRITE_SOLID_2 = $D029
	.label	SPRITE_SOLID_3 = $D02A
	.label	SPRITE_SOLID_4 = $D02B
	.label	SPRITE_SOLID_5 = $D02C
	.label	SPRITE_SOLID_6 = $D02D
	.label	SPRITE_SOLID_7 = $D02E
	//sprite priority over background
	.label	SPRITE_BG_PRIORITY = $D01B
	//collision detection
	.label	SPRITE_COLL_SPRITE = $D01E
	.label	SPRITE_COLL_BG = $D01F
	//interrupt registers
	.label	INTERRUPT_EVENT = $D019
	.label	INTERRUPT_ENABLE = $D01A

	.label  SCREEN_CHARACTER_COLOR = $d800
}

.label RANDOM_VALUE = $D41B

// C64 Colour Codes 
.var black = $0
.var white = $1
.var red = $2
.var cyan = $3
.var purple  = $4
.var green = $5
.var blue = $6
.var yellow = $7
.var orange = $8
.var brown = $9
.var lred = $a
.var dgrey = $b
.var grey = $c
.var lgreen = $d
.var lblue = $e
.var lgrey = $f


