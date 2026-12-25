// sprite.asm — Sprite management macros
// Requires: sprite.asm (lib)
//
// Sprite register addresses are derived arithmetically from the sprite number:
//   X register : $D000 + sprite*2
//   Y register : $D001 + sprite*2
//   Pointer    : $07F8 + sprite
//   Color      : $D027 + sprite
// These are computed at assemble time from the sprite parameter.

#importonce

////////////////////////////////////////////////////////////
// MacroSetSpritePos(sprite, x, y)
// Set sprite X and Y position registers from compile-time constants.
// For X values > 255 use MacroSpriteXFull instead.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetSpritePos(sprite, x, y) {
    lda #x
    sta $D000 + sprite*2    // SPRITE_N.X
    lda #y
    sta $D001 + sprite*2    // SPRITE_N.Y
}

////////////////////////////////////////////////////////////
// MacroSetSpritePointer(sprite, dataAddr)
// Set the sprite data pointer by computing dataAddr/64 at assemble time.
// dataAddr must be 64-byte aligned within the current VIC bank.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetSpritePointer(sprite, dataAddr) {
    lda #dataAddr / 64
    sta $07F8 + sprite
}

////////////////////////////////////////////////////////////
// MacroSetSpriteColor(sprite, color)
// Set the per-sprite foreground colour register ($D027+sprite).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSetSpriteColor(sprite, color) {
    lda #color
    sta $D027 + sprite
}

////////////////////////////////////////////////////////////
// MacroSpriteDoubleSize(sprite)
// Double the sprite in both X and Y axes.
// ORs the sprite's bit into SPRITE_DOUBLE_X ($D01D) and SPRITE_DOUBLE_Y ($D017).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteDoubleSize(sprite) {
    lda SPRITE_DOUBLE_X
    ora #(1 << sprite)
    sta SPRITE_DOUBLE_X
    lda SPRITE_DOUBLE_Y
    ora #(1 << sprite)
    sta SPRITE_DOUBLE_Y
}

////////////////////////////////////////////////////////////
// MacroSpriteSingleSize(sprite)
// Restore sprite to normal (1×) size in both axes.
// Clears the sprite's bit in SPRITE_DOUBLE_X and SPRITE_DOUBLE_Y.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteSingleSize(sprite) {
    lda SPRITE_DOUBLE_X
    and #(~(1 << sprite)) & $FF
    sta SPRITE_DOUBLE_X
    lda SPRITE_DOUBLE_Y
    and #(~(1 << sprite)) & $FF
    sta SPRITE_DOUBLE_Y
}

////////////////////////////////////////////////////////////
// MacroSpriteToFront(sprite)
// Draw sprite in front of background graphics.
// Clears the sprite's bit in SPRITE_BG_PRIORITY ($D01B).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteToFront(sprite) {
    lda SPRITE_BG_PRIORITY
    and #(~(1 << sprite)) & $FF
    sta SPRITE_BG_PRIORITY
}

////////////////////////////////////////////////////////////
// MacroSpriteBehindBG(sprite)
// Draw sprite behind (underneath) background character pixels.
// Sets the sprite's bit in SPRITE_BG_PRIORITY ($D01B).
// Useful for depth illusions (sprite appears to go behind walls/scenery).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteBehindBG(sprite) {
    lda SPRITE_BG_PRIORITY
    ora #(1 << sprite)
    sta SPRITE_BG_PRIORITY
}

////////////////////////////////////////////////////////////
// MacroSpriteMulticolor(sprite)
// Switch the sprite to multicolour mode (4 colours, half horizontal res).
// Sets the sprite's bit in SPRITE_HIRES ($D01C).
// The two shared multicolour registers are $D025 (colour 1) and $D026 (colour 2).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteMulticolor(sprite) {
    lda SPRITE_HIRES
    ora #(1 << sprite)
    sta SPRITE_HIRES
}

////////////////////////////////////////////////////////////
// MacroSpriteHiRes(sprite)
// Switch the sprite back to high-res (single colour) mode.
// Clears the sprite's bit in SPRITE_HIRES ($D01C).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteHiRes(sprite) {
    lda SPRITE_HIRES
    and #(~(1 << sprite)) & $FF
    sta SPRITE_HIRES
}

////////////////////////////////////////////////////////////
// MacroMoveOffScreen(sprite)
// Hide a sprite by moving it below the visible area (Y = $FF = 255).
// Does NOT disable the sprite in SPRITE_ENABLE — the enable bit is preserved.
// Cheaper than enable/disable when the sprite needs to reappear soon.
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroMoveOffScreen(sprite) {
    lda #$FF
    sta $D001 + sprite*2    // SPRITE_N.Y = 255 (below visible area)
}

////////////////////////////////////////////////////////////
// MacroSpriteXFull(sprite, xPos)
// Set a full 9-bit X position (0–511) for a sprite.
// Writes the low 8 bits to SPRITE_N.X ($D000+sprite*2).
// Sets or clears bit 'sprite' in the MSB register ($D010) for the 9th bit.
// Use this instead of MacroSetSpritePos when X > 255 (right half of screen).
// Clobbers: A
////////////////////////////////////////////////////////////
.macro MacroSpriteXFull(sprite, xPos) {
    lda #xPos & $FF
    sta $D000 + sprite*2    // low byte of X
    .if (xPos > 255) {
        lda $D010
        ora #(1 << sprite)  // set MSB bit for this sprite
        sta $D010
    } else {
        lda $D010
        and #(~(1 << sprite)) & $FF  // clear MSB bit
        sta $D010
    }
}
