// CIA - Complex Interface Adapter
// CIA 1 ($DC00): handles keyboard, joysticks, and tape.
// CIA 2 ($DD00): handles serial bus, user port, and VIC bank switching.

CIA: {
    // CIA 1 - Joystick / Keyboard
    .label PORT_A = $DC00  // Joystick port 2 / keyboard columns
    .label PORT_B = $DC01  // Joystick port 1 / keyboard rows
    .label DDR_A  = $DC02  // Data direction register for port A (0 = input, 1 = output)
    .label DDR_B  = $DC03  // Data direction register for port B

    // CIA 1 interrupt control (also used to disable CIA IRQ in favor of VIC raster IRQ)
    .label ICR    = $DC0D  // Interrupt control register

    // CIA 2
    .label PORT_A2 = $DD00 // Serial bus / VIC bank control
    .label ICR2    = $DD0D // CIA 2 interrupt control register
}

// Joystick port 2 reads from CIA.PORT_A - bits are ACTIVE LOW (0 = pressed)
// Bit 0 = Up    Bit 1 = Down    Bit 2 = Left    Bit 3 = Right    Bit 4 = Fire
.label JOY2_UP    = %11111110
.label JOY2_DOWN  = %11111101
.label JOY2_LEFT  = %11111011
.label JOY2_RIGHT = %11110111
.label JOY2_FIRE  = %11101111

// Joystick port 1 reads from CIA.PORT_B - same bit layout as port 2
.label JOY1_UP    = %11111110
.label JOY1_DOWN  = %11111101
.label JOY1_LEFT  = %11111011
.label JOY1_RIGHT = %11110111
.label JOY1_FIRE  = %11101111
