// Example 14 - Sprite Macros
// Demonstrates the macros in src/lib/macros/sprite.asm
//
// Shows:
//   MacroSetSpritePointer — compute data address / 64 at assemble time
//   MacroSetSpritePos     — set X and Y in two stores
//   MacroSetSpriteColor   — set per-sprite colour register
//   MacroSpriteDoubleSize — double size in X and Y
//   MacroSpriteSingleSize — restore to normal size
//   MacroSpriteToFront    — draw in front of background
//   MacroSpriteBehindBG   — draw behind background pixels
//   MacroSpriteXFull      — set full 9-bit X position (right half of screen)
//   MacroMoveOffScreen    — hide sprite by moving Y below visible area
//
// Sprite 0 bounces left/right, taking a step every 5 frames.
// At each end it toggles between normal size (in front of the wall) and double
// size (behind the wall).
// Sprite 1 stays on the right half of the screen (X > 255), and is hidden while
// sprite 0 is double size.

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/sprite.asm"
#import "../../lib/macros/sprite.asm"
#import "../../lib/macros/display.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

frameCount: .byte 0
pass:       .byte 0     // 0 = moving right, 1 = moving left
doubled:    .byte 0     // 0 = normal, 1 = double size

start:
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.black)
    MacroDrawVLine(5, 12, 12, $A0, COLOR.red)   // a wall for sprite 0 to pass

    // Set up sprite 0 using macros
    MacroEnableSprite(0)
    MacroSetSpritePointer(0, spriteData)    // spriteData/64 computed at assemble time
    MacroSetSpritePos(0, 40, 120)
    MacroSetSpriteColor(0, COLOR.yellow)
    MacroSpriteToFront(0)                   // draw in front of background

    // Set up sprite 1 on the RIGHT half of the screen (X > 255: needs 9-bit X)
    MacroEnableSprite(1)
    MacroSetSpritePointer(1, spriteData)
    MacroSpriteXFull(1, 280)                // X=280 — sets $D010 MSB bit for sprite 1
    lda #120
    sta SPRITE_1.Y
    MacroSetSpriteColor(1, COLOR.cyan)

mainLoop:
    // Raster-sync: one tick per frame
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne mainLoop
!past:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !past-          // wait for the line to end, or one frame would count twice

    inc frameCount
    lda frameCount
    cmp #5              // a step every 5 frames
    bne mainLoop
    lda #0
    sta frameCount

    // Move sprite 0
    lda pass
    bne moveLeft

moveRight:
    lda SPRITE_0.X
    clc
    adc #8
    sta SPRITE_0.X
    cmp #200
    bcc mainLoop
    lda #1
    sta pass
    jmp toggleSize

moveLeft:
    lda SPRITE_0.X
    sec
    sbc #8
    sta SPRITE_0.X
    cmp #40
    bcs mainLoop
    lda #0
    sta pass

toggleSize:
    // Each time we bounce, toggle between normal and double size
    lda doubled
    bne goSingle

goDouble:
    MacroSpriteDoubleSize(0)
    MacroSpriteBehindBG(0)
    MacroMoveOffScreen(1)   // hide sprite 1
    lda #1
    sta doubled
    jmp mainLoop

goSingle:
    MacroSpriteSingleSize(0)
    MacroSpriteToFront(0)
    lda #120
    sta SPRITE_1.Y          // bring sprite 1 back
    lda #0
    sta doubled
    jmp mainLoop

// Sprite data at $3200
*=$3200 "Sprite Data"
spriteData:
.byte $00,$3c,$00,$03,$c3,$c0,$06,$00
.byte $60,$0c,$00,$30,$08,$00,$10,$10
.byte $42,$10,$10,$42,$10,$10,$00,$08
.byte $20,$00,$08,$20,$00,$08,$11,$00
.byte $08,$11,$01,$10,$11,$83,$10,$18
.byte $c2,$10,$08,$6e,$10,$04,$38,$10
.byte $04,$00,$20,$04,$00,$20,$04,$00
.byte $60,$03,$ff,$c0,$00,$00,$00,$03
