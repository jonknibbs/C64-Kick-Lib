// timing.asm — Frame timing and IRQ setup macros
// Requires: screen.asm, interrupt.asm
//
// The C64 PAL display runs at ~50Hz; NTSC at ~60Hz.
// MacroWaitFrames uses raster line $FF as a frame marker.
// MacroSetRasterIRQ performs the full 10-instruction setup sequence that
// would otherwise be written out manually in each program that uses IRQs.

#importonce

////////////////////////////////////////////////////////////
// MacroWaitRasterLine(line)
// Busy-wait until the VIC-II raster reaches a specific line.
// 'line' must be 0–255 (this macro does not set the MSB for lines > 255).
// Good for precisely timed single-shot raster effects.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroWaitRasterLine(line) {
!wrlWait:
    lda SCREEN.RASTER_LINE
    cmp #line
    bne !wrlWait-
}

////////////////////////////////////////////////////////////
// MacroWaitVBlank()
// Busy-wait for the start of vertical blank (raster line $FF then past it).
// Two-phase: wait FOR $FF, then wait PAST $FF. This prevents false triggers
// if the code is already executing at line $FF when the macro is entered.
// Use at the top of a main game loop for a consistent once-per-frame tick.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroWaitVBlank() {
!wvbWaitFor:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne !wvbWaitFor-        // spin until we hit line $FF
!wvbWaitPast:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !wvbWaitPast-       // spin until we leave line $FF (frame boundary crossed)
}

////////////////////////////////////////////////////////////
// MacroWaitFrames(zpCounter, frames)
// Busy-wait for 'frames' complete VBlank cycles.
// Stores 'frames' in zpCounter (a zero-page byte) and decrements it once
// per VBlank until it reaches zero.
// Maximum wait: 255 frames (~5 seconds PAL / ~4.25 seconds NTSC).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroWaitFrames(zpCounter, frames) {
    lda #frames
    sta zpCounter
!wfOuter:
    MacroWaitVBlank()
    dec zpCounter
    bne !wfOuter-
}

////////////////////////////////////////////////////////////
// MacroSetRasterIRQ(line, handlerAddr)
// Full raster IRQ setup in one macro call:
//   1. sei — disable interrupts while configuring
//   2. Disable CIA-1 timer interrupts (they fire by default and interfere)
//   3. Enable VIC-II raster interrupt in $D01A
//   4. Set the target raster line in $D011/$D012
//   5. Write the handler address to the IRQ vector ($0314/$0315)
//   6. cli — re-enable interrupts
//
// 'line' must be 0–255 (this macro always clears the MSB bit for lines 0–255).
// For lines 256–311 the MSB must be set manually in $D011 after calling this.
//
// Your handler MUST:
//   - Call MacroPushAll at the top
//   - Acknowledge the IRQ: lda #$01 / sta INTERRUPT.STATUS
//   - Call MacroPopAll before jmp INTERRUPT.SYS_IRQ_HANDLER
//
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetRasterIRQ(line, handlerAddr) {
    sei                             // disable interrupts during setup

    lda #%01111111
    sta INTERRUPT.REG               // disable CIA-1 timer interrupts ($DC0D)

    lda INTERRUPT.RASTER_SPRITE_INT_REG
    ora #%00000001                  // enable VIC raster interrupt (bit 0)
    sta INTERRUPT.RASTER_SPRITE_INT_REG

    lda INTERRUPT.RASTER_LINE_MSB
    and #%01111111                  // clear MSB (raster line is 0–255)
    sta INTERRUPT.RASTER_LINE_MSB

    lda #line
    sta INTERRUPT.RASTER_LINE       // set target raster line

    lda #<handlerAddr
    sta INTERRUPT.EXECUTION_LOW     // IRQ vector low byte ($0314)
    lda #>handlerAddr
    sta INTERRUPT.EXECUTION_HIGH    // IRQ vector high byte ($0315)

    cli                             // re-enable interrupts
}
