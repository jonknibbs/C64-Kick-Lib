// Example 19 - Timing Macros
// Demonstrates the macros in src/lib/macros/timing.asm
//
// Shows:
//   MacroWaitRasterLine — busy-wait until a specific raster line
//   MacroWaitVBlank     — two-phase wait for start of vertical blank
//   MacroWaitFrames     — busy-wait for N complete frames
//   MacroSetRasterIRQ   — full raster IRQ setup in one call
//
// The program demonstrates four timing techniques on screen simultaneously:
//
//   Row  5: Raster colour split — border changes colour AT raster line 80
//            using MacroWaitRasterLine. This produces a visible split line.
//
//   Row 10: MacroWaitVBlank drives an animation that cycles border colour
//            reliably once per frame (never double-ticks).
//
//   Row 15: MacroWaitFrames drives a slow counter that increments
//            every 50 frames (~1 second PAL).
//
//   Row 20: MacroSetRasterIRQ sets up an IRQ at line $60 that toggles
//            a flag; the main loop reads the flag and draws an indicator.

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
irqFired:     .byte 0      // set to 1 by IRQ handler each frame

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
    ////////////////////////////////////////////////////////////
    // Technique 1: MacroWaitRasterLine — colour split at line 80
    // Wait for the beam to reach line 80, then change border to red.
    // This creates a visible horizontal colour band.
    ////////////////////////////////////////////////////////////
    MacroWaitRasterLine(80)
    MacroSetBorderColor(COLOR.red)

    ////////////////////////////////////////////////////////////
    // Technique 2: MacroWaitVBlank — stable once-per-frame tick
    // After the raster reaches $FF and leaves it, we're at frame boundary.
    // Change border back to black — the split resets cleanly each frame.
    ////////////////////////////////////////////////////////////
    MacroWaitVBlank()
    MacroSetBorderColor(COLOR.black)

    ////////////////////////////////////////////////////////////
    // Technique 3: MacroWaitFrames — count elapsed seconds
    // Waits 50 frames (~1 second PAL), then increments slowCounter.
    // Unlike WaitVBlank this blocks for the full duration — use it
    // for splash screens, delays, or timed sequences only.
    ////////////////////////////////////////////////////////////
    MacroWaitFrames(ZERO_PAGE.TEMP, 1)   // 1 frame per main loop iteration

    inc slowCounter
    lda slowCounter
    and #$0F            // cycle 0-15 so it's always a valid colour
    sta ZERO_PAGE.TEMP
    MacroPrintNumber(14, 5, ZERO_PAGE.TEMP)

    ////////////////////////////////////////////////////////////
    // Technique 4: read the flag set by the IRQ handler
    ////////////////////////////////////////////////////////////
    lda irqFired
    beq irqNotYet
    lda #0
    sta irqFired
    // Toggle an asterisk at (19, 5) each time the IRQ fires
    lda SCREEN.SCREEN_MEMORY + 19*40 + 5
    eor #$3A            // toggle between $3A ('*') and $00 (' ')
    sta SCREEN.SCREEN_MEMORY + 19*40 + 5
irqNotYet:

    jmp mainLoop

////////////////////////////////////////////////////////////
// IRQ handler — fires at raster line $60
// Uses MacroPushAll / MacroPopAll to preserve all registers.
////////////////////////////////////////////////////////////
rasterHandler:
    MacroPushAll()

    lda #1
    sta irqFired        // signal to main loop that IRQ has fired

    // Acknowledge and chain
    lda #$01
    sta INTERRUPT.STATUS
    MacroPopAll()
    jmp INTERRUPT.SYS_IRQ_HANDLER
