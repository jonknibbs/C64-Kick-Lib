# C64-Kick-Lib

Labels and macros for writing Commodore 64 programs in Kick Assembler, with 19 small
examples and a starter game.

- [Examples](#examples)
- [Library files](#library-files-srclib)
- [Macro library](#macro-library-srclibmacros), and the full [macro reference](src/lib/macros/MACROS.md)
- [Starter game](#starter-game-kick-lib-game)
- [Build](#build)

---

Structure of a Opcode

Byte 1  | Byte 2           | Byte 3
Opcode  | Operand Low Byte | Operand High Byte 

Assembler will make it easier to for the developer allowing them to use a mnemonic for the opcode and have address written in big endian format.
The same mnemonic could be used to reprent multiple opcodes and the assembler will determine the opcode from the rest of the command.
E.G.
`lda $10`
`lda $1040`

## Addressing Modes

### Immediate

`lda #$45`

### Zero Page

`lda $09` // Load from address $09 in zero page.

### Zero Page Indexed

`ldx #$01` // Load 1 into the x register.
`lda $09, x` // Load value from address $09 + $01 in zero page.

### Absolute

`lda $4009` // Load value from the address $4009.

### Absolute Indexed

`ldx #$01` // Load 1 into the x register.
`lda $4009, x` // Load value from address $4009 + $01 in memory.

### Indexed Indirect

`lda #$00`
`sta $11`
`lda #$40`
`sta $12` // Store address in zero page $11 and $12 (low byte first).
`ldx #$01`
`lda ($10, x)` //Combines $10 and x ($01) to get the address $11, the value from $11 and $12 is returned ($00 & $40) and the value is loaded from that address.

### Indirect Indexed

`lda #$00`
`sta $11`
`lda #$40`
`sta $12` // Store address in zero page $11 and $12 (low byte first).
`ldy #$01`
`lda ($11), y` // Works similar to Indexed Indirect but the index is used on the address loaded from zero page rather than the zero page address.
               // Loads the value from $11 & $12 ($4000) then it's combined with the index to give a result for $4001 from which the value is loaded.


### Indirect

`jmp ($4000)` // Jump to the address stored at $4000 (low byte) and $4001 (high byte).


### Implied

`inx` // No operand required.

---

## Examples

| # | Folder | File | Concept |
|---|--------|------|---------|
| 1 | `1-hello-world` | `hello.asm` | Writing text to screen memory and colour RAM; null-terminated string loop |
| 2 | `2-wait-for-raster` | `raster.asm` | Busy-wait polling of `SCREEN.RASTER_LINE` ($D012) to synchronise with the electron beam |
| 3 | `3-enabling-sprites` | `sprites.asm` | Enabling a sprite with `MacroEnableSprite`, setting position and pointer, inline sprite data |
| 4 | `4-indirect-indexed` | `indirect.asm` | Indirect indexed addressing `(zp),y`; using `SCREEN_TABLE` lookup to resolve row addresses |
| 5 | `5-interrupts` | `interrupts.asm` | Setting up a VIC-II raster IRQ; redirecting the IRQ vector ($0314/$0315); chaining to `SYS_IRQ_HANDLER` |
| 6 | `6-maths` | `maths.asm` | 8-bit & 16-bit addition/subtraction; shift-based multiply; Binary Coded Decimal (`sed`/`cld`) |
| 7 | `7-joystick` | `joystick.asm` | Reading joystick port 2 via CIA-1 ($DC00); active-low bit testing; moving a cursor with `(zp),y` |
| 8 | `8-sid-sound` | `sound.asm` | SID chip registers; ADSR envelope; playing two notes with sawtooth waveform; gate bit start/release |
| 9 | `9-sprite-collision` | `collision.asm` | Moving a sprite each frame; polling `SPRITE_COLL_SPRITE` ($D01E) for sprite-sprite overlap; reading clears the register |
| 10 | `10-custom-charset` | `charset.asm` | CPU banking via processor port ($01); copying charset ROM to RAM; redefining a character; setting VIC $D018 |
| 11 | `11-scrolling-tiles` | `scrolling.asm` | Hardware horizontal scroll via `$D016` bits 0–2; frame counter; combining scroll offset with screen control register |
| 12 | `12-bg-collision` | `bgcollision.asm` | Sprite vs background tile collision via `SPRITE_COLL_BG` ($D01F); why `$A0` (solid block) triggers it but `$20` (space) doesn't; bouncing sprite |
| 13 | `13-macros-display` | `display.asm` | Display macros: fills, lines, boxes, characters and numbers |
| 14 | `14-macros-sprite` | `sprite.asm` | Sprite macros: position, colour, size, priority, hiding, and X positions over 255 |
| 15 | `15-macros-input` | `input.asm` | Input macros: joystick directions, fire, and reading the keyboard matrix |
| 16 | `16-macros-sound` | `sound.asm` | Sound macros: envelopes, notes, pulse width, filter and noise |
| 17 | `17-macros-math` | `math.asm` | Math macros: a 16-bit score, clamped lives, and flag bits for pause and game over |
| 18 | `18-macros-memory` | `memory.asm` | Memory macros: fill, copy, swap, and saving registers in an IRQ handler |
| 19 | `19-macros-timing` | `timing.asm` | Timing macros: raster split, vertical blank, frame delays and a raster IRQ |

---

## Library Files (`src/lib/`)

| File | Namespace | Contents |
|------|-----------|----------|
| `screen.asm` | `SCREEN` | Border/screen colour, screen memory address, raster line registers |
| `sprite.asm` | `SPRITE_0`–`SPRITE_7` | Per-sprite pointer/X/Y labels; `SPRITE_ENABLE/HIRES/DOUBLE_X/Y`; collision registers; `MacroEnableSprite` / `MacroDisableSprite` |
| `interrupt.asm` | `INTERRUPT` | IRQ vector ($0314/$0315), `SYS_IRQ_HANDLER`, raster/CIA interrupt registers |
| `kernal.asm` | `KERNAL` | `CLEAR_SCREEN` ($E544) |
| `color.asm` | `COLOR` | 16 C64 colour constants (`COLOR.black` … `COLOR.lgrey`) |
| `zeropage.asm` | `ZERO_PAGE` | `TEMP`, `PARAM_1`–`PARAM_9`, `ADDRESS_LOW/HIGH`, `ADDRESS_LOW_2/HIGH_2` |
| `cia.asm` | `CIA` | CIA-1/2 port registers; joystick bit constants (`JOY2_UP` etc.) |
| `sid.asm` | `SID` | Full SID register map (3 voices + filter/volume); waveform constants |

### Macro Library (`src/lib/macros/`)

Import the file you need, after the label files it uses. Kick Assembler reports unknown
symbols if one is missing. [MACROS.md](src/lib/macros/MACROS.md) describes every macro.

| File | Needs | Count | Macros |
|------|-------|-------|--------|
| `display.asm` | `screen`, `color` | 13 | `MacroSetBorderColor`, `MacroSetScreenColor`, `MacroFillScreen`, `MacroFillRow`, `MacroClearRow`, `MacroPrintChar`, `MacroDrawHLine`, `MacroDrawVLine`, `MacroDrawBox`, `MacroFillRect`, `MacroPrintNumber`, `MacroSetVICBank`, `MacroSetCharset` |
| `sprite.asm` | `sprite` | 11 | `MacroSetSpritePos`, `MacroSetSpritePointer`, `MacroSetSpriteColor`, `MacroSpriteDoubleSize`, `MacroSpriteSingleSize`, `MacroSpriteToFront`, `MacroSpriteBehindBG`, `MacroSpriteMulticolor`, `MacroSpriteHiRes`, `MacroMoveOffScreen`, `MacroSpriteXFull` |
| `input.asm` | `cia` | 8 | `MacroReadJoy2`, `MacroReadJoy1`, `MacroBranchIfUp`, `MacroBranchIfDown`, `MacroBranchIfLeft`, `MacroBranchIfRight`, `MacroBranchIfFire`, `MacroReadKeyRow` |
| `sound.asm` | `sid` | 8 | `MacroSIDPlayNote`, `MacroSIDReleaseNote`, `MacroSIDSetADSR`, `MacroSIDSetVolume`, `MacroSIDSilence`, `MacroSIDNoise`, `MacroSIDPulseWidth`, `MacroSIDFilter` |
| `math.asm` | none | 10 | `MacroAdd8`, `MacroSub8`, `MacroInc16`, `MacroDec16`, `MacroClampByte`, `MacroSetBit`, `MacroClearBit`, `MacroToggleBit`, `MacroBranchIfBitSet`, `MacroBranchIfBitClear` |
| `memory.asm` | `zeropage` | 6 | `MacroPushAll`, `MacroPopAll`, `MacroMemFill`, `MacroMemCopy`, `MacroZeroPage`, `MacroSwapBytes` |
| `timing.asm` | `screen`, `interrupt` | 4 | `MacroWaitRasterLine`, `MacroWaitVBlank`, `MacroWaitFrames`, `MacroSetRasterIRQ` |

**Usage example:**
```
#import "../../lib/screen.asm"
#import "../../lib/color.asm"
#import "../../lib/interrupt.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"
#import "../../lib/macros/timing.asm"
#import "../../lib/macros/memory.asm"

start:
    MacroSetBorderColor(COLOR.black)
    MacroFillScreen($20, COLOR.black)   // clear screen
    MacroPrintChar(12, 15, $01, COLOR.white)

    MacroSetRasterIRQ($80, myIrqHandler)
    jmp *                               // the main program would go here

myIrqHandler:
    MacroPushAll()
    // ... handler logic ...
    lda #$01
    sta INTERRUPT.STATUS
    MacroPopAll()
    jmp INTERRUPT.SYS_IRQ_HANDLER
```

### Lookup Tables (`src/tables/`)

| File | Label | Contents |
|------|-------|---------|
| `screenRows.asm` | `SCREEN_TABLE.LOW` / `SCREEN_TABLE.HIGH` | 25-entry lo/hi byte lookup for screen row base addresses |

**Usage:**
```
ldx #rowNumber                   // 0–24
lda SCREEN_TABLE.LOW, x
sta ZERO_PAGE.ADDRESS_LOW
lda SCREEN_TABLE.HIGH, x
sta ZERO_PAGE.ADDRESS_HIGH
ldy #columnNumber
lda #character
sta (ZERO_PAGE.ADDRESS_LOW), y
```

---

## Starter Game (`Kick-Lib-Game/`)

A small coin-collecting game built on the library. The folder has its own copy of the
library, so you can copy it anywhere to start a new game. See its
[README](Kick-Lib-Game/README.md).

---

## Build

Requires [KickAssembler](http://theweb.dk/KickAssembler/) (Java).

```
java -jar KickAss.jar src/examples/1-hello-world/hello.asm -o build/hello.prg
```

Run the resulting `.prg` in [VICE](https://vice-emu.sourceforge.io/) (`x64sc`) or load it on real hardware.

In VS Code with the Kick Assembler extension, `Ctrl+Shift+B` assembles the current file into
`build/`, and `Tasks: Run Task` > `Run Current File in VICE` builds and runs it.

---

## Licence

[MIT](LICENSE)
