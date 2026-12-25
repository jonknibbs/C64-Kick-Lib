# 6502 Addressing Modes

A short introduction to how 6502 instructions are stored, and the ways they can refer to
memory.

## Instructions

An instruction is one to three bytes long: an opcode, then the operand if it has one.

| Byte 1 | Byte 2 | Byte 3 |
|--------|--------|--------|
| Opcode | Operand low byte | Operand high byte |

The assembler lets you write a short name (a mnemonic, such as `lda`) instead of the opcode.
It also lets you write addresses the normal way round, such as `$1040`, and stores the low
byte first for you.

One mnemonic can stand for several opcodes. The assembler picks the right one from the way
the operand is written:

```asm
lda $10         // zero page: 2 bytes
lda $1040       // absolute: 3 bytes
```

## Immediate

The operand is the value itself. Note the `#`.

```asm
lda #$45        // A = $45
```

## Zero page

Addresses `$00`-`$FF` need only one byte, so these instructions are smaller and faster.

```asm
lda $09         // load from address $09
```

## Zero page indexed

```asm
ldx #$01
lda $09, x      // load from $09 + $01 = $0A
```

## Absolute

```asm
lda $4009       // load from address $4009
```

## Absolute indexed

```asm
ldx #$01
lda $4009, x    // load from $4009 + $01 = $400A
```

## Indexed indirect

X is added to the zero page address first. The two bytes found there are the address to use.

```asm
lda #$00
sta $11
lda #$40
sta $12         // $11 and $12 now hold the address $4000, low byte first
ldx #$01
lda ($10, x)    // $10 + $01 = $11, which holds $4000, so load from $4000
```

## Indirect indexed

The address is read from zero page first, then Y is added to it. This is the usual way to
step through memory, and [example 4](../src/examples/4-indirect-indexed/indirect.asm) uses it.

```asm
lda #$00
sta $11
lda #$40
sta $12         // $11 and $12 now hold the address $4000, low byte first
ldy #$01
lda ($11), y    // $11 holds $4000, so load from $4000 + $01 = $4001
```

## Indirect

Only `jmp` uses this.

```asm
jmp ($4000)     // jump to the address stored at $4000 (low byte) and $4001 (high byte)
```

## Implied

There is no operand.

```asm
inx             // add 1 to X
```
