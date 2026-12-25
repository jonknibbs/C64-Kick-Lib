# Kick-Lib-Game

A Commodore 64 starter game in Kick Assembler, built on
[C64-Kick-Lib](https://github.com/jonknibbs/C64-Kick-Lib). Move the face with a joystick in
port 2 and collect the coins. It runs on PAL and NTSC.

## Build and run

Open this folder (not the one above it) in VS Code.

- `Ctrl+Shift+B` assembles `src/main.asm` into `build/main.prg`.
- `Tasks: Run Task` > `VICE: Run` builds it and starts it in VICE.
- `Tasks: Run Task` > `C64 Debugger: Debug` builds it and opens it in C64 Debugger.

The tasks take the tool paths from the Kick Assembler extension's settings in VS Code:
`kickassembler.java.runtime`, `kickassembler.assembler.jar`, `kickassembler.emulator.runtime`
(VICE) and `kickassembler.debugger.runtime` (C64 Debugger).

## Files

- `src/main.asm`: the game. Settings such as speed and screen edges are at the top, and the
  sprites are drawn as text at the bottom.
- `src/lib/`: labels for the hardware, copied from C64-Kick-Lib.
- `src/lib/macros/`: its macros. `MACROS.md` describes each one.
- `src/tables/screenRows.asm`: the address of each screen row (not used yet).

## The library copy

`src/lib` and `src/tables` are copies, so this folder works on its own: copy it anywhere to
start a new game. Library fixes don't reach it until you copy those folders across again.

## Licence

[MIT](LICENSE)
