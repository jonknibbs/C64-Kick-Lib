// Kick-Lib-Game: a starter game built on C64-Kick-Lib.
// Joystick in port 2 moves the player. Touch the coin to score; it then jumps elsewhere.

BasicUpstart2(start)

// sprite.asm puts a small table in memory where it is imported, so the library
// goes here, between the BASIC line and the game's own code.
*=$0810 "Library"
#import "lib/color.asm"
#import "lib/screen.asm"
#import "lib/interrupt.asm"
#import "lib/cia.asm"
#import "lib/sid.asm"
#import "lib/sprite.asm"
#import "lib/zeropage.asm"
#import "lib/macros/display.asm"
#import "lib/macros/input.asm"
#import "lib/macros/math.asm"
#import "lib/macros/sound.asm"
#import "lib/macros/sprite.asm"
#import "lib/macros/timing.asm"

////////////////////////////////////////////////////////////
// Settings
////////////////////////////////////////////////////////////

// Sprite numbers
.const PLAYER = 0
.const COIN   = 1

// X positions are kept in 2-pixel steps, so the whole screen width fits in one byte.
.const MIN_X = 12       // sprite X 24, the left edge
.const MAX_X = 160      // sprite X 320, the right edge
.const MIN_Y = 60       // just below the score row
.const MAX_Y = 229      // the bottom edge

.const SPEED_X = 1      // 2 pixels a frame
.const SPEED_Y = 2
.const REACH_X = 7      // the coin is taken when closer than this (14 pixels)...
.const REACH_Y = 14     // ...and this

.const MAX_SCORE = 99   // MacroPrintNumber shows two digits

////////////////////////////////////////////////////////////
// Variables (zero page). BASIC uses these too, so don't return to it.
////////////////////////////////////////////////////////////
.label joy     = ZERO_PAGE.PARAM_1
.label playerX = ZERO_PAGE.PARAM_2
.label playerY = ZERO_PAGE.PARAM_3
.label coinX   = ZERO_PAGE.PARAM_4
.label coinY   = ZERO_PAGE.PARAM_5
.label score   = ZERO_PAGE.PARAM_6

////////////////////////////////////////////////////////////
// Set-up
////////////////////////////////////////////////////////////
*=* "Game"
start:
    sei                 // the game doesn't need the KERNAL's interrupt

    MacroSetBorderColor(COLOR.black)
    MacroSetScreenColor(COLOR.black)
    MacroFillScreen($20, COLOR.white)

    ldx #scoreTextEnd - scoreText - 1
!loop:
    lda scoreText, x
    sta SCREEN.SCREEN_MEMORY + 1, x
    dex
    bpl !loop-

    lda #86
    sta playerX
    lda #140
    sta playerY
    lda #0
    sta score

    MacroSetSpritePointer(PLAYER, playerSprite)
    MacroSetSpriteColor(PLAYER, COLOR.lblue)
    MacroSetSpritePointer(COIN, coinSprite)
    MacroSetSpriteColor(COIN, COLOR.yellow)

    // Voice 1 is the coin sound.
    MacroSIDSetADSR(0, 0, 9, 0, 0)
    MacroSIDPulseWidth(0, $00, $08)

    // Voice 3 is only a source of random numbers: noise at full speed, kept
    // silent by bit 7 of the volume register.
    lda #$FF
    sta SID.V3_FREQ_LO
    sta SID.V3_FREQ_HI
    lda #%10000000
    sta SID.V3_CONTROL
    lda #%10001111      // voice 3 off, volume 15
    sta SID.VOLUME_FILTER

    jsr placeCoin
    jsr drawSprites
    MacroEnableSprite(PLAYER)
    MacroEnableSprite(COIN)

////////////////////////////////////////////////////////////
// Main loop, once a frame (50 a second on PAL, 60 on NTSC)
////////////////////////////////////////////////////////////
mainLoop:
    MacroWaitVBlank()
    jsr drawSprites
    MacroPrintNumber(0, 7, score)

    MacroReadJoy2()
    sta joy
moveStart:
    jsr movePlayer
    jsr checkCoin
    jmp mainLoop

////////////////////////////////////////////////////////////
// Move the player by the joystick, and keep it on the screen
////////////////////////////////////////////////////////////
movePlayer:
    lda joy
    MacroBranchIfUp(goUp)
    jmp checkDown
goUp:
    MacroSub8(playerY, SPEED_Y)

checkDown:
    lda joy
    MacroBranchIfDown(goDown)
    jmp checkLeft
goDown:
    MacroAdd8(playerY, SPEED_Y)

