// input.asm — Joystick and keyboard input macros
// Requires: cia.asm
//
// Joystick bits are ACTIVE LOW: a 0 means that direction/button is pressed.
// Always call MacroReadJoy2 once to load CIA.PORT_A into A, then call the
// MacroBranchIfXxx macros to test individual directions without re-reading.
//
// For keyboard scanning, MacroReadKeyRow selects a row of the keyboard matrix
// by writing to CIA.PORT_A and reads the column state via CIA.PORT_B.

#importonce

////////////////////////////////////////////////////////////
// MacroReadJoy2()
// Load the current joystick port 2 state into A from CIA-1 PORT_A ($DC00).
// All direction/fire bits are active-low (0 = pressed).
// Call this once per frame before the MacroBranchIfXxx tests.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroReadJoy2() {
    lda CIA.PORT_A
}

////////////////////////////////////////////////////////////
// MacroReadJoy1()
// Load the current joystick port 1 state into A from CIA-1 PORT_B ($DC01).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroReadJoy1() {
    lda CIA.PORT_B
}

////////////////////////////////////////////////////////////
// MacroBranchIfUp(label)
// Branch to 'label' if UP is pressed on the joystick whose value is in A.
// Assumes A was loaded with MacroReadJoy2 / MacroReadJoy1.
// Clobbers: A (AND result)
////////////////////////////////////////////////////////////
.macro MacroBranchIfUp(label) {
    and #%00000001          // bit 0 = up (active low)
    beq label               // zero means bit was 0 = pressed
}

////////////////////////////////////////////////////////////
// MacroBranchIfDown(label)
// Branch to 'label' if DOWN is pressed. Clobbers A.
////////////////////////////////////////////////////////////
.macro MacroBranchIfDown(label) {
    and #%00000010          // bit 1 = down
    beq label
}

////////////////////////////////////////////////////////////
// MacroBranchIfLeft(label)
// Branch to 'label' if LEFT is pressed. Clobbers A.
////////////////////////////////////////////////////////////
.macro MacroBranchIfLeft(label) {
    and #%00000100          // bit 2 = left
    beq label
}

////////////////////////////////////////////////////////////
// MacroBranchIfRight(label)
// Branch to 'label' if RIGHT is pressed. Clobbers A.
////////////////////////////////////////////////////////////
.macro MacroBranchIfRight(label) {
    and #%00001000          // bit 3 = right
    beq label
}

////////////////////////////////////////////////////////////
// MacroBranchIfFire(label)
// Branch to 'label' if FIRE is pressed. Clobbers A.
////////////////////////////////////////////////////////////
.macro MacroBranchIfFire(label) {
    and #%00010000          // bit 4 = fire button
    beq label
}

////////////////////////////////////////////////////////////
// MacroReadKeyRow(rowMask)
// Scan one row of the C64 keyboard matrix.
// Write rowMask to CIA.PORT_A to select which keyboard column(s) to drive,
// then read CIA.PORT_B. Any bit that is 0 in the result means that key
// in the row is being held down.
//
// Example row masks (write a 0 in the bit you want to test):
//   %11111110  row 0: DEL, RETURN, CRSR RIGHT, F7, F1, F3, F5, CRSR DOWN (bits 0-7)
//   %11111101  row 1: 3, W, A, 4, Z, S, E, LEFT SHIFT (bits 0-7)
//   ...etc (see C64 keyboard matrix reference)
//
// Usage:
//   MacroReadKeyRow(%11111110)
//   and #%00100000         // test F3 key (bit 5 of PORT_B)
//   beq keyPressed
//
// PORT_A is set back to $FF afterwards. It is also joystick port 2, so a row
// left selected there would read as a joystick direction or fire being pressed.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroReadKeyRow(rowMask) {
    lda #rowMask
    sta CIA.PORT_A          // drive the selected keyboard row
    lda CIA.PORT_B          // read which keys in that row are pressed (active low)
    pha
    lda #$FF
    sta CIA.PORT_A          // deselect the row, so MacroReadJoy2 still works
    pla
}
