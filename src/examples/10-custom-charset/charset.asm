// Example 10 - Custom Character Set
// Demonstrates how to define your own characters on the C64.
//
// The C64's default character ROM lives at $D000 but is normally hidden behind
// this I/O area. To copy it into RAM we must temporarily switch the CPU memory
// map: writing %00110011 to $01 (the processor port) maps BASIC ROM, KERNAL ROM,
// and the character ROM visible at $D000, while disabling I/O.
//
// Steps:
//   1. Copy the ROM charset from $D000 into RAM at $2000  (2KB = 256 chars)
//   2. Re-enable I/O by restoring $01 to %00110111
//   3. Redefine one character's 8 bytes in the RAM copy
//   4. Tell VIC-II to use the RAM charset via the GRAPHICS_POINTER register ($D018)
//   5. Print the custom character to the screen
//
// Key concepts:
//   - CPU memory banking via processor port ($01)
//   - VIC charset location bits in $D018
//   - Character data format: 8 bytes, 1 bit per pixel, MSB = leftmost pixel

#importonce
#import "../../lib/screen.asm"
#import "../../lib/kernal.asm"
#import "../../lib/color.asm"
#import "../../lib/zeropage.asm"

// VIC graphics pointer register - selects screen RAM and charset locations
.label GRAPHICS_POINTER = $D018

// Processor port - controls ROM/RAM/I-O banking
.label CPU_BANK = $01

// Where we will copy the charset in RAM (must be aligned to 2KB boundary)
.label CHARSET_RAM  = $2000

// Character ROM address when I/O is disabled
.label CHARSET_ROM  = $D000

// Which character to customise, as a screen code (65 is normally the spade)
.label CUSTOM_CHAR  = 65

BasicUpstart2(start)
*=$3000 "Program Start"

start:
    jsr KERNAL.CLEAR_SCREEN
    lda #COLOR.black
    sta SCREEN.SCREEN_COLOR

    ////////////////////////////////////////////////////////////
    // Step 1: Disable I/O, copy charset ROM $D000 → $2000
    ////////////////////////////////////////////////////////////
    // Switch to ROM-visible mode: %00110011
    //   Bits 0-1 = 11 → BASIC+KERNAL ROM on
    //   Bit  2   = 0  → I/O area DISABLED (so $D000 = char ROM)
    // Interrupts must be off meanwhile: the KERNAL's handler needs the I/O area to
    // acknowledge them, so without it they would fire again and again.
    sei
    lda #%00110011
    sta CPU_BANK

    // Copy 2048 bytes ($000-$7FF) from $D000 to $2000
    // We use a 256-byte page loop (8 pages = 2KB)
    lda #<CHARSET_ROM
    sta ZERO_PAGE.ADDRESS_LOW
    lda #>CHARSET_ROM
    sta ZERO_PAGE.ADDRESS_HIGH

    lda #<CHARSET_RAM
    sta ZERO_PAGE.ADDRESS_LOW_2
    lda #>CHARSET_RAM
    sta ZERO_PAGE.ADDRESS_HIGH_2

    ldx #8              // 8 pages of 256 bytes
copyPage:
    ldy #0
copyByte:
    lda (ZERO_PAGE.ADDRESS_LOW), y
    sta (ZERO_PAGE.ADDRESS_LOW_2), y
    iny
    bne copyByte        // loop until Y wraps from $FF to $00
    inc ZERO_PAGE.ADDRESS_HIGH
    inc ZERO_PAGE.ADDRESS_HIGH_2
    dex
    bne copyPage

    ////////////////////////////////////////////////////////////
    // Step 2: Re-enable I/O (%00110111)
    ////////////////////////////////////////////////////////////
    lda #%00110111
    sta CPU_BANK
    cli

    ////////////////////////////////////////////////////////////
    // Step 3: Redefine character CUSTOM_CHAR in RAM
    // Overwrite the 8 data bytes for screen code 65
    // Each bit = one pixel, MSB is leftmost. This draws a smiley face.
    ////////////////////////////////////////////////////////////
    lda #<(CHARSET_RAM + CUSTOM_CHAR * 8)
    sta ZERO_PAGE.ADDRESS_LOW
    lda #>(CHARSET_RAM + CUSTOM_CHAR * 8)
    sta ZERO_PAGE.ADDRESS_HIGH

    ldy #0
    lda #%00111100  // ..XXXX..
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%01000010  // .X....X.
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%10100101  // X.X..X.X
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%10000001  // X......X
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%10100101  // X.X..X.X  (eyes)
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%10011001  // X..XX..X  (mouth)
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%01000010  // .X....X.
    sta (ZERO_PAGE.ADDRESS_LOW), y
    iny
    lda #%00111100  // ..XXXX..
    sta (ZERO_PAGE.ADDRESS_LOW), y

    ////////////////////////////////////////////////////////////
    // Step 4: Point VIC-II at our new charset in RAM
    // $D018 bits 3-1 = charset address / 2048
    // Charset at $2000 → $2000 / 2048 = 4 → bits 3-1 = %100 = $08 in lower nibble
    // Screen at $0400 → $0400 / 1024 = 1 → bits 7-4 = %0001 = $10 in upper nibble
    // Combined: %00011000 = $18
    ////////////////////////////////////////////////////////////
    lda #$18
    sta GRAPHICS_POINTER

    ////////////////////////////////////////////////////////////
    // Step 5: Write the custom character to the screen
    ////////////////////////////////////////////////////////////
    // Print several copies of CUSTOM_CHAR at the top of the screen
    ldx #0
!loop:
    lda #CUSTOM_CHAR    // screen code of our custom character
    sta SCREEN.SCREEN_MEMORY, x
    lda #COLOR.white
    sta SCREEN.SCREEN_CHARACTER_COLOR, x
    inx
    cpx #10
    bne !loop-

!halt:
    jmp !halt-
