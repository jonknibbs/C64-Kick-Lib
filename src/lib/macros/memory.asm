// memory.asm — Memory manipulation and register save/restore macros
// Requires: zeropage.asm (for MacroMemCopy which needs two pointer pairs)
//
// MacroMemFill and MacroMemCopy support counts of 1–255 bytes.
// For larger blocks (e.g. copying a full charset), write a dedicated
// subroutine using the zero-page pointer technique shown in example 10.

#importonce

////////////////////////////////////////////////////////////
// MacroPushAll()
// Save all CPU registers to the stack in the correct order.
// MUST be the very first thing in an IRQ handler or any subroutine
// that must not disturb the caller's register state.
// Order: A → X → Y (reversed on pop).
// No clobbers — that's the whole point.
////////////////////////////////////////////////////////////
.macro MacroPushAll() {
    pha                     // push A
    txa
    pha                     // push X (via A)
    tya
    pha                     // push Y (via A)
}

////////////////////////////////////////////////////////////
// MacroPopAll()
// Restore all CPU registers from the stack.
// MUST be called in reverse order of MacroPushAll, immediately before
// 'rti' in an IRQ handler or 'rts' in a register-preserving subroutine.
// Clobbers: A, X, Y (restores them from the stack, which is the intent)
////////////////////////////////////////////////////////////
.macro MacroPopAll() {
    pla
    tay                     // restore Y
    pla
    tax                     // restore X
    pla                     // restore A
}

////////////////////////////////////////////////////////////
// MacroMemFill(dstAddr, value, count)
// Fill 'count' bytes starting at 'dstAddr' with 'value'.
// count must be 1–255. For count=256 use a dedicated loop with dex/bpl.
// dstAddr is an absolute address (not zero-page pointer).
// Useful for clearing sprite data areas, tile maps, or small buffers.
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroMemFill(dstAddr, value, count) {
    lda #value
    ldx #0
!mfLoop:
    sta dstAddr, x
    inx
    cpx #count
    bne !mfLoop-
}

////////////////////////////////////////////////////////////
// MacroMemCopy(srcAddr, dstAddr, count)
// Copy 'count' bytes from 'srcAddr' to 'dstAddr'.
// count must be 1–255. Regions must not overlap (or dst > src for safety).
// Useful for swapping tile maps, copying animation frames into sprite RAM.
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroMemCopy(srcAddr, dstAddr, count) {
    ldx #0
!mcLoop:
    lda srcAddr, x
    sta dstAddr, x
    inx
    cpx #count
    bne !mcLoop-
}

////////////////////////////////////////////////////////////
// MacroZeroPage(zpAddr, count)
// Zero out 'count' bytes starting at zero-page address 'zpAddr'.
// count must be 1–255.
// Useful for resetting a block of game variables at startup or level reset.
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroZeroPage(zpAddr, count) {
    lda #$00
    ldx #0
!zpLoop:
    sta zpAddr, x
    inx
    cpx #count
    bne !zpLoop-
}

////////////////////////////////////////////////////////////
// MacroSwapBytes(zpA, zpB)
// Swap the values of two zero-page bytes using ZERO_PAGE.TEMP as scratch.
// Requires ZERO_PAGE.TEMP to be free.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSwapBytes(zpA, zpB) {
    lda zpA
    sta ZERO_PAGE.TEMP
    lda zpB
    sta zpA
    lda ZERO_PAGE.TEMP
    sta zpB
}
