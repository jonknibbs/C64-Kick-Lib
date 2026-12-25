// Example 12 - Sprite vs Background Tile Collision
// The VIC-II detects when a sprite pixel overlaps a pixel that is SET in the
// background character data. The result is stored in SPRITE_COLL_BG ($D01F),
// one bit per sprite — reading the register clears it.
//
// This example:
//   - Draws a vertical wall of solid-block characters ($A0) on the screen
//   - Moves sprite 0 right until it hits the wall, then bounces it back left
//   - Shows "hit tile!" on the bottom row (red) while a collision is active
//
// Key concept: SPRITE_COLL_BG only fires when sprite pixels overlap CHARACTER
// PIXELS. A space character ($20) has no pixels set and will never trigger a
// collision. Use filled characters like $A0 (solid block in screen codes).
//
// Note: reading $D01F clears the register, so capture it once per frame.

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/sprite.asm"
#import "../../lib/zeropage.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

direction: .byte $00    // $00 = moving right, $01 = moving left

start:
    jsr KERNAL.CLEAR_SCREEN

    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR
    lda #COLOR.black
    sta SCREEN.BORDER_COLOR

    ////////////////////////////////////////////////////////////
    // Draw the vertical wall of solid-block tiles
    // Column 20, rows 2-9 (8 characters tall)
    // Screen code $A0 = solid block (all 8x8 pixels set = triggers BG collision)
    // The wall spans pixel Y ~66-130, which overlaps the sprite at Y=80.
    ////////////////////////////////////////////////////////////
    lda #<(SCREEN.SCREEN_MEMORY + 2*40 + 20)
    sta ZERO_PAGE.ADDRESS_LOW
    lda #>(SCREEN.SCREEN_MEMORY + 2*40 + 20)
    sta ZERO_PAGE.ADDRESS_HIGH

    lda #<(SCREEN.SCREEN_CHARACTER_COLOR + 2*40 + 20)
    sta ZERO_PAGE.ADDRESS_LOW_2
    lda #>(SCREEN.SCREEN_CHARACTER_COLOR + 2*40 + 20)
    sta ZERO_PAGE.ADDRESS_HIGH_2

    ldx #8              // 8 rows
drawWall:
    ldy #0
    lda #$A0            // solid block screen code
    sta (ZERO_PAGE.ADDRESS_LOW), y
    lda #COLOR.cyan
    sta (ZERO_PAGE.ADDRESS_LOW_2), y

    // Advance both pointers by 40 (one screen row)
    lda ZERO_PAGE.ADDRESS_LOW
    clc
    adc #40
    sta ZERO_PAGE.ADDRESS_LOW
    bcc !noCarry1+
    inc ZERO_PAGE.ADDRESS_HIGH
!noCarry1:
    lda ZERO_PAGE.ADDRESS_LOW_2
    clc
    adc #40
    sta ZERO_PAGE.ADDRESS_LOW_2
    bcc !noCarry2+
    inc ZERO_PAGE.ADDRESS_HIGH_2
!noCarry2:
    dex
    bne drawWall

    ////////////////////////////////////////////////////////////
    // Set up sprite 0
    // X=30 starts near the left edge; Y=80 places it over the wall rows.
    // Sprite data at $3200 (pointer = $3200 / 64 = $C8)
    ////////////////////////////////////////////////////////////
    MacroEnableSprite(0)
    lda #$C8
    sta SPRITE_0.POINTER
    lda #30
    sta SPRITE_0.X
    lda #80
    sta SPRITE_0.Y

mainLoop:
    // Wait for raster line $FF for a consistent ~1 frame tick
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne mainLoop

    ////////////////////////////////////////////////////////////
    // Move the sprite based on current direction
    ////////////////////////////////////////////////////////////
    lda direction
    bne moveLeft

moveRight:
    lda SPRITE_0.X
    clc
    adc #2
    sta SPRITE_0.X
    jmp checkCollision

moveLeft:
    lda SPRITE_0.X
    sec
    sbc #2
    sta SPRITE_0.X
    // Bounce off the left boundary (X=30)
    cmp #30
    bcs checkCollision
    lda #$00            // flip back to moving right
    sta direction

checkCollision:
    // $D01F — reading clears it, so store the result before using it.
    // Bit 0 = sprite 0 hit background pixels.
    lda SPRITE_COLL_BG
    and #%00000001
    beq noCollision

    // BG collision: go back left. (Flipping the direction would trap the sprite: it
    // still overlaps the wall on the next frame, so it would flip again.)
    lda #$01
    sta direction

    // Write "hit tile!" to the bottom row (row 24, centred)
    ldx #0
!writeMsg:
    lda collisionMsg, x
    sta SCREEN.SCREEN_MEMORY + 24*40 + 15, x     // col 15 centres 10 chars on 40-wide screen
    lda #COLOR.red
    sta SCREEN.SCREEN_CHARACTER_COLOR + 24*40 + 15, x
    inx
    cpx #10
    bne !writeMsg-
    jmp mainLoop

noCollision:
    // Clear the message with spaces
    ldx #0
!clearMsg:
    lda #$20
    sta SCREEN.SCREEN_MEMORY + 24*40 + 15, x
    inx
    cpx #10
    bne !clearMsg-

    jmp mainLoop

// "hit tile!" = 10 characters (including trailing space to erase stray chars)
collisionMsg:
    .text "hit tile! "

// Sprite data at $3200 (pointer = $3200 / 64 = $C8)
*=$3200 "Sprite Data"
.byte $00,$3c,$00,$03,$c3,$c0,$06,$00
.byte $60,$0c,$00,$30,$08,$00,$10,$10
.byte $42,$10,$10,$42,$10,$10,$00,$08
.byte $20,$00,$08,$20,$00,$08,$11,$00
.byte $08,$11,$01,$10,$11,$83,$10,$18
.byte $c2,$10,$08,$6e,$10,$04,$38,$10
.byte $04,$00,$20,$04,$00,$20,$04,$00
.byte $60,$03,$ff,$c0,$00,$00,$00,$03
