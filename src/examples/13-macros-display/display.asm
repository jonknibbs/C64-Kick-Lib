// Example 13 - Display Macros
// Demonstrates the macros in src/lib/macros/display.asm
//
// Shows:
//   MacroSetBorderColor   — set border with one call
//   MacroSetScreenColor   — set background colour
//   MacroFillScreen       — fill all 1000 cells
//   MacroFillRow          — fill a single row
//   MacroClearRow         — erase a row to spaces/black
//   MacroPrintChar        — write one character at row/col
//   MacroDrawHLine        — horizontal run of characters (health bar)
//   MacroDrawVLine        — vertical run (side wall)
//   MacroDrawBox          — PETSCII box outline (menu panel)
//   MacroFillRect         — filled rectangle (score area background)
//   MacroPrintNumber      — 0-99 as two decimal screen digits

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/zeropage.asm"
#import "../../lib/macros/display.asm"

BasicUpstart2(start)
*=$3000 "Program Start"

// A score value to print as decimal digits
score: .byte 73

start:
    // --- Background and border ---
    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.blue)

    // --- Fill entire screen with dots, white ---
    MacroFillScreen($2E, COLOR.white)       // $2E = '.' in PETSCII screen codes

    // --- Draw a box outline for a panel (row 1, col 1, 20 wide, 5 tall) ---
    MacroDrawBox(1, 1, 20, 5)

    // --- Fill the inside of the box with a background tile ---
    MacroFillRect(2, 2, 18, 3, $20, COLOR.white)    // spaces = clear interior; white for the number

    // --- Print a label inside the box ---
    MacroPrintChar(2, 4, $13, COLOR.yellow)    // $13 = 'S' in screen codes
    MacroPrintChar(2, 5, $03, COLOR.yellow)    // 'C'
    MacroPrintChar(2, 6, $0F, COLOR.yellow)    // 'O'
    MacroPrintChar(2, 7, $12, COLOR.yellow)    // 'R'
    MacroPrintChar(2, 8, $05, COLOR.yellow)    // 'E'

    // --- Print the score value (0-99) as two decimal digits ---
    MacroPrintNumber(3, 4, score)

    // --- Draw a health bar in row 10 using a horizontal line ---
    // Full bar: 20 solid blocks; current health = 12 (shown in cyan)
    // First fill 20-wide background in dark grey, then overlay 12 in cyan
    MacroDrawHLine(10, 10, 20, $A0, COLOR.dgrey)    // empty portion
    MacroDrawHLine(10, 10, 12, $A0, COLOR.cyan)     // filled portion (health=12)

    // --- Draw a vertical wall of blocks on column 38 (right edge) ---
    MacroDrawVLine(0, 38, 25, $A0, COLOR.red)

    // --- Clear row 24 (bottom status bar) then write a message ---
    MacroClearRow(24)
    MacroFillRow(24, $20, COLOR.black)

    // Print "READY" label at bottom left (screen codes for R,E,A,D,Y)
    MacroPrintChar(24, 1, $12, COLOR.lgrey)   // R
    MacroPrintChar(24, 2, $05, COLOR.lgrey)   // E
    MacroPrintChar(24, 3, $01, COLOR.lgrey)   // A
    MacroPrintChar(24, 4, $04, COLOR.lgrey)   // D
    MacroPrintChar(24, 5, $19, COLOR.lgrey)   // Y

!halt:
    jmp !halt-
