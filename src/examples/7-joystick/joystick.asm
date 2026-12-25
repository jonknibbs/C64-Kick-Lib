// Example 7 - Joystick Input
// Demonstrates reading joystick port 2 via CIA-1 ($DC00).
// Joystick bits are ACTIVE LOW - a 0 means the direction/button is pressed.
//
// The screen shows a ball character (screen code $51) that moves around.
// Cursor position is tracked using a zero page pointer (ADDRESS_LOW/HIGH).
//
// Key concepts:
//   - Reading CIA.PORT_A for joystick port 2
//   - Testing individual bits with AND
//   - Moving an indirect-indexed pointer around screen memory
//   - Raster-synced main loop to control movement speed

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/cia.asm"
#import "../../lib/zeropage.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

start:
    jsr KERNAL.CLEAR_SCREEN

    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR

    // Place the cursor character in the centre of the screen (row 12, col 20 = offset $01E4)
    lda #<(SCREEN.SCREEN_MEMORY + $01E4)
    sta ZERO_PAGE.ADDRESS_LOW
    lda #>(SCREEN.SCREEN_MEMORY + $01E4)
    sta ZERO_PAGE.ADDRESS_HIGH
    ldy #0
    lda #$51            // screen code for a filled circle
    sta (ZERO_PAGE.ADDRESS_LOW), y

mainLoop:
    // Wait for raster line $FF so we move at most once per frame
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne mainLoop

    // Erase current cursor position
    ldy #0
    lda #$20            // space character
    sta (ZERO_PAGE.ADDRESS_LOW), y

    // Remember this position, in case the move has to be undone
    lda ZERO_PAGE.ADDRESS_LOW
    sta ZERO_PAGE.ADDRESS_LOW_2
    lda ZERO_PAGE.ADDRESS_HIGH
    sta ZERO_PAGE.ADDRESS_HIGH_2

    // Read joystick port 2 (bits are active-low)
    lda CIA.PORT_A

    // --- Up (bit 0 = 0 means up pressed) ---
    and #%00000001
    bne checkDown
    // Move up: subtract 40 from the screen pointer
    lda ZERO_PAGE.ADDRESS_LOW
    sec
    sbc #40
    sta ZERO_PAGE.ADDRESS_LOW
    bcs checkDown
    dec ZERO_PAGE.ADDRESS_HIGH

checkDown:
    lda CIA.PORT_A
    and #%00000010
    bne checkLeft
    // Move down: add 40 to the pointer
    lda ZERO_PAGE.ADDRESS_LOW
    clc
    adc #40
    sta ZERO_PAGE.ADDRESS_LOW
    bcc checkLeft
    inc ZERO_PAGE.ADDRESS_HIGH

checkLeft:
    lda CIA.PORT_A
    and #%00000100
    bne checkRight
    // Move left: subtract 1
    lda ZERO_PAGE.ADDRESS_LOW
    sec
    sbc #1
    sta ZERO_PAGE.ADDRESS_LOW
    bcs checkRight
    dec ZERO_PAGE.ADDRESS_HIGH

checkRight:
    lda CIA.PORT_A
    and #%00001000
    bne checkBounds
    // Move right: add 1
    lda ZERO_PAGE.ADDRESS_LOW
    clc
    adc #1
    sta ZERO_PAGE.ADDRESS_LOW
    bcc checkBounds
    inc ZERO_PAGE.ADDRESS_HIGH

checkBounds:
    // Undo the move if it left the screen ($0400-$07E7). Drawing outside it would
    // overwrite other memory, including the IRQ vector at $0314.
    lda ZERO_PAGE.ADDRESS_HIGH
    cmp #>SCREEN.SCREEN_MEMORY
    bcc undoMove
    lda ZERO_PAGE.ADDRESS_LOW
    cmp #<(SCREEN.SCREEN_MEMORY + 1000)
    lda ZERO_PAGE.ADDRESS_HIGH
    sbc #>(SCREEN.SCREEN_MEMORY + 1000)
    bcc checkFire       // below the end: still on the screen
undoMove:
    lda ZERO_PAGE.ADDRESS_LOW_2
    sta ZERO_PAGE.ADDRESS_LOW
    lda ZERO_PAGE.ADDRESS_HIGH_2
    sta ZERO_PAGE.ADDRESS_HIGH

checkFire:
    lda CIA.PORT_A
    and #%00010000
    bne drawCursor
    // Fire pressed: change border colour
    inc SCREEN.BORDER_COLOR

drawCursor:
    // Draw cursor at new position
    ldy #0
    lda #$51
    sta (ZERO_PAGE.ADDRESS_LOW), y

    jmp mainLoop
