// Example 17 - Math Macros
// Demonstrates the macros in src/lib/macros/math.asm
//
// Shows:
//   MacroAdd8           — add immediate to zero-page byte
//   MacroSub8           — subtract immediate from zero-page byte
//   MacroInc16          — increment a 16-bit zero-page pair
//   MacroClampByte      — clamp a value to [min, max]
//   MacroSetBit         — set one bit in a flag byte
//   MacroToggleBit      — flip one bit
//   MacroBranchIfBitClear — conditional branch on a single bit
//
// This example simulates a simple game-state machine:
//   - A score counter (16-bit) increments each frame
//   - A lives counter (clamped 0-3) decreases on FIRE
//   - A flags byte tracks game states using individual bits: P pauses (bit 0), and
//     losing the last life ends the game (bit 1)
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

// 16-bit score: the high byte must come straight after the low byte
scoreLo: .byte 0
scoreHi: .byte 0
lives:   .byte 3
gameFlags: .byte 0
prevFire:  .byte %00010000  // previous fire state (bit set = not pressed)
prevPause: .byte %00000010  // previous P key state (bit set = not pressed)

start:
    sei                 // the KERNAL's keyboard scan would disturb our own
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

    // --- P key: toggle the pause flag (keyboard row 5, bit 1) ---
    // Only act when the key's state changes, or holding P would toggle every frame.
    MacroReadKeyRow(%11011111)  // row 5
    and #%00000010              // bit 1 = P
    cmp prevPause
    beq pauseDone               // unchanged
    sta prevPause
    cmp #0
    bne pauseDone               // P was released, not pressed
    MacroToggleBit(gameFlags, FLAG_PAUSED)
pauseDone:
    MacroBranchIfBitClear(gameFlags, FLAG_PAUSED, notPaused)
    jmp showValues
notPaused:

    // Increment 16-bit score each frame
    MacroInc16(scoreLo)

    // --- Fire button: loses a life each press ---
    MacroReadJoy2()
    and #%00010000              // isolate fire bit
    cmp prevFire
    beq showValues              // unchanged
    sta prevFire
    cmp #0
    bne showValues              // fire was released, not pressed
    // Fire was just pressed — lose a life
    MacroSub8(lives, 1)
    MacroClampByte(lives, 0, 3)
    // If lives hit 0, set game-over flag
    lda lives
    bne showValues
    MacroSetBit(gameFlags, FLAG_GAMEOVER)

showValues:
    // The score needs its own routine (MacroPrintNumber only goes up to 99)
    jsr printScore
    MacroPrintNumber(4, 10, lives)
    MacroPrintNumber(6, 10, gameFlags)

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

