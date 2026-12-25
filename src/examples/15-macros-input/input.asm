// Example 15 - Input Macros
// Demonstrates the macros in src/lib/macros/input.asm
//
// Shows:
//   MacroReadJoy2      — load joystick 2 state into A
//   MacroBranchIfUp    — branch if up pressed (re-read before each test)
//   MacroBranchIfDown  — branch if down pressed
//   MacroBranchIfLeft  — branch if left pressed
//   MacroBranchIfRight — branch if right pressed
//   MacroBranchIfFire  — branch if fire pressed
//   MacroReadKeyRow    — scan a keyboard matrix row
//
// IMPORTANT: Each MacroBranchIfXxx corrupts A (it performs AND to isolate
// the bit). You must call MacroReadJoy2 again before each direction test.
//
// A ball character moves around the screen. Fire changes its colour.
// The SPACE key (keyboard row 7, bit 4) shows an on-screen indicator.

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/cia.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"
#import "../../lib/macros/input.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

cursorColor: .byte COLOR.white

start:
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.black)

    // Place cursor at centre of screen
    lda #<(SCREEN.SCREEN_MEMORY + 12*40 + 19)
    sta ZERO_PAGE.ADDRESS_LOW
    lda #>(SCREEN.SCREEN_MEMORY + 12*40 + 19)
    sta ZERO_PAGE.ADDRESS_HIGH

    // Draw "JOY2" label at top
    MacroPrintChar(0, 0, $0A, COLOR.yellow)   // J
    MacroPrintChar(0, 1, $0F, COLOR.yellow)   // O
    MacroPrintChar(0, 2, $19, COLOR.yellow)   // Y
    MacroPrintChar(0, 3, $32, COLOR.yellow)   // 2

mainLoop:
    // Wait for raster line $FF (one frame tick)
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne mainLoop

    // Erase old cursor position
    ldy #0
    lda #$20
    sta (ZERO_PAGE.ADDRESS_LOW), y

    // Remember this position, in case the move has to be undone
    lda ZERO_PAGE.ADDRESS_LOW
    sta ZERO_PAGE.ADDRESS_LOW_2
    lda ZERO_PAGE.ADDRESS_HIGH
    sta ZERO_PAGE.ADDRESS_HIGH_2

    // ---- UP ----
    MacroReadJoy2()
    MacroBranchIfUp(doUp)
    jmp checkDown
doUp:
    lda ZERO_PAGE.ADDRESS_LOW
    sec
    sbc #40
    sta ZERO_PAGE.ADDRESS_LOW
    bcs checkDown
    dec ZERO_PAGE.ADDRESS_HIGH

    // ---- DOWN ----
checkDown:
    MacroReadJoy2()
    MacroBranchIfDown(doDown)
    jmp checkLeft
doDown:
    lda ZERO_PAGE.ADDRESS_LOW
    clc
    adc #40
    sta ZERO_PAGE.ADDRESS_LOW
    bcc checkLeft
    inc ZERO_PAGE.ADDRESS_HIGH

    // ---- LEFT ----
checkLeft:
    MacroReadJoy2()
    MacroBranchIfLeft(doLeft)
    jmp checkRight
doLeft:
    lda ZERO_PAGE.ADDRESS_LOW
    sec
    sbc #1
    sta ZERO_PAGE.ADDRESS_LOW
    bcs checkRight
    dec ZERO_PAGE.ADDRESS_HIGH

    // ---- RIGHT ----
checkRight:
    MacroReadJoy2()
    MacroBranchIfRight(doRight)
    jmp checkBounds
doRight:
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

    // ---- FIRE — cycle cursor colour ----
checkFire:
    MacroReadJoy2()
    MacroBranchIfFire(doFire)
    jmp checkSpace
doFire:
    inc cursorColor
    lda cursorColor
    and #$0F            // keep in range 0-15
    sta cursorColor

    // ---- SPACE KEY — keyboard row 7, bit 4 ----
    // Row mask $7F selects row 7 of the C64 keyboard matrix.
    // Bit 4 of PORT_B = space bar (active low).
checkSpace:
    MacroReadKeyRow(%01111111)   // row 7
    and #%00010000               // bit 4 = space
    bne noSpace
    // Space is held: print indicator
    MacroPrintChar(24, 38, $2A, COLOR.green)  // '*'
    jmp drawCursor
noSpace:
    MacroPrintChar(24, 38, $20, COLOR.black)  // erase

    // Draw cursor with current colour
drawCursor:
    ldy #0
    lda #$51            // filled circle character
    sta (ZERO_PAGE.ADDRESS_LOW), y

    // Also write its colour into colour RAM (offset colour RAM from screen RAM)
    lda ZERO_PAGE.ADDRESS_LOW
    clc
    adc #<(SCREEN.SCREEN_CHARACTER_COLOR - SCREEN.SCREEN_MEMORY)
    sta ZERO_PAGE.ADDRESS_LOW_2
    lda ZERO_PAGE.ADDRESS_HIGH
    adc #>(SCREEN.SCREEN_CHARACTER_COLOR - SCREEN.SCREEN_MEMORY)
    sta ZERO_PAGE.ADDRESS_HIGH_2
    ldy #0
    lda cursorColor
    sta (ZERO_PAGE.ADDRESS_LOW_2), y

    jmp mainLoop
