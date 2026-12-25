// Example 2 - Waiting for the Raster
// Changes the border colour once per frame, always at the same height on the screen.
//
// Key concepts:
//   - The screen is drawn line by line, 50 (PAL) or 60 (NTSC) times a second
//   - SCREEN.RASTER_LINE ($D012) tells you which line is being drawn
//   - Waiting for one line gives a program a steady speed

#importonce 
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"

// BasicUpstart2 adds a one-line BASIC program that starts ours, so RUN works.
BasicUpstart2(start)
*=$3000 "Program Start"

start:

    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR
    jsr KERNAL.CLEAR_SCREEN

    // Copy the message to the top left of the screen (see example 1)
    ldx #0
    lda message, x
!loop:
    sta SCREEN.SCREEN_MEMORY, x
    inx
    lda message, x
    cmp #0
    bne !loop-

    // Wait until line $64 (100) is being drawn, then change the border colour
!loop:
    lda SCREEN.RASTER_LINE
    cmp #$64
    bne !loop-
    inc SCREEN.BORDER_COLOR
!past:
    lda SCREEN.RASTER_LINE
    cmp #$64
    beq !past-          // wait for the line to end, so this runs once a frame
    jmp !loop-

message:
    .text "hello world"
    .byte 0
