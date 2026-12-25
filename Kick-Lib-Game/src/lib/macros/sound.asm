// sound.asm — SID chip sound macros
// Requires: sid.asm
//
// The SID has three voices (0–2). Voice registers are laid out 7 bytes apart:
//   Freq lo  : $D400 + voice*7
//   Freq hi  : $D401 + voice*7
//   PW lo    : $D402 + voice*7
//   PW hi    : $D403 + voice*7
//   Control  : $D404 + voice*7
//   ATK/DCY  : $D405 + voice*7
//   SUS/REL  : $D406 + voice*7
//
// Control register waveform + gate bits (see sid.asm for constants):
//   bit 7 = noise  bit 6 = pulse  bit 5 = sawtooth  bit 4 = triangle  bit 0 = gate
//
// PAL frequency formula: freq_value = note_hz * 16777216 / 985248
// Common notes (PAL):
//   C3=2228  D3=2500  E3=2807  G3=3338  A3=3746  C4=4455  E4=5613  G4=6675  A4=7493  C5=8910

#importonce

////////////////////////////////////////////////////////////
// MacroSIDPlayNote(voice, freqLo, freqHi, waveform)
// Start a note on a SID voice. Sets frequency and triggers the envelope
// by writing the waveform byte with the gate bit set.
// waveform: use SID_WAVE_TRIANGLE / SAWTOOTH / PULSE / NOISE from sid.asm,
//           or compose your own (e.g. %00100001 = sawtooth + gate).
// Call MacroSIDSetADSR before this to configure the envelope shape.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDPlayNote(voice, freqLo, freqHi, waveform) {
    lda #freqLo
    sta $D400 + voice*7     // frequency low byte
    lda #freqHi
    sta $D401 + voice*7     // frequency high byte
    lda #waveform
    sta $D404 + voice*7     // control register: waveform + gate bit set
}

////////////////////////////////////////////////////////////
// MacroSIDReleaseNote(voice, waveform)
// Release the currently playing note on a voice.
// Clears the gate bit (bit 0) but keeps the waveform, so the SID envelope
// enters its release phase cleanly instead of cutting abruptly.
// waveform: the same value the note was started with. The control register
// is write-only, so the macro can't read it back.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDReleaseNote(voice, waveform) {
    lda #waveform & %11111110   // clear gate bit, keep waveform
    sta $D404 + voice*7
}

////////////////////////////////////////////////////////////
// MacroSIDSetADSR(voice, atk, dcy, sus, rel)
// Set the ADSR envelope for a SID voice.
//   atk, dcy, sus, rel are each a 4-bit value (0–15).
//   atk and dcy are packed into one register; sus and rel into another.
// Higher attack/decay/release = slower; sustain is a volume level (15=max).
// Call this before MacroSIDPlayNote to shape the sound.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDSetADSR(voice, atk, dcy, sus, rel) {
    lda #(atk << 4) | dcy
    sta $D405 + voice*7     // attack (bits 7-4) / decay (bits 3-0)
    lda #(sus << 4) | rel
    sta $D406 + voice*7     // sustain (bits 7-4) / release (bits 3-0)
}

////////////////////////////////////////////////////////////
// MacroSIDSetVolume(vol, filterMode)
// Set the SID master volume (0–15) and the filter mode. They share one
// write-only register, so both must be given each time.
// filterMode: 0 = none, $10 = low-pass, $20 = band-pass, $40 = high-pass,
//             $80 = voice 3 off. Add them together to combine.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDSetVolume(vol, filterMode) {
    lda #(filterMode & $F0) | (vol & $0F)
    sta SID.VOLUME_FILTER
}

////////////////////////////////////////////////////////////
// MacroSIDSilence()
// Emergency silence: set master volume to 0 and clear the gate bit on all
// three voices to immediately stop any playing notes.
// Use on game-over, pause, or screen transitions.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDSilence() {
    lda #$00
    sta SID.VOLUME_FILTER   // master volume = 0
    sta SID.V1_CONTROL      // gate off, waveform off for voice 1
    sta SID.V2_CONTROL      // voice 2
    sta SID.V3_CONTROL      // voice 3
}

////////////////////////////////////////////////////////////
// MacroSIDNoise(voice)
// Trigger a short noise burst on a voice — instant explosion/hit SFX.
// Sets maximum frequency (full noise band) and noise waveform + gate.
// Use MacroSIDReleaseNote shortly after to stop it.
// Set up an ADSR with a fast decay (e.g. MacroSIDSetADSR(voice,0,4,0,2))
// before calling this for a short sharp pop.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDNoise(voice) {
    lda #$FF
    sta $D400 + voice*7     // frequency low = max (wide noise bandwidth)
    sta $D401 + voice*7     // frequency high = max
    lda #%10000001          // noise waveform (bit 7) + gate (bit 0)
    sta $D404 + voice*7
}

////////////////////////////////////////////////////////////
// MacroSIDPulseWidth(voice, pwLo, pwHi)
// Set the pulse width for a voice using a pulse/square waveform.
// Full range: $0000 (thin spike) to $0FFF (nearly full duty cycle).
// 50% duty cycle (square wave): pwLo=$00, pwHi=$08.
// Vary dynamically each frame to produce pulse-width modulation (PWM) effects.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDPulseWidth(voice, pwLo, pwHi) {
    lda #pwLo
    sta $D402 + voice*7     // pulse width low byte (bits 7-0)
    lda #pwHi
    sta $D403 + voice*7     // pulse width high nibble (bits 3-0 only)
}

////////////////////////////////////////////////////////////
// MacroSIDFilter(cutoffLo, cutoffHi, resonance, routing)
// Set up the SID hardware filter.
//   cutoffLo   : bits 2-0 of filter cutoff frequency (3 bits)
//   cutoffHi   : bits 10-3 of filter cutoff (8 bits)
//   resonance  : 4-bit resonance value 0–15 (packed into bits 7-4 of $D417)
//   routing    : 3-bit voice routing mask (bits 2-0 of $D417)
//                bit 0 = route voice 1, bit 1 = voice 2, bit 2 = voice 3
// To enable the filter output, give a filter mode to MacroSIDSetVolume.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSIDFilter(cutoffLo, cutoffHi, resonance, routing) {
    lda #cutoffLo & %00000111
    sta SID.FILTER_CUTOFF_LO
    lda #cutoffHi
    sta SID.FILTER_CUTOFF_HI
    lda #((resonance << 4) | (routing & %00000111))
    sta SID.FILTER_RESONANCE
}
