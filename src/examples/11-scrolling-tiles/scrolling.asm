#importonce 
#import "../../lib/screen.asm"
#import "../../lib/sprite.asm"
#import "../../lib/kernal.asm"
#import "../../lib/zeropage.asm"

*=$1000 "Lookup Tables"
#import "../../tables/screenRows.asm"

scrollX: .byte $00
counter: .byte $00

.label  screenControlRegister2 = $D016 //Bits 0-2 horizontal scroll.

BasicUpstart2(start)
*=$3000 "Program Start"

start:

    jsr KERNAL.CLEAR_SCREEN
    lda #$01
    sta SCREEN.SCREEN_MEMORY // Write A to the screen memory

    // Write B at the start of the 9th row
    ldx #$08
    lda SCREEN_TABLE.LOW, x // Load the low byte of the screen address.
    sta ZERO_PAGE.ADDRESS_LOW // Store the low byte of the screen address in the zero page.
    lda SCREEN_TABLE.HIGH, x // Load the high byte of the screen address.
    sta ZERO_PAGE.ADDRESS_HIGH // Store the high byte of the screen address in the zero page.
    ldy #$0F
    lda #$01
    
    !loop:
        sta (ZERO_PAGE.ADDRESS_LOW), y // Store A at the screen address.
        dey
        bne !loop- // Zero flag is set if Y is zero, otherwise branch to !aloop.

    !loop:
        lda SCREEN.RASTER_LINE
        cmp #$64
        bne !loop-
        inc counter
        lda counter
        cmp #$20
        bne !loop-
        lda #$00
        sta counter

        inc scrollX
        lda scrollX
        and #%00000111 // Keep only the 3 least significant bits.
        sta scrollX
        lda SCREEN.SCREEN_MEMORY
        and #%11111000
        ora scrollX
        sta SCREEN.SCREEN_MEMORY
        sta SCREEN.BORDER_COLOR
        ora screenControlRegister2 // Combine the 3 least significant bits with the current value of the screen control register 2.
        sta screenControlRegister2 // Store the new value in the screen control register 2.
        
        jmp !loop-
