// Example 9 - Sprite Collision Detection
// Builds on example 3 (enabling sprites).
// Two sprites are placed on screen. Sprite 0 moves across the screen
// each frame. When it overlaps sprite 1, SPRITE_COLL_SPRITE ($D01E) will
// have both bits 0 and 1 set.
//
// Key concepts:
//   - Enabling and positioning multiple sprites
//   - Moving a sprite position each frame via raster sync
//   - Reading SPRITE_COLL_SPRITE to detect sprite-sprite overlap
//     IMPORTANT: reading $D01E clears the register, so read it once and
//     store the result if you need it multiple times per frame.
//   - Reading SPRITE_COLL_BG for sprite-background collisions
//   - Writing a text message to screen memory and colour RAM using X-indexed loop
//     "collision detected" is written to the bottom row (row 24) when a collision
//     occurs, and cleared with spaces when the sprites are not overlapping.

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/sprite.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

start:
    jsr KERNAL.CLEAR_SCREEN

    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR
    lda #COLOR.white
    sta SCREEN.BORDER_COLOR

    // Enable sprites 0 and 1
    MacroEnableSprite(0)
    MacroEnableSprite(1)

    // Point both sprite pointers at the sprite data block ($3200 / 64 = $C8)
    lda #$C8
    sta SPRITE_0.POINTER
    sta SPRITE_1.POINTER

    // Position sprite 0 starting at the left edge (X=30, Y=100)
    lda #30
    sta SPRITE_0.X
    lda #100
    sta SPRITE_0.Y

    // Position sprite 1 stationary in the centre (X=160, Y=100)
    lda #160
    sta SPRITE_1.X
    lda #100
    sta SPRITE_1.Y

mainLoop:
    // Wait for raster line $FF (one tick per frame, ~50/60Hz)
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne mainLoop

    // Move sprite 0 right by 2 pixels each frame
    lda SPRITE_0.X
    clc
    adc #2
    sta SPRITE_0.X
    // Wrap X back to 30 when it passes ~230 (sprite 0 screen edge)
    cmp #230
    bcc checkCollision
    lda #30
    sta SPRITE_0.X

checkCollision:
    // Read $D01E — IMPORTANT: this clears the register on read.
    // Bit 0 = sprite 0 involved in collision, bit 1 = sprite 1 involved.
    lda SPRITE_COLL_SPRITE
    and #%00000011      // Check bits for sprite 0 and sprite 1
    beq noCollision

    // Collision! Write "collision detected" to the bottom row (row 24, centred).
    ldx #0
!writeMsg:
    lda collisionMsg, x
    sta SCREEN.SCREEN_MEMORY + 24*40 + 11, x     // row 24, col 11 centres 18 chars on 40-wide screen
    lda #COLOR.red
    sta SCREEN.SCREEN_CHARACTER_COLOR + 24*40 + 11, x
    inx
    cpx #18                                       // "collision detected" is 18 characters
    bne !writeMsg-
    jmp mainLoop

noCollision:
    // No collision: clear the message by writing spaces to same row/column range.
    ldx #0
!clearMsg:
    lda #$20                                      // space character
    sta SCREEN.SCREEN_MEMORY + 24*40 + 11, x
    inx
    cpx #18
    bne !clearMsg-

    jmp mainLoop

// Message data — written to screen RAM when collision is detected.
// .text in KickAssembler produces screen codes compatible with C64 screen RAM.
collisionMsg:
    .text "collision detected"  // 18 characters, no null terminator needed (length is hardcoded above)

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
