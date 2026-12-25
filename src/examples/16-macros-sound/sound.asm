// Example 16 - Sound Macros
// Demonstrates the macros in src/lib/macros/sound.asm
//
// Shows:
//   MacroSIDSetADSR      — configure the ADSR envelope for a voice
//   MacroSIDPlayNote     — set frequency and trigger gate
//   MacroSIDReleaseNote  — clear gate bit to enter release phase
//   MacroSIDSetVolume    — set master volume
//   MacroSIDPulseWidth   — set pulse duty cycle
//   MacroSIDNoise        — trigger a noise burst (SFX)
//   MacroSIDSilence      — cut all audio immediately
//   MacroSIDFilter       — configure hardware filter
//
// Sequence:
//   1. Play a C major arpeggio (C4, E4, G4) on voice 0 — sawtooth
//   2. Play a chord on voices 1+2 — triangle + pulse
//   3. Trigger a noise burst on voice 2 (explosion SFX)
//   4. Fade out by setting volume to 0
//
// PAL note frequencies (value = hz * 65536 / 985248):
//   C4 = 8581  ($2185)    E4 = 10808 ($2A38)    G4 = 12856 ($3238)
//   C3 = 4291  ($10C3)    A4 = 14434 ($3862)

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/sid.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"
#import "../../lib/macros/sound.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

start:
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.black)
    MacroPrintChar(12, 15, $13, COLOR.yellow)   // 'S' — sound is running

    // Master volume on
    MacroSIDSetVolume(15)

    ////////////////////////////////////////////////////////////
    // Step 1: Arpeggio on voice 0 (sawtooth, short notes)
    //   Attack=0 (instant), Decay=3, Sustain=8, Release=4
    ////////////////////////////////////////////////////////////
    MacroSIDSetADSR(0, 0, 3, 8, 4)

    // C4
    MacroSIDPlayNote(0, $85, $21, SID_WAVE_SAWTOOTH)
    jsr wait20frames
    MacroSIDReleaseNote(0)
    jsr wait10frames

    // E4
    MacroSIDPlayNote(0, $38, $2A, SID_WAVE_SAWTOOTH)
    jsr wait20frames
    MacroSIDReleaseNote(0)
    jsr wait10frames

    // G4
    MacroSIDPlayNote(0, $38, $32, SID_WAVE_SAWTOOTH)
    jsr wait20frames
    MacroSIDReleaseNote(0)
    jsr wait20frames

    ////////////////////////////////////////////////////////////
    // Step 2: Chord — voice 1 (triangle) + voice 2 (pulse, 50% width)
    //   Slower attack/decay for a pad-like sound
    ////////////////////////////////////////////////////////////
    MacroSIDSetADSR(1, 4, 6, 10, 6)
    MacroSIDSetADSR(2, 4, 6, 10, 6)
    MacroSIDPulseWidth(2, $00, $08)             // 50% duty cycle = square wave

    MacroSIDPlayNote(1, $C3, $10, SID_WAVE_TRIANGLE)  // C3
    MacroSIDPlayNote(2, $38, $32, SID_WAVE_PULSE)     // G4

    // Run the filter over the chord: low-pass at mid cutoff
    MacroSIDFilter(0, $40, 8, %00000110)        // route voices 2+3 through filter
    lda #%00010001                              // low-pass on, volume 1... keep vol high
    lda SID.VOLUME_FILTER
    ora #%00010000                              // enable low-pass bit
    sta SID.VOLUME_FILTER

    jsr wait50frames

    MacroSIDReleaseNote(1)
    MacroSIDReleaseNote(2)
    jsr wait30frames

    ////////////////////////////////////////////////////////////
    // Step 3: Noise burst on voice 0 — explosion SFX
    //   Short decay, zero sustain = sharp pop
    ////////////////////////////////////////////////////////////
    MacroSIDSetADSR(0, 0, 5, 0, 2)
    MacroSIDNoise(0)
    jsr wait10frames
    MacroSIDReleaseNote(0)
    jsr wait20frames

    ////////////////////////////////////////////////////////////
    // Step 4: Silence everything
    ////////////////////////////////////////////////////////////
    MacroSIDSilence()

!halt:
    jmp !halt-

// ---- Timing subroutines ----
wait10frames:
    lda #10
    sta ZERO_PAGE.TEMP
    jmp waitLoop

wait20frames:
    lda #20
    sta ZERO_PAGE.TEMP
    jmp waitLoop

wait30frames:
    lda #30
    sta ZERO_PAGE.TEMP
    jmp waitLoop

wait50frames:
    lda #50
    sta ZERO_PAGE.TEMP

waitLoop:
!wFor:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne !wFor-
!wPast:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !wPast-
    dec ZERO_PAGE.TEMP
    bne !wFor-
    rts
