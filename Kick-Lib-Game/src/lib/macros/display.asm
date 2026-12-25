// display.asm — Screen and display macros
// Requires: screen.asm, color.asm
//
// Compile-time params (char, color, row, col, width, height) are evaluated
// by KickAssembler at assemble time, so expressions like row*40+col are free.
// Runtime loops are used where sizes are large; .for loops are used where
// generating individual stores is cheaper than loop overhead.

#importonce

////////////////////////////////////////////////////////////
// MacroSetBorderColor(color)
// Set the border colour to a compile-time constant.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetBorderColor(color) {
    lda #color
    sta SCREEN.BORDER_COLOR
}

////////////////////////////////////////////////////////////
// MacroSetScreenColor(color)
// Set the background (paper) colour to a compile-time constant.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetScreenColor(color) {
    lda #color
    sta SCREEN.SCREEN_COLOR
}

////////////////////////////////////////////////////////////
// MacroFillScreen(char, color)
// Fill all 1000 screen cells with 'char' and all 1000 colour RAM cells
// with 'color'. Uses the 4-chunk trick: one loop of 250 iterations with
// four stores per iteration covers exactly 1000 bytes. X runs 250 to 1, so the
// addresses are one lower (counting down to 0 with bpl fails from 128 up).
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroFillScreen(char, color) {
    ldx #250
    lda #char
!fillScrLoop:
    sta SCREEN.SCREEN_MEMORY +   0 - 1, x
    sta SCREEN.SCREEN_MEMORY + 250 - 1, x
    sta SCREEN.SCREEN_MEMORY + 500 - 1, x
    sta SCREEN.SCREEN_MEMORY + 750 - 1, x
    dex
    bne !fillScrLoop-

    ldx #250
    lda #color
!fillColLoop:
    sta SCREEN.SCREEN_CHARACTER_COLOR +   0 - 1, x
    sta SCREEN.SCREEN_CHARACTER_COLOR + 250 - 1, x
    sta SCREEN.SCREEN_CHARACTER_COLOR + 500 - 1, x
    sta SCREEN.SCREEN_CHARACTER_COLOR + 750 - 1, x
    dex
    bne !fillColLoop-
}

////////////////////////////////////////////////////////////
// MacroFillRow(row, char, color)
// Fill one 40-column row with 'char' and 'color'.
// Row address is computed at assemble time. X-indexed runtime loop.
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroFillRow(row, char, color) {
    ldx #39
    lda #char
!fillRowScrLoop:
    sta SCREEN.SCREEN_MEMORY + row*40, x
    dex
    bpl !fillRowScrLoop-
    ldx #39
    lda #color
!fillRowColLoop:
    sta SCREEN.SCREEN_CHARACTER_COLOR + row*40, x
    dex
    bpl !fillRowColLoop-
}

////////////////////////////////////////////////////////////
// MacroClearRow(row)
// Erase one row (space characters, black colour).
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroClearRow(row) {
    MacroFillRow(row, $20, COLOR.black)
}

////////////////////////////////////////////////////////////
// MacroPrintChar(row, col, char, color)
// Write a single character and its colour at a fixed screen position.
// Row and col are compile-time constants; the address is pure assemble-time
// arithmetic — zero runtime overhead.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroPrintChar(row, col, char, color) {
    lda #char
    sta SCREEN.SCREEN_MEMORY + row*40 + col
    lda #color
    sta SCREEN.SCREEN_CHARACTER_COLOR + row*40 + col
}

////////////////////////////////////////////////////////////
// MacroDrawHLine(row, col, width, char, color)
// Draw a horizontal run of 'width' identical characters.
// Generates 'width' individual store pairs at assemble time — no runtime loop.
// Best for small fixed widths (health bars, score underlining, short walls).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroDrawHLine(row, col, width, char, color) {
    lda #char
    .for (var i = 0; i < width; i++) {
        sta SCREEN.SCREEN_MEMORY + row*40 + col + i
    }
    lda #color
    .for (var i = 0; i < width; i++) {
        sta SCREEN.SCREEN_CHARACTER_COLOR + row*40 + col + i
    }
}

////////////////////////////////////////////////////////////
// MacroDrawVLine(row, col, height, char, color)
// Draw a vertical run of 'height' identical characters down column 'col'.
// Generates 'height' individual store pairs at assemble time.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroDrawVLine(row, col, height, char, color) {
    lda #char
    .for (var i = 0; i < height; i++) {
        sta SCREEN.SCREEN_MEMORY + (row+i)*40 + col
    }
    lda #color
    .for (var i = 0; i < height; i++) {
        sta SCREEN.SCREEN_CHARACTER_COLOR + (row+i)*40 + col
    }
}

