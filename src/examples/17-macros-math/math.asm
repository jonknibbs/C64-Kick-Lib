// Example 17 - Math Macros
// Demonstrates the macros in src/lib/macros/math.asm
//
// Shows:
//   MacroAdd8           — add immediate to zero-page byte
//   MacroSub8           — subtract immediate from zero-page byte
//   MacroInc16          — increment a 16-bit zero-page pair
//   MacroDec16          — decrement a 16-bit zero-page pair
//   MacroClampByte      — clamp a value to [min, max]
//   MacroSetBit         — set one bit in a flag byte
//   MacroClearBit       — clear one bit in a flag byte
//   MacroToggleBit      — flip one bit
//   MacroBranchIfBitClear — conditional branch on a single bit
//
// This example simulates a simple game-state machine:
//   - A score counter (16-bit) increments each frame
//   - A lives counter (clamped 0-3) decreases on FIRE
//   - A flags byte tracks game states (paused, game-over, etc.) using individual bits
//   - Current values are shown on screen as decimal digits

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/cia.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"
#import "../../lib/macros/math.asm"
#import "../../lib/macros/input.asm"

// Game flag bit definitions
.label FLAG_PAUSED    = 0   // bit 0 of gameFlags = paused
.label FLAG_GAMEOVER  = 1   // bit 1 of gameFlags = game over

BasicUpstart2(start)
*=$3000 "Program Start"

// score stored as 16-bit: scoreLo ($73) + scoreHi ($74) = PARAM_1/PARAM_2
scoreLo: .byte 0
scoreHi: .byte 0
lives:   .byte 3
gameFlags: .byte 0
prevFire:  .byte 1      // previous fire state (start as not-pressed = 1)

start:
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.white)     // white, so the numbers show

    // Draw labels on screen (screen codes)
    MacroPrintChar(2, 2, $13, COLOR.yellow)    // S
    MacroPrintChar(2, 3, $03, COLOR.yellow)    // C
    MacroPrintChar(2, 4, $0F, COLOR.yellow)    // O
    MacroPrintChar(2, 5, $12, COLOR.yellow)    // R
    MacroPrintChar(2, 6, $05, COLOR.yellow)    // E

    MacroPrintChar(4, 2, $0C, COLOR.cyan)      // L
    MacroPrintChar(4, 3, $09, COLOR.cyan)      // I
    MacroPrintChar(4, 4, $16, COLOR.cyan)      // V
    MacroPrintChar(4, 5, $05, COLOR.cyan)      // E
    MacroPrintChar(4, 6, $13, COLOR.cyan)      // S

    MacroPrintChar(6, 2, $06, COLOR.green)     // F
    MacroPrintChar(6, 3, $0C, COLOR.green)     // L
    MacroPrintChar(6, 4, $01, COLOR.green)     // A
    MacroPrintChar(6, 5, $07, COLOR.green)     // G
    MacroPrintChar(6, 6, $13, COLOR.green)     // S

mainLoop:
    // Raster sync
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne mainLoop

    // Check if game over — stop updating if so
    // (haltGame is too far for a branch, which reaches 127 bytes, so branch over a jmp)
    MacroBranchIfBitClear(gameFlags, FLAG_GAMEOVER, stillPlaying)
    jmp haltGame
stillPlaying:

    // Increment 16-bit score each frame
    MacroInc16(scoreLo)

    // Display the score (MacroPrintNumber only goes up to 99)
    jsr printScore

    // Display lives (clamped to 0-3)
    lda lives
    sta ZERO_PAGE.TEMP
    MacroPrintNumber(4, 10, ZERO_PAGE.TEMP)

    // --- Fire button: loses a life each press ---
    // Edge detect: only act on new press (prevFire was 1, now 0)
    MacroReadJoy2()
    and #%00010000              // isolate fire bit
    tax                         // save current state in X
    txa
    eor prevFire                // XOR with previous: bit set if state changed
    and #%00010000              // mask to fire bit
    beq noFireChange            // unchanged
    txa
    bne noFireChange            // current state is 1 = not pressed, ignore release
    // Fire was just pressed — lose a life
    MacroSub8(lives, 1)
    MacroClampByte(lives, 0, 3)
    // If lives hit 0, set game-over flag
    lda lives
    bne noFireChange
    MacroSetBit(gameFlags, FLAG_GAMEOVER)
noFireChange:
    stx prevFire

    // --- P key: toggle pause flag (keyboard row 4, bit 2) ---
    MacroReadKeyRow(%11101111)  // row 4
    and #%00000100              // bit 2 = P
    bne notPaused
    MacroToggleBit(gameFlags, FLAG_PAUSED)
notPaused:

    // Display flags byte as decimal
    lda gameFlags
    sta ZERO_PAGE.TEMP
    MacroPrintNumber(6, 10, ZERO_PAGE.TEMP)

    jmp mainLoop

haltGame:
    MacroSetBorderColor(COLOR.red)
!halt:
    jmp !halt-

// Print the 16-bit score as five decimal digits at row 2, column 10.
// For each power of ten, count how many times it can be taken away.
printScore:
    lda scoreLo
    sta ZERO_PAGE.PARAM_1
    lda scoreHi
    sta ZERO_PAGE.PARAM_2
    ldy #0                      // Y = digit, from the left
!nextDigit:
    ldx #$30                    // screen code for '0'
!subtract:
    sec
    lda ZERO_PAGE.PARAM_1
    sbc powersLo, y
    sta ZERO_PAGE.TEMP
    lda ZERO_PAGE.PARAM_2
    sbc powersHi, y
    bcc !digitDone+             // went below zero: this digit is finished
    sta ZERO_PAGE.PARAM_2
    lda ZERO_PAGE.TEMP
    sta ZERO_PAGE.PARAM_1
    inx
    bne !subtract-              // always taken
!digitDone:
    txa
    sta SCREEN.SCREEN_MEMORY + 2*40 + 10, y
    iny
    cpy #5
    bne !nextDigit-
    rts

powersLo: .byte <10000, <1000, <100, <10, <1
powersHi: .byte >10000, >1000, >100, >10, >1

