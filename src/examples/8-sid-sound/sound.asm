// Example 8 - SID Chip Sound
// Demonstrates generating sound with the SID chip.
//
// Plays two notes in sequence on Voice 1 using a sawtooth waveform.
// Shows how to:
//   - Set up the SID ADSR envelope (attack, decay, sustain, release)
//   - Set a note frequency
//   - Trigger a note by setting the gate bit
//   - Release a note by clearing the gate bit
//   - Change frequency for a second note
//
// Frequency values for PAL C64 (1MHz clock):
//   Freq = note_hz * 65536 / 985248
//   A3 (220Hz)  = ~14637  = $390D
//   E4 (330Hz)  = ~21926  = $55A6
//   A4 (440Hz)  = ~29274  = $721A
//
// Key concepts:
//   - SID register map from src/lib/sid.asm
//   - Waveform selection via control register
//   - ADSR envelope timing
//   - Busy-wait delay loops for note duration

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/sid.asm"
#import "../../lib/zeropage.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

start:
    jsr KERNAL.CLEAR_SCREEN
    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR

    // Set master volume to max (15)
    lda #$0F
    sta SID.VOLUME_FILTER

    // Set up Voice 1 ADSR envelope
    // Attack = $0 (instant), Decay = $3, Sustain = $8, Release = $5
    lda #$03            // attack=0 (hi nibble), decay=3 (lo nibble)
    sta SID.V1_ATK_DCY
    lda #$85            // sustain=8 (hi nibble), release=5 (lo nibble)
    sta SID.V1_SUS_REL

    ////////////////////////////////////////////////////////////
    // Note 1: A3 (220 Hz)
    ////////////////////////////////////////////////////////////
    lda #$0D            // frequency low byte  ($390D)
    sta SID.V1_FREQ_LO
    lda #$39            // frequency high byte
    sta SID.V1_FREQ_HI

    // Start note: sawtooth waveform + gate bit set
    lda #SID_WAVE_SAWTOOTH
    sta SID.V1_CONTROL

    // Hold note for ~0.5 seconds (busy-wait ~30 frames)
    lda #30
    sta ZERO_PAGE.TEMP
!waitNote1:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne !waitNote1-
!waitVblank1:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !waitVblank1-
    dec ZERO_PAGE.TEMP
    bne !waitNote1-

    // Release note: clear gate bit (keep sawtooth bit so envelope releases cleanly)
    lda #%00100000      // sawtooth bit only, gate cleared
    sta SID.V1_CONTROL

    // Short gap between notes (~10 frames)
    lda #10
    sta ZERO_PAGE.TEMP
!gap:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne !gap-
!gapVblank:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !gapVblank-
    dec ZERO_PAGE.TEMP
    bne !gap-

    ////////////////////////////////////////////////////////////
    // Note 2: A4 (440 Hz) - one octave up
    ////////////////////////////////////////////////////////////
    lda #$1A            // frequency low byte  ($721A)
    sta SID.V1_FREQ_LO
    lda #$72            // frequency high byte
    sta SID.V1_FREQ_HI

    // Start note
    lda #SID_WAVE_SAWTOOTH
    sta SID.V1_CONTROL

    // Hold note for ~0.5 seconds
    lda #30
    sta ZERO_PAGE.TEMP
!waitNote2:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne !waitNote2-
!waitVblank2:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !waitVblank2-
    dec ZERO_PAGE.TEMP
    bne !waitNote2-

    // Release note
    lda #%00100000
    sta SID.V1_CONTROL

    // Silence: set volume to 0 after release finishes (~20 frames)
    lda #20
    sta ZERO_PAGE.TEMP
!silence:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    bne !silence-
!silenceVblank:
    lda SCREEN.RASTER_LINE
    cmp #$FF
    beq !silenceVblank-
    dec ZERO_PAGE.TEMP
    bne !silence-

    lda #$00
    sta SID.VOLUME_FILTER  // Master volume to 0

!loop:
    jmp !loop-         // Done - halt