////////////////////////////////////////////////////////////
// MacroDrawBox(row, col, width, height)
// Draw a box outline using PETSCII box-drawing screen codes.
// Characters used (screen codes — verify against your charset):
//   $70 = ┌  $6E = ┐  $6D = └  $7D = ┘  $40 = ─  $5D = │
// All positions are generated at assemble time — no runtime loop.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroDrawBox(row, col, width, height) {
    // Top edge
    lda #$70
    sta SCREEN.SCREEN_MEMORY + row*40 + col                   // top-left corner
    lda #$40
    .for (var i = 1; i < width-1; i++) {
        sta SCREEN.SCREEN_MEMORY + row*40 + col + i           // top horizontal
    }
    lda #$6E
    sta SCREEN.SCREEN_MEMORY + row*40 + col + width - 1       // top-right corner

    // Side edges
    lda #$5D
    .for (var j = 1; j < height-1; j++) {
        sta SCREEN.SCREEN_MEMORY + (row+j)*40 + col           // left vertical
        sta SCREEN.SCREEN_MEMORY + (row+j)*40 + col + width-1 // right vertical
    }

    // Bottom edge
    lda #$6D
    sta SCREEN.SCREEN_MEMORY + (row+height-1)*40 + col        // bottom-left corner
    lda #$40
    .for (var i = 1; i < width-1; i++) {
        sta SCREEN.SCREEN_MEMORY + (row+height-1)*40 + col + i // bottom horizontal
    }
    lda #$7D
    sta SCREEN.SCREEN_MEMORY + (row+height-1)*40 + col + width-1 // bottom-right corner
}

////////////////////////////////////////////////////////////
// MacroFillRect(row, col, width, height, char, color)
// Fill a rectangular region of screen and colour RAM.
// All positions generated at assemble time — best for small fixed rects
// (score panels, HUD areas). For large rects use a runtime loop instead.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroFillRect(row, col, width, height, char, color) {
    lda #char
    .for (var r = 0; r < height; r++) {
        .for (var c = 0; c < width; c++) {
            sta SCREEN.SCREEN_MEMORY + (row+r)*40 + col + c
        }
    }
    lda #color
    .for (var r = 0; r < height; r++) {
        .for (var c = 0; c < width; c++) {
            sta SCREEN.SCREEN_CHARACTER_COLOR + (row+r)*40 + col + c
        }
    }
}

////////////////////////////////////////////////////////////
// MacroPrintNumber(row, col, zpValue)
// Print a zero-page byte (0–99) as two decimal digits at row/col.
// Uses repeated subtraction to find tens, remainder is units.
// Screen codes for digits 0–9 are $30–$39 (same as ASCII).
// Clobbers: A, X
////////////////////////////////////////////////////////////
.macro MacroPrintNumber(row, col, zpValue) {
    ldx #0                  // X = tens digit
    lda zpValue
!pnSub:
    sec
    sbc #10
    bcc !pnDone+            // went negative: done dividing
    inx
    jmp !pnSub-
!pnDone:
    clc
    adc #10                 // restore: add back the over-subtracted 10
    clc
    adc #$30                // convert units digit to screen code
    sta SCREEN.SCREEN_MEMORY + row*40 + col + 1
    txa
    clc
    adc #$30                // convert tens digit to screen code
    sta SCREEN.SCREEN_MEMORY + row*40 + col
}

////////////////////////////////////////////////////////////
// MacroSetVICBank(bank)
// Switch which 16KB bank the VIC-II sees (0–3).
//   bank 0 = $0000–$3FFF   bank 1 = $4000–$7FFF
//   bank 2 = $8000–$BFFF   bank 3 = $C000–$FFFF
// Sets CIA-2 DDR bits 0–1 to output, then writes the bank select value.
// Must be called before MacroSetCharset if screen/charset are outside bank 0.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetVICBank(bank) {
    lda $DD02               // CIA-2 data direction register
    ora #%00000011          // bits 0-1 = output
    sta $DD02
    lda $DD00               // CIA-2 port A
    and #%11111100          // clear bank select bits
    ora #(3 - bank)         // VIC bank bits are inverted: 3=bank0, 0=bank3
    sta $DD00
}

////////////////////////////////////////////////////////////
// MacroSetCharset(charsetAddr, screenAddr)
// Write the correct $D018 value to point VIC-II at a charset and screen
// base address. Both must be aligned to their respective boundaries
// (charset: 2KB; screen: 1KB) within the current VIC bank.
// Formula: $D018 = ((screenAddr/1024) << 4) | ((charsetAddr/2048) << 1), using
// each address's offset within its 16KB bank (& $3FFF).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetCharset(charsetAddr, screenAddr) {
    .var d018val = (((screenAddr & $3FFF) / 1024) << 4) | (((charsetAddr & $3FFF) / 2048) << 1)
    lda #d018val
    sta $D018
}
