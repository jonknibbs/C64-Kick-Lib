// SID - Sound Interface Device ($D400-$D41C)
// The C64 SID chip has three independent voices (channels).
// Each voice has: frequency, pulse width, waveform control, envelope (ADSR).
// The shared filter and volume are set via the global registers below.

SID: {
    // Voice 1
    .label V1_FREQ_LO   = $D400  // Voice 1 frequency low byte
    .label V1_FREQ_HI   = $D401  // Voice 1 frequency high byte
    .label V1_PW_LO     = $D402  // Voice 1 pulse width low byte (bits 0-7)
    .label V1_PW_HI     = $D403  // Voice 1 pulse width high byte (bits 0-3)
    .label V1_CONTROL   = $D404  // Voice 1 control register (waveform + gate)
    .label V1_ATK_DCY   = $D405  // Voice 1 attack (bits 7-4) / decay (bits 3-0)
    .label V1_SUS_REL   = $D406  // Voice 1 sustain (bits 7-4) / release (bits 3-0)

    // Voice 2
    .label V2_FREQ_LO   = $D407
    .label V2_FREQ_HI   = $D408
    .label V2_PW_LO     = $D409
    .label V2_PW_HI     = $D40A
    .label V2_CONTROL   = $D40B
    .label V2_ATK_DCY   = $D40C
    .label V2_SUS_REL   = $D40D

    // Voice 3
    .label V3_FREQ_LO   = $D40E
    .label V3_FREQ_HI   = $D40F
    .label V3_PW_LO     = $D410
    .label V3_PW_HI     = $D411
    .label V3_CONTROL   = $D412
    .label V3_ATK_DCY   = $D413
    .label V3_SUS_REL   = $D414

    // Global filter / volume
    .label FILTER_CUTOFF_LO = $D415  // Filter cutoff frequency low (bits 0-2)
    .label FILTER_CUTOFF_HI = $D416  // Filter cutoff frequency high (bits 0-7)
    .label FILTER_RESONANCE = $D417  // Filter resonance (bits 7-4) + voice routing (bits 0-2)
    .label VOLUME_FILTER    = $D418  // Master volume (bits 3-0) + filter mode (bits 4-6)

    // Paddle / voice 3 read-back
    .label PADDLE_X     = $D419
    .label PADDLE_Y     = $D41A
    .label RANDOM       = $D41B     // Voice 3 oscillator output (read-only, useful as RNG)
    .label V3_ENV       = $D41C     // Voice 3 envelope output (read-only)
}

// Control register waveform bits (OR into CONTROL register)
// Set exactly one waveform bit per voice. Gate bit ($01) must be set to start the note.
.label SID_WAVE_TRIANGLE = %00010001  // Triangle waveform + gate
.label SID_WAVE_SAWTOOTH = %00100001  // Sawtooth waveform + gate
.label SID_WAVE_PULSE    = %01000001  // Pulse/square waveform + gate
.label SID_WAVE_NOISE    = %10000001  // Noise waveform + gate
.label SID_GATE_OFF      = %00000000  // Clear gate to release note (keep waveform bit)
