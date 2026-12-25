// Example 1 - Hello World
// Writes a message straight into screen memory, then cycles the border colour.
//
// Key concepts:
//   - Screen memory ($0400) holds one byte per character: what to show
//   - Colour RAM ($D800) holds one byte per character: which colour to use
//   - A string that ends in 0, so the loop knows where to stop

#importonce 
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"

// BasicUpstart2 adds a one-line BASIC program that starts ours, so RUN works.
BasicUpstart2(helloWorld)
*=$3000 "Hello World"

helloWorld:
    jsr KERNAL.CLEAR_SCREEN

    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR

    // Copy the message to the top left of the screen. X counts the characters.
    ldx #0
    lda message, x
!loop:
    sta SCREEN.SCREEN_MEMORY, x
    lda #COLOR.white
    sta SCREEN.SCREEN_CHARACTER_COLOR, x
    inx
    lda message, x
    cmp #0              // 0 marks the end of the message
    bne !loop-

    // Change the border colour as fast as possible, forever. The colour changes many
    // times while the screen is drawn, which makes the stripes.
!loop:
    inx
    stx SCREEN.BORDER_COLOR
    jmp !loop-

message:
    .text "hello world"
    .byte 0
