// Example 19 - Timing Macros
// Demonstrates the macros in src/lib/macros/timing.asm
//
// Shows:
//   MacroWaitRasterLine — busy-wait until a specific raster line
//   MacroWaitVBlank     — two-phase wait for start of vertical blank
//   MacroWaitFrames     — busy-wait for N complete frames
//   MacroSetRasterIRQ   — full raster IRQ setup in one call
//
// The program demonstrates four timing techniques:
//
//   Row  4 (R): MacroWaitRasterLine turns the border red AT raster line 80,
//               which makes a visible split.
//
//   Row  9 (V): MacroWaitVBlank turns it black again below the screen, reliably
//               once per frame. These two run for 100 frames.
//
//   Row 14 (F): MacroWaitFrames then waits 50 frames (~1 second PAL) and a counter
//               goes up. It blocks everything else, so the split stops meanwhile.
//
//   Row 19 (I): MacroSetRasterIRQ sets up an IRQ at line $60, which blinks an
//               asterisk. It carries on during the MacroWaitFrames pause.

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/interrupt.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"
#import "../../lib/macros/timing.asm"
#import "../../lib/macros/memory.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

slowCounter:  .byte 0
splitFrames:  .byte 0      // frames of colour split left to run
irqCount:     .byte 0      // frames counted by the IRQ handler

start:
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.white)     // white, so the numbers show

    // Labels for each technique (row, col, screen code, colour)
    MacroPrintChar(4,  2, $12, COLOR.yellow)   // R  — raster line
    MacroPrintChar(9,  2, $16, COLOR.cyan)     // V  — vblank
    MacroPrintChar(14, 2, $06, COLOR.green)    // F  — frames
    MacroPrintChar(19, 2, $09, COLOR.lred)     // I  — irq

    // ---- Set up raster IRQ at line $60 ----
    MacroSetRasterIRQ($60, rasterHandler)

mainLoop:
    lda #100
    sta splitFrames     // run the colour split for 100 frames

splitLoop:
    ////////////////////////////////////////////////////////////
    // Technique 1: MacroWaitRasterLine — colour split at line 80
    // Wait for the beam to reach line 80, then change border to red.
    ////////////////////////////////////////////////////////////
    MacroWaitRasterLine(80)
    MacroSetBorderColor(COLOR.red)

    ////////////////////////////////////////////////////////////
    // Technique 2: MacroWaitVBlank — stable once-per-frame tick
    // Change border back to black — the split resets cleanly each frame.
    ////////////////////////////////////////////////////////////
    MacroWaitVBlank()
    MacroSetBorderColor(COLOR.black)

    dec splitFrames
    bne splitLoop

    ////////////////////////////////////////////////////////////
    // Technique 3: MacroWaitFrames — wait for a fixed time
    // Unlike WaitVBlank this blocks for the full duration — use it
    // for splash screens, delays, or timed sequences only.
    ////////////////////////////////////////////////////////////
    MacroWaitFrames(ZERO_PAGE.TEMP, 50)

    inc slowCounter
    lda slowCounter
    and #$0F            // cycle 0-15
    sta ZERO_PAGE.TEMP
    MacroPrintNumber(14, 5, ZERO_PAGE.TEMP)

    jmp mainLoop

////////////////////////////////////////////////////////////
// Technique 4: IRQ handler — fires at raster line $60
// Uses MacroPushAll / MacroPopAll to preserve all registers.
////////////////////////////////////////////////////////////
rasterHandler:
    MacroPushAll()

    inc irqCount
    lda irqCount
    cmp #25
    bne ackIRQ
    lda #0
    sta irqCount
    // Every 25 frames, swap the character at (19, 5) between '*' and a space
    lda SCREEN.SCREEN_MEMORY + 19*40 + 5
    eor #$2A ^ $20
    sta SCREEN.SCREEN_MEMORY + 19*40 + 5

ackIRQ:
    // Acknowledge and chain
    lda #$01
    sta INTERRUPT.STATUS
    MacroPopAll()
    jmp INTERRUPT.SYS_IRQ_HANDLER
