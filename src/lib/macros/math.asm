// math.asm — Arithmetic and logic macros
// No external lib dependencies.
//
// All operations work on zero-page bytes unless stated otherwise.
// 16-bit operations assume the low byte and high byte are stored in
// adjacent zero-page locations (zpLo at address N, high at N+1),
// matching the convention used in zeropage.asm (PARAM_1/PARAM_2 etc.).

#importonce

////////////////////////////////////////////////////////////
// MacroAdd8(zpDest, value)
// Add a compile-time immediate value to a zero-page byte, result in the
// same location. Carry is cleared before the addition.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroAdd8(zpDest, value) {
    clc
    lda zpDest
    adc #value
    sta zpDest
}

////////////////////////////////////////////////////////////
// MacroSub8(zpDest, value)
// Subtract a compile-time immediate value from a zero-page byte.
// Sets carry before the subtraction (6502 convention).
// Borrow occurs if the result underflows (carry will be clear after).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSub8(zpDest, value) {
    sec
    lda zpDest
    sbc #value
    sta zpDest
}

////////////////////////////////////////////////////////////
// MacroInc16(zpLo)
// Increment a 16-bit value stored in two adjacent zero-page bytes.
// zpLo is the low byte; zpLo+1 is the high byte.
// Correctly propagates the carry from low to high byte.
// Clobbers: nothing (uses inc/bne, no register load needed)
////////////////////////////////////////////////////////////
.macro MacroInc16(zpLo) {
    inc zpLo
    bne !inc16skip+
    inc zpLo + 1            // only increment high byte if low overflowed from $FF to $00
!inc16skip:
}

////////////////////////////////////////////////////////////
// MacroDec16(zpLo)
// Decrement a 16-bit value stored in two adjacent zero-page bytes.
// Correctly borrows from the high byte when the low byte underflows.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroDec16(zpLo) {
    lda zpLo
    bne !dec16skip+
    dec zpLo + 1            // borrow: low byte is $00 so high byte decrements
!dec16skip:
    dec zpLo
}

////////////////////////////////////////////////////////////
// MacroClampByte(zpVal, minVal, maxVal)
// Clamp a zero-page byte to [minVal, maxVal].
// If the value is below minVal it is set to minVal.
// If the value is above maxVal it is set to maxVal.
// Leaves the (clamped) value in A.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroClampByte(zpVal, minVal, maxVal) {
    lda zpVal
    cmp #minVal
    bcs !clampCheckMax+
    lda #minVal             // below minimum: clamp up
    sta zpVal
    jmp !clampDone+
!clampCheckMax:
    cmp #maxVal             // (maxVal + 1 would not fit in a byte when maxVal is 255)
    bcc !clampDone+
    beq !clampDone+
    lda #maxVal             // above maximum: clamp down
    sta zpVal
!clampDone:
}

////////////////////////////////////////////////////////////
// MacroSetBit(zpByte, bit)
// Set a single bit (0–7) in a zero-page byte using a compile-time bit index.
// Example: MacroSetBit(ZERO_PAGE.TEMP, 3)  sets bit 3.
// Useful for game state flags, collision bitmasks, etc.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetBit(zpByte, bit) {
    lda zpByte
    ora #(1 << bit)
    sta zpByte
}

////////////////////////////////////////////////////////////
// MacroClearBit(zpByte, bit)
// Clear a single bit (0–7) in a zero-page byte.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroClearBit(zpByte, bit) {
    lda zpByte
    and #(~(1 << bit)) & $FF    // & $FF truncates the inverted value to 8 bits
    sta zpByte
}

////////////////////////////////////////////////////////////
// MacroToggleBit(zpByte, bit)
// Toggle (flip) a single bit in a zero-page byte using EOR.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroToggleBit(zpByte, bit) {
    lda zpByte
    eor #(1 << bit)
    sta zpByte
}

////////////////////////////////////////////////////////////
// MacroBranchIfBitSet(zpByte, bit, label)
// Branch to 'label' if bit 'bit' of zpByte is set.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroBranchIfBitSet(zpByte, bit, label) {
    lda zpByte
    and #(1 << bit)
    bne label
}

////////////////////////////////////////////////////////////
// MacroBranchIfBitClear(zpByte, bit, label)
// Branch to 'label' if bit 'bit' of zpByte is clear.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroBranchIfBitClear(zpByte, bit, label) {
    lda zpByte
    and #(1 << bit)
    beq label
}