checkLeft:
    lda joy
    MacroBranchIfLeft(goLeft)
    jmp checkRight
goLeft:
    MacroSub8(playerX, SPEED_X)

checkRight:
    lda joy
    MacroBranchIfRight(goRight)
    jmp moved
goRight:
    MacroAdd8(playerX, SPEED_X)

moved:
    MacroClampByte(playerX, MIN_X, MAX_X)
    MacroClampByte(playerY, MIN_Y, MAX_Y)
    rts

////////////////////////////////////////////////////////////
// Take the coin if the player is touching it
////////////////////////////////////////////////////////////
checkCoin:
    // How far apart are they across?
    lda playerX
    sec
    sbc coinX
    bcs !positive+
    eor #$FF            // negative: make it positive
    adc #1              // (carry is clear here)
!positive:
    cmp #REACH_X
    bcs !missed+

    // And down?
    lda playerY
    sec
    sbc coinY
    bcs !positive+
    eor #$FF
    adc #1
!positive:
    cmp #REACH_Y
    bcs !missed+

    lda score
    cmp #MAX_SCORE
    bcs !full+
    inc score
!full:
    lda #%01000000      // gate off, so that the note starts afresh
    sta SID.V1_CONTROL
    MacroSIDPlayNote(0, $00, $40, SID_WAVE_PULSE)
    jmp placeCoin       // its rts returns for us
!missed:
    rts

////////////////////////////////////////////////////////////
// Put the coin somewhere random
////////////////////////////////////////////////////////////
placeCoin:
    lda SID.RANDOM
    and #%01111111      // 0-127
    clc
    adc #22             // 22-149, inside MIN_X to MAX_X
    sta coinX

    // The noise takes about 16 cycles to shift by one bit. Wait for a whole new
    // byte, or Y would follow X.
    ldx #40
!wait:
    dex
    bne !wait-

    lda SID.RANDOM
    and #%01111111
    clc
    adc #80             // 80-207, inside MIN_Y to MAX_Y
    sta coinY
    rts

////////////////////////////////////////////////////////////
// Copy the positions to the sprites
////////////////////////////////////////////////////////////
drawSprites:
    lda #0
    sta SPRITE_0.MSB_X

    // Doubling gives pixels. The bit that falls off the top is the sprite's 9th X bit.
    lda playerX
    asl
    sta SPRITE_0.X
    bcc !onLeft+
    MacroSetBit(SPRITE_0.MSB_X, PLAYER)
!onLeft:
    lda coinX
    asl
    sta SPRITE_1.X
    bcc !onLeft+
    MacroSetBit(SPRITE_1.MSB_X, COIN)
!onLeft:
    lda playerY
    sta SPRITE_0.Y
    lda coinY
    sta SPRITE_1.Y
    rts

////////////////////////////////////////////////////////////
// Data
////////////////////////////////////////////////////////////
scoreText:
    .text "score"
scoreTextEnd:

// Turns 21 rows of 24 characters into a sprite: '#' is a pixel, anything else is clear.
.macro SpriteFromText(rows) {
    .for (var r = 0; r < 21; r++) {
        .for (var b = 0; b < 3; b++) {
            .var bits = 0
            .for (var p = 0; p < 8; p++) {
                .eval bits = bits * 2 + (rows.get(r).charAt(b * 8 + p) == '#' ? 1 : 0)
            }
            .byte bits
        }
    }
    .byte 0             // sprites are 64 bytes apart
}

*=$2000 "Sprites"
playerSprite:
    SpriteFromText(List().add(
        "........########........",
        "......############......",
        "....################....",
        "...##################...",
        "..####################..",
        "..####################..",
        ".######..######..######.",
        ".#####....####....#####.",
        ".#####....####....#####.",
        ".######..######..######.",
        ".######################.",
        ".######################.",
        ".######################.",
        ".####.############.####.",
        "..####.##########.####..",
        "..#####..######..#####..",
        "...######......######...",
        "....################....",
        "......############......",
        "........########........",
        "........................"))

coinSprite:
    SpriteFromText(List().add(
        "........................",
        "........................",
        "........................",
        "........................",
        ".........######.........",
        ".......##########.......",
        "......####....####......",
        "......###......###......",
        ".....###...##...###.....",
        ".....###...##...###.....",
        ".....###...##...###.....",
        ".....###...##...###.....",
        ".....###...##...###.....",
        ".....###...##...###.....",
        "......###......###......",
        "......####....####......",
        ".......##########.......",
        ".........######.........",
        "........................",
        "........................",
        "........................"))
