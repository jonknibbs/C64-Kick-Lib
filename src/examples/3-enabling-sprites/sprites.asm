// Example 3 - Enabling Sprites
// Shows one sprite and moves it down the screen, one pixel per frame.
//
// Key concepts:
//   - Turning a sprite on with MacroEnableSprite
//   - Setting its position with the X and Y registers
//   - Sprite data is 63 bytes: 21 rows of 3 bytes, one bit per pixel
//   - The sprite pointer says where the data is: its address divided by 64

#importonce 
#import "../../lib/screen.asm"
#import "../../lib/sprite.asm"
#import "../../lib/kernal.asm"

// BasicUpstart2 adds a one-line BASIC program that starts ours, so RUN works.
BasicUpstart2(start)
*=$3000 "Program Start"

start:

    lda #BLACK
    sta SCREEN.SCREEN_COLOR
    jsr KERNAL.CLEAR_SCREEN

    MacroEnableSprite(0)

    // Position: 100 across, 100 down
    lda #100
    sta SPRITE_0.X
    lda #100
    sta SPRITE_0.Y
    // Point the sprite at its data: $3200 / 64 = $C8
    lda #$C8
    sta SPRITE_0.POINTER

    // Once a frame, move down by one pixel. Y wraps from 255 to 0, so the sprite
    // comes back at the top.
!loop:
    lda SCREEN.RASTER_LINE
    cmp #$64
    bne !loop-
    inc SPRITE_0.Y
!past:
    lda SCREEN.RASTER_LINE
    cmp #$64
    beq !past-          // wait for the line to end, so this runs once a frame
    jmp !loop-


*=$3200 "Sprite Data"
testSprite:
.byte $00,$3c,$00,$03,$c3,$c0,$06,$00
.byte $60,$0c,$00,$30,$08,$00,$10,$10
.byte $42,$10,$10,$42,$10,$10,$00,$08
.byte $20,$00,$08,$20,$00,$08,$11,$00
.byte $08,$11,$01,$10,$11,$83,$10,$18
.byte $c2,$10,$08,$6e,$10,$04,$38,$10
.byte $04,$00,$20,$04,$00,$20,$04,$00
.byte $60,$03,$ff,$c0,$00,$00,$00,$03