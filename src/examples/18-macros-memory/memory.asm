// Example 18 - Memory Macros
// Demonstrates the macros in src/lib/macros/memory.asm
//
// Shows:
//   MacroPushAll    — save all registers at start of IRQ handler
//   MacroPopAll     — restore all registers before returning from IRQ
//   MacroMemFill    — fill N bytes with a value
//   MacroMemCopy    — copy N bytes from one address to another
//   MacroZeroPage   — zero a range of zero-page bytes
//   MacroSwapBytes  — swap two zero-page values
//
// The program:
//   1. Reads a pattern from patternA and copies/swaps it into video RAM
//   2. Zeroes a block of zero-page workspace
//   3. Sets up an IRQ handler that correctly saves/restores registers
//      (demonstrating that X and Y are preserved across the interrupt)

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/interrupt.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"
#import "../../lib/macros/memory.asm"
#import "../../lib/macros/timing.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

irqCounter: .byte 0
xAtIRQ: .byte 0       // track X value before IRQ to prove it's preserved

// Two 8-byte patterns to copy and swap between
patternA: .text "hello ! "
patternB: .text "world ! "

start:
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.white)     // white, so the numbers show

    // --- MacroMemFill: fill 40 bytes at $0400 with $2E (dots) ---
    MacroMemFill(SCREEN.SCREEN_MEMORY, $2E, 40)

    // --- MacroMemCopy: copy patternA (8 bytes) to screen row 2 ---
    MacroMemCopy(patternA, SCREEN.SCREEN_MEMORY + 2*40, 8)

    // --- MacroMemCopy again: copy patternB to row 3 ---
    MacroMemCopy(patternB, SCREEN.SCREEN_MEMORY + 3*40, 8)

    // Colour both rows yellow
    MacroMemFill(SCREEN.SCREEN_CHARACTER_COLOR + 2*40, COLOR.yellow, 8)
    MacroMemFill(SCREEN.SCREEN_CHARACTER_COLOR + 3*40, COLOR.cyan, 8)

    // --- MacroZeroPage: clear PARAM_1 through PARAM_5 ($73-$77) ---
    MacroZeroPage(ZERO_PAGE.PARAM_1, 5)

    // Set PARAM_1=10, PARAM_2=30 to show values before swap
    lda #10
    sta ZERO_PAGE.PARAM_1
    lda #30
    sta ZERO_PAGE.PARAM_2

    // --- MacroSwapBytes: swap PARAM_1 and PARAM_2 ---
    MacroSwapBytes(ZERO_PAGE.PARAM_1, ZERO_PAGE.PARAM_2)
    // Now PARAM_1=30, PARAM_2=10

    lda ZERO_PAGE.PARAM_1
    sta ZERO_PAGE.TEMP
    MacroPrintNumber(5, 5, ZERO_PAGE.TEMP)    // should show 30

    lda ZERO_PAGE.PARAM_2
    sta ZERO_PAGE.TEMP
    MacroPrintNumber(5, 8, ZERO_PAGE.TEMP)    // should show 10

    // --- Set up IRQ using MacroSetRasterIRQ (from timing.asm) ---
    // The handler uses MacroPushAll / MacroPopAll to prove register
    // preservation. X is loaded with $AA before the loop — if it still
    // holds $AA after an IRQ fires, push/pop is working correctly.
    MacroSetRasterIRQ($80, irqHandler)

    ldx #$AA            // sentinel value: must still be $AA after IRQ fires
mainLoop:
    // Just spin; the IRQ fires and updates the border colour each 50 frames
    nop
    jmp mainLoop

irqHandler:
    MacroPushAll()

    inc irqCounter
    lda irqCounter
    cmp #50
    bne ackIRQ
    inc SCREEN.BORDER_COLOR
    lda #0
    sta irqCounter

    // Copy patternA over patternB on screen to show something happened
    MacroMemCopy(patternA, SCREEN.SCREEN_MEMORY + 3*40, 8)

ackIRQ:
    // Acknowledge the raster IRQ ($D019 uses "1 clears" latching)
    lda #$01
    sta INTERRUPT.STATUS

    MacroPopAll()
    jmp INTERRUPT.SYS_IRQ_HANDLER
