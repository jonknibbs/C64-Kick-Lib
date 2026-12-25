#importonce 
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

start:

    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR
    jsr KERNAL.CLEAR_SCREEN

    ldx #0
    lda message, x
!loop:
    sta SCREEN.SCREEN_MEMORY, x
    inx
    lda message, x
    cmp #0
    bne !loop-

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
