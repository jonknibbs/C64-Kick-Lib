# C64 Kick-Lib Macro Reference

Complete reference for all macros in `src/lib/macros/`.

---

## Contents

| File | Category | Count |
|------|----------|-------|
| [display.asm](#display-macros) | Screen & display | 13 |
| [sprite.asm](#sprite-macros) | Sprites | 11 |
| [input.asm](#input-macros) | Joystick & keyboard | 8 |
| [sound.asm](#sound-macros) | SID audio | 8 |
| [math.asm](#math-macros) | Arithmetic & bit ops | 10 |
| [memory.asm](#memory-macros) | Memory & registers | 6 |
| [timing.asm](#timing-macros) | Frame timing & IRQ | 4 |

**Import the label files first, then the macro files you need.** Each section below lists the label files it requires; Kick Assembler reports unknown symbols if one is missing, even for macros you don't use.

```asm
#import "../../lib/screen.asm"
#import "../../lib/color.asm"
#import "../../lib/interrupt.asm"
#import "../../lib/cia.asm"
#import "../../lib/sid.asm"
#import "../../lib/sprite.asm"      // also puts an 8-byte table in memory here
#import "../../lib/zeropage.asm"

#import "../../lib/macros/display.asm"
#import "../../lib/macros/sprite.asm"
#import "../../lib/macros/input.asm"
#import "../../lib/macros/sound.asm"
#import "../../lib/macros/math.asm"
#import "../../lib/macros/memory.asm"
#import "../../lib/macros/timing.asm"
```

The macro files use `#importonce`, so importing them more than once is safe. The label files don't, so import each of those once.

---

## Display Macros

**Requires:** `screen.asm`, `color.asm`

---

### `MacroSetBorderColor(color)`

Sets the VIC-II border colour register (`$D020`).

| Parameter | Type | Description |
|-----------|------|-------------|
| `color` | byte literal | Colour value 0–15, use `COLOR.xxx` constants |

**Clobbers:** A

```asm
MacroSetBorderColor(COLOR.black)
MacroSetBorderColor(COLOR.red)
MacroSetBorderColor(5)       // green
```

---

### `MacroSetScreenColor(color)`

Sets the VIC-II background colour register (`$D021`).

| Parameter | Type | Description |
|-----------|------|-------------|
| `color` | byte literal | Colour value 0–15 |

**Clobbers:** A

```asm
MacroSetBorderColor(COLOR.black)
MacroSetScreenColor(COLOR.blue)
```

---

### `MacroFillScreen(char, color)`

Fills all 1000 screen cells and all 1000 colour RAM cells using four overlapping `sta` stores per loop iteration (the "4×250 trick"). This is the fastest way to clear or fill the screen.

| Parameter | Type | Description |
|-----------|------|-------------|
| `char` | byte literal | Screen code to fill with (e.g. `$20` = space, `$A0` = solid block) |
| `color` | byte literal | Colour value 0–15 to write into colour RAM |

**Clobbers:** A, X

> **Note:** Uses 4 store addresses: base-1, base+249, base+499, base+749, with X from 250 down to 1. Requires loop count of 250 iterations — 1000 cells total.

```asm
MacroFillScreen($20, COLOR.black)        // clear screen
MacroFillScreen($A0, COLOR.white)        // fill with solid blocks
```

---

### `MacroFillRow(row, char, color)`

Fills 40 characters of a single screen row with a character and colour.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Screen row 0–24 |
| `char` | byte literal | Screen code to write |
| `color` | byte literal | Colour value 0–15 |

**Clobbers:** A, X

```asm
MacroFillRow(0, $00, COLOR.yellow)    // fill top row with '@'
MacroFillRow(24, $20, COLOR.black)    // clear status bar
```

---

### `MacroClearRow(row)`

Clears a row to spaces with black colour. Equivalent to `MacroFillRow(row, $20, 0)`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Screen row 0–24 |

**Clobbers:** A, X

```asm
MacroClearRow(12)     // erase middle row
```

---

### `MacroPrintChar(row, col, char, color)`

Writes a single character and its colour RAM byte at the given screen position.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Screen row 0–24 |
| `col` | byte literal | Screen column 0–39 |
| `char` | byte literal | Screen code to write |
| `color` | byte literal | Colour value 0–15 |

**Clobbers:** A

> **Screen codes vs PETSCII:** Screen memory holds screen codes, not PETSCII. Letters are `$01`–`$1A` (A=1, B=2 … Z=26), digits are `$30`–`$39` and a solid block is `$A0`. KickAssembler `.text` strings are screen codes by default, so lowercase text can be copied straight to the screen.

```asm
MacroPrintChar(12, 15, $01, COLOR.yellow)   // 'A' at row 12, col 15
MacroPrintChar(24, 0,  $20, COLOR.black)    // space (erase)
```

---

### `MacroDrawHLine(row, col, length, char, color)`

Draws a horizontal run of `length` identical characters. All code is emitted at assemble time as `length` individual `sta` instructions — no runtime loop.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Screen row 0–24 |
| `col` | byte literal | Starting column 0–39 |
| `length` | byte literal | Number of characters (must not run off right edge) |
| `char` | byte literal | Screen code |
| `color` | byte literal | Colour value 0–15 |

**Clobbers:** A

```asm
// Health bar: 20-wide empty background, then 12-wide filled portion
MacroDrawHLine(10, 10, 20, $A0, COLOR.dgrey)   // empty
MacroDrawHLine(10, 10, 12, $A0, COLOR.cyan)    // full portion
```

---

### `MacroDrawVLine(row, col, height, char, color)`

Draws a vertical run of `height` identical characters. Emitted at assemble time.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Starting row 0–24 |
| `col` | byte literal | Screen column 0–39 |
| `height` | byte literal | Number of rows |
| `char` | byte literal | Screen code |
| `color` | byte literal | Colour value 0–15 |

**Clobbers:** A

```asm
MacroDrawVLine(0, 39, 25, $A0, COLOR.red)   // right-edge wall
```

---

### `MacroDrawBox(row, col, width, height)`

Draws a PETSCII box outline using the standard C64 box-drawing characters. Only the characters are written: colour RAM and the interior are not touched.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Top-left row |
| `col` | byte literal | Top-left column |
| `width` | byte literal | Total width including border columns (minimum 2) |
| `height` | byte literal | Total height including border rows (minimum 2) |

**Clobbers:** A

> **Characters used:** `$70` top-left, `$6E` top-right, `$6D` bottom-left, `$7D` bottom-right, `$40` horizontal, `$5D` vertical.

```asm
MacroDrawBox(1, 1, 20, 5)    // 20-wide, 5-tall panel
// Then clear the interior:
MacroFillRect(2, 2, 18, 3, $20, COLOR.blue)
```

---

### `MacroFillRect(row, col, width, height, char, color)`

Fills a rectangular region of `width × height` cells. Emitted as nested `.for` stores at assemble time — no runtime loop.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Top-left row |
| `col` | byte literal | Top-left column |
| `width` | byte literal | Number of columns |
| `height` | byte literal | Number of rows |
| `char` | byte literal | Screen code |
| `color` | byte literal | Colour value 0–15 |

**Clobbers:** A

> **Warning:** Large rectangles (e.g. 30×20 = 600 stores × 2 = 1200 instructions) inflate code size significantly. Use `MacroMemFill` at runtime for large areas.

```asm
MacroFillRect(2, 2, 18, 3, $20, COLOR.blue)   // clear interior of a box
```

---

### `MacroPrintNumber(row, col, zpValue)`

Prints a zero-page byte (0–99) as two decimal digits at the given position.

| Parameter | Type | Description |
|-----------|------|-------------|
| `row` | byte literal | Screen row |
| `col` | byte literal | Screen column of the tens digit |
| `zpValue` | zero-page address | Address of byte to print (0–99 only) |

**Clobbers:** A, X

> **Range:** Values 0–9 print as `0x` (e.g. `07`). Values 100–255 give undefined output — clamp before calling.

```asm
score: .byte 47
...
lda #37
sta score
MacroPrintNumber(3, 10, score)   // prints "37"
```

---

### `MacroSetVICBank(bank)`

Configures CIA-2 port A to select one of the four VIC-II memory banks.

| Parameter | Type | Description |
|-----------|------|-------------|
| `bank` | 0–3 | VIC-II bank. 0 = `$0000`, 1 = `$4000`, 2 = `$8000`, 3 = `$C000` |

**Clobbers:** A

> **Important:** The C64 hardware inverts the CIA-2 bank bits — `bank 0` requires writing `%11` to the port, `bank 3` requires `%00`. This macro handles the inversion automatically.

```asm
MacroSetVICBank(0)    // default bank: screen at $0400, charset at $1000
MacroSetVICBank(1)    // bank 1: use $4000–$7FFF for custom graphics
```

---

### `MacroSetCharset(charsetAddr, screenAddr)`

Sets `$D018` to point the VIC-II to the given character set and screen memory addresses within the current VIC bank.

| Parameter | Type | Description |
|-----------|------|-------------|
| `charsetAddr` | address | Must be a 2048-byte aligned address within the current VIC bank |
| `screenAddr` | address | Must be a 1024-byte aligned address within the current VIC bank |

**Clobbers:** A

> **Formula used:** `((screenAddr / 1024) << 4) | ((charsetAddr / 2048) << 1)`, using each address's offset within its 16KB bank

```asm
MacroSetVICBank(0)
MacroSetCharset($2000, $0400)   // custom charset at $2000, screen at $0400
```

---

## Sprite Macros

**Requires:** `sprite.asm`, `color.asm`

---

### `MacroSetSpritePos(sprite, x, y)`

Sets the X and Y position registers for a sprite.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |
| `x` | 0–255 | Horizontal position (for X > 255, use `MacroSpriteXFull`) |
| `y` | 0–255 | Vertical position |

**Clobbers:** A

```asm
MacroSetSpritePos(0, 100, 120)
```

---

### `MacroSetSpritePointer(sprite, dataAddr)`

Sets the sprite pointer byte in screen memory (at `$07F8 + sprite`) to `dataAddr / 64`. The division is performed at assemble time.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |
| `dataAddr` | address | Address of 64-byte sprite data; must be 64-byte aligned |

**Clobbers:** A

```asm
*= $3200 "Sprite Data"
spriteData: .fill 64, 0
...
MacroSetSpritePointer(0, spriteData)
```

---

### `MacroSetSpriteColor(sprite, color)`

Sets the colour register for a specific sprite (`$D027 + sprite`).

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |
| `color` | byte literal | Colour 0–15 |

**Clobbers:** A

```asm
MacroSetSpriteColor(0, COLOR.yellow)
```

---

### `MacroSpriteDoubleSize(sprite)`

Sets the sprite to double size in both X and Y by writing to `$D017` and `$D01D`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

```asm
MacroSpriteDoubleSize(0)
```

---

### `MacroSpriteSingleSize(sprite)`

Restores the sprite to normal (single) size — clears the bit in `$D017` and `$D01D`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

```asm
MacroSpriteSingleSize(0)
```

---

### `MacroSpriteToFront(sprite)`

Makes the sprite draw in front of the background by clearing its bit in `$D01B` (the sprite–background priority register).

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

```asm
MacroSpriteToFront(0)
```

---

### `MacroSpriteBehindBG(sprite)`

Makes the sprite draw behind background graphics by setting its bit in `$D01B`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

```asm
MacroSpriteBehindBG(0)   // sprite hidden behind tiles
```

---

### `MacroSpriteMulticolor(sprite)`

Enables multi-colour mode for the sprite (sets bit in `$D01C`).

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

---

### `MacroSpriteHiRes(sprite)`

Disables multi-colour mode for the sprite (clears bit in `$D01C`), restoring high-resolution single-colour mode.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

---

### `MacroMoveOffScreen(sprite)`

Hides the sprite by setting its Y coordinate to 255 (below the visible area).

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |

**Clobbers:** A

```asm
MacroMoveOffScreen(0)    // hide sprite 0
```

---

### `MacroSpriteXFull(sprite, xPos)`

Sets the full 9-bit X position of a sprite, handling the MSB bit in `$D010`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `sprite` | 0–7 | Sprite number |
| `xPos` | 0–511 | Full 9-bit X position |

**Clobbers:** A

> **How it works:** If `xPos > 255`, the low byte goes into `$D000 + sprite*2` and bit `sprite` in `$D010` is set. If `xPos <= 255` that bit is cleared. All decisions are made at assemble time.

```asm
MacroSpriteXFull(0, 280)   // sprite 0 at X=280 (right side of screen)
MacroSpriteXFull(1, 100)   // sprite 1 at X=100 (normal, $D010 bit cleared)
```

---

## Input Macros

**Requires:** `cia.asm`

---

### `MacroReadJoy2()`

Loads the current joystick 2 state into A by reading CIA-1 port A (`$DC00`).

**Clobbers:** A

> **Active-low:** All bits are 1 when not pressed, 0 when pressed. Use the `MacroBranchIfXxx` macros or AND with a single bit to test one direction (bit 0 up, 1 down, 2 left, 3 right, 4 fire). The `JOY2_xxx` constants in `cia.asm` are the opposite: every bit set except the one named.

```asm
MacroReadJoy2()
and #%00010000             // isolate fire bit
beq firePressed            // 0 = pressed
```

---

### `MacroReadJoy1()`

Loads joystick 1 state into A from CIA-1 port B (`$DC01`).

**Clobbers:** A

```asm
MacroReadJoy1()
and #%00010000
beq firePressed
```

---

### `MacroBranchIfUp(label)`

Branches to `label` if joystick 2 UP is pressed.

| Parameter | Type | Description |
|-----------|------|-------------|
| `label` | label | Branch destination |

**Clobbers:** A (ANDs with bit mask — **destroys the joystick reading**)

> **CRITICAL:** This macro performs `and #bitmask / beq label`. Because AND overwrites A, you **must** call `MacroReadJoy2()` again before testing the next direction.

```asm
MacroReadJoy2()
MacroBranchIfUp(moveUp)
jmp checkDown
moveUp:
    dec playerY

checkDown:
MacroReadJoy2()          // <-- must re-read because A was clobbered
MacroBranchIfDown(moveDown)
```

---

### `MacroBranchIfDown(label)`

Branches to `label` if joystick 2 DOWN is pressed. Same clobber rules as `MacroBranchIfUp`.

---

### `MacroBranchIfLeft(label)`

Branches to `label` if joystick 2 LEFT is pressed. Same clobber rules as `MacroBranchIfUp`.

---

### `MacroBranchIfRight(label)`

Branches to `label` if joystick 2 RIGHT is pressed. Same clobber rules as `MacroBranchIfUp`.

---

### `MacroBranchIfFire(label)`

Branches to `label` if joystick 2 FIRE is pressed. Same clobber rules as `MacroBranchIfUp`.

> **Full example — four directions + fire:**
> ```asm
> MacroReadJoy2()
> MacroBranchIfUp(doUp)
> jmp checkDown
> doUp:
>     dec playerY
>
> checkDown:
> MacroReadJoy2()
> MacroBranchIfDown(doDown)
> jmp checkLeft
> doDown:
>     inc playerY
>
> checkLeft:
> MacroReadJoy2()
> MacroBranchIfLeft(doLeft)
> jmp checkRight
> doLeft:
>     dec playerX
>
> checkRight:
> MacroReadJoy2()
> MacroBranchIfRight(doRight)
> jmp checkFire
> doRight:
>     inc playerX
>
> checkFire:
> MacroReadJoy2()
> MacroBranchIfFire(doFire)
> jmp doneInput
> doFire:
>     jsr fire
> doneInput:
> ```

---

### `MacroReadKeyRow(rowMask)`

Reads one row of the C64 keyboard matrix.

| Parameter | Type | Description |
|-----------|------|-------------|
| `rowMask` | byte literal | Row select: one bit low = active row (e.g. `%11111110` = row 0) |

**Returns:** Keyboard column state in A (active low — 0 = key pressed)

**Clobbers:** A

> **How it works:** Writes `rowMask` to CIA-1 port A (`$DC00`), then reads port B (`$DC01`). Port A is then set back to `$FF`, because it is also joystick port 2.

```asm
// Check SPACE key: row 7 (%01111111), bit 4
MacroReadKeyRow(%01111111)
and #%00010000          // bit 4 = space bar
beq spacePressed        // 0 = pressed
```

**Keyboard matrix rows (keys in order, bit 0 to bit 7):**

| Row mask | Row | Notable keys |
|----------|-----|--------------|
| `%11111110` | 0 | DEL, RETURN, CRSR RIGHT, F7, F1, F3, F5, CRSR DOWN |
| `%11111101` | 1 | 3, W, A, 4, Z, S, E, LSHIFT |
| `%11111011` | 2 | 5, R, D, 6, C, F, T, X |
| `%11110111` | 3 | 7, Y, G, 8, B, H, U, V |
| `%11101111` | 4 | 9, I, J, 0, M, K, O, N |
| `%11011111` | 5 | +, P, L, -, ., :, @, , |
| `%10111111` | 6 | £, *, ;, HOME, RSHIFT, =, ^, / |
| `%01111111` | 7 | 1, ←, CTRL, 2, SPACE, C=, Q, STOP |

---

## Sound Macros

**Requires:** `sid.asm`

PAL note frequencies (value = Hz × 16777216 / 985248):

| Note | Freq (Hz) | Value | Lo | Hi |
|------|-----------|-------|----|----|
| C3 | 130.8 | 2228 | $B4 | $08 |
| C4 | 261.6 | 4455 | $67 | $11 |
| E4 | 329.6 | 5613 | $ED | $15 |
| G4 | 392.0 | 6675 | $13 | $1A |
| A4 | 440.0 | 7493 | $45 | $1D |
| C5 | 523.3 | 8910 | $CE | $22 |

---

### `MacroSIDPlayNote(voice, freqLo, freqHi, waveform)`

Sets the frequency registers for a voice and triggers the gate bit.

| Parameter | Type | Description |
|-----------|------|-------------|
| `voice` | 0–2 | SID voice number |
| `freqLo` | byte literal | Low byte of frequency value |
| `freqHi` | byte literal | High byte of frequency value |
| `waveform` | byte literal | Waveform + gate: use `SID_WAVE_xxx` constants OR'd with `$01` (gate) |

**Clobbers:** A

> **Waveform constants:** `SID_WAVE_TRIANGLE=$11`, `SID_WAVE_SAWTOOTH=$21`, `SID_WAVE_PULSE=$41`, `SID_WAVE_NOISE=$81`. Each already has the gate bit set.

```asm
// Play C4 on voice 0 with sawtooth waveform
MacroSIDSetADSR(0, 0, 5, 8, 4)
MacroSIDPlayNote(0, $67, $11, SID_WAVE_SAWTOOTH)
```

---

### `MacroSIDReleaseNote(voice, waveform)`

Clears the gate bit of the control register to begin the release phase of the ADSR envelope. The register is write-only, so the waveform has to be given again.

| Parameter | Type | Description |
|-----------|------|-------------|
| `voice` | 0–2 | SID voice number |
| `waveform` | byte literal | The waveform the note was started with, e.g. `SID_WAVE_SAWTOOTH` |

**Clobbers:** A

```asm
MacroSIDReleaseNote(0, SID_WAVE_SAWTOOTH)
jsr waitSomeFrames    // allow time for release to complete
```

---

### `MacroSIDSetADSR(voice, atk, dcy, sus, rel)`

Sets the Attack/Decay and Sustain/Release registers for a voice.

| Parameter | Type | Range | Description |
|-----------|------|-------|-------------|
| `voice` | 0–2 | — | SID voice number |
| `atk` | nibble | 0–15 | Attack time (0=2ms, 15=8s) |
| `dcy` | nibble | 0–15 | Decay time |
| `sus` | nibble | 0–15 | Sustain level (0=silent, 15=full) |
| `rel` | nibble | 0–15 | Release time |

**Clobbers:** A

```asm
// Plucked string: instant attack, medium decay, no sustain, short release
MacroSIDSetADSR(0, 0, 8, 0, 4)

// Pad: slow attack, medium decay, high sustain, long release
MacroSIDSetADSR(1, 8, 6, 12, 10)
```

ADSR timing table (representative values):

| Value | Attack | Decay/Release |
|-------|--------|---------------|
| 0 | 2 ms | 6 ms |
| 4 | 33 ms | 100 ms |
| 8 | 262 ms | 786 ms |
| 12 | 2.1 s | 6.3 s |
| 15 | 8 s | 24 s |

---

### `MacroSIDSetVolume(volume, filterMode)`

Sets the master volume (bits 0–3) and filter mode (bits 4–7) in `$D418`. The register is write-only, so both are set together.

| Parameter | Type | Description |
|-----------|------|-------------|
| `volume` | 0–15 | Master audio volume |
| `filterMode` | byte literal | `0` = none, `$10` = low-pass, `$20` = band-pass, `$40` = high-pass, `$80` = voice 3 off |

**Clobbers:** A

```asm
MacroSIDSetVolume(15, 0)   // maximum volume
MacroSIDSetVolume(0, 0)    // mute (does not gate off voices)
```

---

### `MacroSIDSilence()`

Immediately silences all audio: sets volume to 0 AND clears all three voice control registers (gates off, no waveform).

**Clobbers:** A  
**Parameters:** None

```asm
MacroSIDSilence()   // cut all sound instantly (e.g. when pausing game)
```

---

### `MacroSIDNoise(voice)`

Triggers a noise burst on a voice (noise waveform + gate bit). Use with a short decay (ADSR `sus=0`) for explosion/impact effects.

| Parameter | Type | Description |
|-----------|------|-------------|
| `voice` | 0–2 | SID voice number |

**Clobbers:** A

```asm
MacroSIDSetADSR(0, 0, 5, 0, 2)    // sharp pop envelope
MacroSIDNoise(0)
jsr wait10frames
MacroSIDReleaseNote(0, SID_WAVE_NOISE)
```

---

### `MacroSIDPulseWidth(voice, pwLo, pwHi)`

Sets the pulse width registers for a voice. Only has effect when the pulse waveform is active.

| Parameter | Type | Description |
|-----------|------|-------------|
| `voice` | 0–2 | SID voice number |
| `pwLo` | byte literal | Low byte of pulse width (0–255) |
| `pwHi` | byte literal | High byte (bits 0–3 only, 0–15) |

**Clobbers:** A

> **50% duty cycle (square wave):** `pwLo=$00, pwHi=$08`

```asm
MacroSIDPulseWidth(0, $00, $08)   // 50% = pure square wave
MacroSIDPulseWidth(0, $FF, $02)   // thin pulse = bright/buzzy sound
```

---

### `MacroSIDFilter(cutoffLo, cutoffHi, resonance, routing)`

Configures the SID hardware filter.

| Parameter | Type | Description |
|-----------|------|-------------|
| `cutoffLo` | byte | Low 3 bits of cutoff frequency ($D415 bits 0-2) |
| `cutoffHi` | byte | High 8 bits of cutoff frequency ($D416) |
| `resonance` | 0–15 | Filter resonance |
| `routing` | byte | Which voices to route: bit 0=V1, 1=V2, 2=V3 |

**Clobbers:** A

> Turn the filter on with the `filterMode` of `MacroSIDSetVolume`.

```asm
MacroSIDFilter(0, $40, 2, %00000001)   // mid cutoff, resonance 2, route voice 1
MacroSIDSetVolume(15, $10)             // full volume, low-pass on
```

---

## Math Macros

---

### `MacroAdd8(zpDest, value)`

Adds an immediate value to a zero-page byte.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpDest` | zero-page address | Byte to modify (result written back) |
| `value` | byte literal | Value to add |

**Clobbers:** A

> Wraps on overflow (0–255, no carry out).

```asm
MacroAdd8(score, 10)     // score += 10
MacroAdd8(playerX, 2)    // move right 2 pixels
```

---

### `MacroSub8(zpDest, value)`

Subtracts an immediate value from a zero-page byte.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpDest` | zero-page address | Byte to modify |
| `value` | byte literal | Value to subtract |

**Clobbers:** A

> Wraps on underflow (no borrow detection). Clamp first if needed.

```asm
MacroSub8(lives, 1)      // lives--
MacroClampByte(lives, 0, 3)   // ensure stays >= 0
```

---

### `MacroInc16(zpLo)`

Increments a 16-bit value stored across two adjacent zero-page bytes (`zpLo`, `zpLo+1`).

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpLo` | zero-page address | Low byte of 16-bit value; high byte must be at `zpLo+1` |

**Clobbers:** None (uses `inc` opcode — does not affect A)

```asm
// 16-bit score at ZERO_PAGE.PARAM_1 and ZERO_PAGE.PARAM_2
scoreLo: .byte 0 // at some zero-page address
scoreHi: .byte 0 // must immediately follow scoreLo
...
MacroInc16(scoreLo)   // score++
```

---

### `MacroDec16(zpLo)`

Decrements a 16-bit value stored across two adjacent zero-page bytes.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpLo` | zero-page address | Low byte; high byte at `zpLo+1` |

**Clobbers:** A

```asm
MacroDec16(timerLo)   // 16-bit countdown timer--
```

---

### `MacroClampByte(zpVal, min, max)`

Clamps a zero-page byte so `min <= value <= max`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpVal` | zero-page address | Byte to clamp (clamped in place) |
| `min` | byte literal | Minimum allowed value |
| `max` | byte literal | Maximum allowed value |

**Clobbers:** A

```asm
MacroClampByte(playerX, 2, 37)    // keep player 2 chars from each edge
MacroClampByte(lives, 0, 3)       // lives never goes negative or above 3
```

---

### `MacroSetBit(zpFlags, bit)`

Sets a single bit in a zero-page byte.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpFlags` | zero-page address | Flags byte to modify |
| `bit` | 0–7 | Bit number to set |

**Clobbers:** A

```asm
.label FLAG_PAUSED   = 0
.label FLAG_GAMEOVER = 1
...
MacroSetBit(gameFlags, FLAG_GAMEOVER)
```

---

### `MacroClearBit(zpFlags, bit)`

Clears a single bit in a zero-page byte.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpFlags` | zero-page address | Flags byte to modify |
| `bit` | 0–7 | Bit number to clear |

**Clobbers:** A

```asm
MacroClearBit(gameFlags, FLAG_PAUSED)   // un-pause
```

---

### `MacroToggleBit(zpFlags, bit)`

Flips a single bit in a zero-page byte using EOR.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpFlags` | zero-page address | Flags byte to modify |
| `bit` | 0–7 | Bit number to toggle |

**Clobbers:** A

```asm
MacroToggleBit(gameFlags, FLAG_PAUSED)   // toggle pause on/off
```

---

### `MacroBranchIfBitSet(zpFlags, bit, label)`

Branches to `label` if a bit in a zero-page byte is set (1).

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpFlags` | zero-page address | Flags byte to test |
| `bit` | 0–7 | Bit number to test |
| `label` | label | Branch destination |

**Clobbers:** A

```asm
MacroBranchIfBitSet(gameFlags, FLAG_GAMEOVER, handleGameOver)
```

---

### `MacroBranchIfBitClear(zpFlags, bit, label)`

Branches to `label` if a bit in a zero-page byte is clear (0).

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpFlags` | zero-page address | Flags byte to test |
| `bit` | 0–7 | Bit number to test |
| `label` | label | Branch destination |

**Clobbers:** A

```asm
MacroBranchIfBitClear(gameFlags, FLAG_PAUSED, runGameLogic)
// skips game logic when paused
```

---

## Memory Macros

**Requires:** `zeropage.asm` (for `MacroSwapBytes`)

---

### `MacroPushAll()`

Pushes A, X, Y onto the stack. Use at the start of IRQ handlers to preserve the main program's registers.

**Clobbers:** Nothing (saves all registers)  
**Stack effect:** +3 bytes

```asm
irqHandler:
    MacroPushAll()
    // ... handler code (can freely use A, X, Y) ...
    lda #$01
    sta INTERRUPT.STATUS         // acknowledge IRQ
    MacroPopAll()
    jmp INTERRUPT.SYS_IRQ_HANDLER
```

---

### `MacroPopAll()`

Pops Y, X, A from the stack in the correct reverse order (LIFO). Must be paired with `MacroPushAll()`.

**Restores:** A, X, Y  
**Stack effect:** -3 bytes

---

### `MacroMemFill(destAddr, value, count)`

Fills `count` bytes starting at `destAddr` with `value` using a runtime loop.

| Parameter | Type | Description |
|-----------|------|-------------|
| `destAddr` | address | Destination start address |
| `value` | byte literal | Fill value |
| `count` | byte literal | Number of bytes to fill (1–256; 0 fills 256 due to X wrap) |

**Clobbers:** A, X

> Prefer `MacroMemFill` over `MacroFillRect`/`MacroDrawHLine` for large regions — it emits only ~7 instructions regardless of size.

```asm
MacroMemFill(SCREEN.SCREEN_MEMORY, $20, 40)         // clear first row
MacroMemFill(SCREEN.SCREEN_CHARACTER_COLOR, 1, 250) // colour RAM white
```

---

### `MacroMemCopy(srcAddr, destAddr, count)`

Copies `count` bytes from `srcAddr` to `destAddr` using a runtime loop.

| Parameter | Type | Description |
|-----------|------|-------------|
| `srcAddr` | address | Source start address |
| `destAddr` | address | Destination start address |
| `count` | byte literal | Number of bytes to copy (1–256) |

**Clobbers:** A, X

> The copy runs forwards, so the regions may only overlap if `destAddr` is below `srcAddr`.

```asm
MacroMemCopy(levelData, SCREEN.SCREEN_MEMORY, 250)   // copy first 250 bytes of level
```

---

### `MacroZeroPage(zpStart, count)`

Writes zero to `count` consecutive zero-page bytes starting at `zpStart`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpStart` | zero-page address | First address to zero |
| `count` | byte literal | Number of bytes |

**Clobbers:** A, X

```asm
MacroZeroPage(ZERO_PAGE.PARAM_1, 9)   // clear all 9 parameter registers
```

---

### `MacroSwapBytes(zpA, zpB)`

Swaps the values of two zero-page bytes using `ZERO_PAGE.TEMP` as scratch.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpA` | zero-page address | First byte |
| `zpB` | zero-page address | Second byte |

**Clobbers:** A  
**Uses:** `ZERO_PAGE.TEMP ($02)` — ensure it is free before calling

```asm
lda #10
sta ZERO_PAGE.PARAM_1
lda #30
sta ZERO_PAGE.PARAM_2

MacroSwapBytes(ZERO_PAGE.PARAM_1, ZERO_PAGE.PARAM_2)
// PARAM_1 is now 30, PARAM_2 is now 10
```

---

## Timing Macros

**Requires:** `screen.asm`, `interrupt.asm`

---

### `MacroWaitRasterLine(line)`

Busy-waits until the VIC-II raster reaches exactly `line`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `line` | 0–255 | Raster line to wait for |

**Clobbers:** A

> **Use case:** Raster colour splits — change a register at a precise screen position.  
> **Limitation:** Only tests `$D012` (bits 0–7). For lines > 255 you would need to also check bit 7 of `$D011`, but the C64 display area is 0–311 PAL and 0–262 NTSC; lines 256+ are in the non-visible vblank region.

```asm
// Split: blue border in top half, red in bottom half
MacroWaitRasterLine(100)
MacroSetBorderColor(COLOR.red)

MacroWaitRasterLine(200)
MacroSetBorderColor(COLOR.blue)
```

---

### `MacroWaitVBlank()`

Busy-waits until the start of the vertical blanking interval using a two-phase wait to avoid false triggers.

**Clobbers:** A  
**Parameters:** None

> **Two-phase logic:**  
> Phase 1: Wait until `$D012 == $FF` (confirm raster is AT line $FF).  
> Phase 2: Wait until `$D012 != $FF` (confirm it has MOVED PAST $FF).  
> This prevents false triggers if you call the macro when the raster is already at $FF.

```asm
mainLoop:
    MacroWaitVBlank()      // sync to frame start
    // update game logic here — happens exactly once per frame
    jmp mainLoop
```

---

### `MacroWaitFrames(zpCounter, frames)`

Waits for exactly `frames` complete vertical blanks to pass.

| Parameter | Type | Description |
|-----------|------|-------------|
| `zpCounter` | zero-page address | Scratch byte used as frame counter (will be destroyed) |
| `frames` | byte literal | Number of frames to wait (1–255) |

**Clobbers:** A

> Internally calls `MacroWaitVBlank()` in a loop. This is a **blocking** wait — no other code runs during this time. Use it for splash screens, delays, simple animation pauses, and timed sequences only. For game loops, use `MacroWaitVBlank` once per iteration instead.

```asm
// Show a title screen for 5 seconds (250 PAL frames)
MacroWaitFrames(ZERO_PAGE.TEMP, 250)
jmp startGame
```

```asm
// Flash border
lda #5
sta ZERO_PAGE.TEMP
!flashLoop:
    MacroSetBorderColor(COLOR.red)
    MacroWaitFrames(ZERO_PAGE.PARAM_1, 10)
    MacroSetBorderColor(COLOR.black)
    MacroWaitFrames(ZERO_PAGE.PARAM_1, 10)
    dec ZERO_PAGE.TEMP
    bne !flashLoop-
```

---

### `MacroSetRasterIRQ(line, handlerAddr)`

Performs the full 10-instruction raster IRQ setup sequence — call this once at startup.

| Parameter | Type | Description |
|-----------|------|-------------|
| `line` | 0–255 | Raster line at which the IRQ fires |
| `handlerAddr` | address | Label of your IRQ handler routine |

**Clobbers:** A  
**Side effect:** Disables CIA-1 timer IRQs, enables VIC raster IRQ, sets IRQ vector at `$0314`/`$0315`, clears `$D011` MSB.

> **What it does (in order):**
> 1. `sei` — disable interrupts during setup
> 2. Disable CIA timer IRQs: `lda #$7F / sta INTERRUPT.REG`
> 3. Enable VIC raster IRQ: `lda RASTER_SPRITE_INT_REG / ora #$01 / sta RASTER_SPRITE_INT_REG`
> 4. Clear `$D011` bit 7 (MSB of raster line register): `lda $D011 / and #$7F / sta $D011`
> 5. Set raster line: `lda #line / sta INTERRUPT.RASTER_LINE`
> 6. Write handler address low/high to `$0314`/`$0315`
> 7. `cli` — re-enable interrupts

```asm
start:
    MacroSetRasterIRQ($80, myIRQ)
    // ... rest of setup ...

myIRQ:
    MacroPushAll()
    // ... handler code ...
    lda #$01
    sta INTERRUPT.STATUS        // acknowledge ($D019 "1 clears" latch!)
    MacroPopAll()
    jmp INTERRUPT.SYS_IRQ_HANDLER
```

> **IMPORTANT:** Inside the IRQ handler, acknowledge the interrupt by writing `$01` to `$D019` (`INTERRUPT.STATUS`). Do **not** use `dec $D019` — the register uses a "1 clears" latch, not a normal decrement register.

---

## Zero-Page Address Reference

| Label | Address | Purpose |
|-------|---------|---------|
| `ZERO_PAGE.TEMP` | `$02` | Scratch byte used by several macros |
| `ZERO_PAGE.PARAM_1` | `$73` | General parameter / argument passing |
| `ZERO_PAGE.PARAM_2` | `$74` | |
| `ZERO_PAGE.PARAM_3` | `$75` | |
| `ZERO_PAGE.PARAM_4` | `$76` | |
| `ZERO_PAGE.PARAM_5` | `$77` | |
| `ZERO_PAGE.PARAM_6` | `$78` | |
| `ZERO_PAGE.PARAM_7` | `$79` | |
| `ZERO_PAGE.PARAM_8` | `$7A` | |
| `ZERO_PAGE.PARAM_9` | `$7B` | |
| `ZERO_PAGE.ADDRESS_LOW` | `$FB` | 16-bit pointer low byte |
| `ZERO_PAGE.ADDRESS_HIGH` | `$FC` | 16-bit pointer high byte |
| `ZERO_PAGE.ADDRESS_LOW_2` | `$FD` | Second 16-bit pointer low byte |
| `ZERO_PAGE.ADDRESS_HIGH_2` | `$FE` | Second 16-bit pointer high byte |

---

## Colour Constants

From `color.asm`:

| Constant | Value | Colour |
|----------|-------|--------|
| `COLOR.black` | 0 | Black |
| `COLOR.white` | 1 | White |
| `COLOR.red` | 2 | Red |
| `COLOR.cyan` | 3 | Cyan |
| `COLOR.purple` | 4 | Purple |
| `COLOR.green` | 5 | Green |
| `COLOR.blue` | 6 | Blue |
| `COLOR.yellow` | 7 | Yellow |
| `COLOR.orange` | 8 | Orange |
| `COLOR.brown` | 9 | Brown |
| `COLOR.lred` | 10 | Light red |
| `COLOR.dgrey` | 11 | Dark grey |
| `COLOR.grey` | 12 | Medium grey |
| `COLOR.lgreen` | 13 | Light green |
| `COLOR.lblue` | 14 | Light blue |
| `COLOR.lgrey` | 15 | Light grey |

---

## Example Programs

| Example | File | Demonstrates |
|---------|------|-------------|
| 13 | `src/examples/13-macros-display/display.asm` | All display macros |
| 14 | `src/examples/14-macros-sprite/sprite.asm` | Sprite macros (all but the multicolour pair) |
| 15 | `src/examples/15-macros-input/input.asm` | Joystick + keyboard |
| 16 | `src/examples/16-macros-sound/sound.asm` | SID audio |
| 17 | `src/examples/17-macros-math/math.asm` | Arithmetic + flags |
| 18 | `src/examples/18-macros-memory/memory.asm` | Memory copy + IRQ save/restore |
| 19 | `src/examples/19-macros-timing/timing.asm` | Raster split, vblank, IRQ |
