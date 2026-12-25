// Lookup table for fast row addressing into screen memory ($0400).
// Each entry holds the lo or hi byte of the base address for that screen row.
// Usage: ldx #rowNumber / lda SCREEN_TABLE.LOW, x  (then store to ADDRESS_LOW/HIGH)

.var screenMemory=$0400
.var rows=25   // 25 rows of 40 columns

SCREEN_TABLE: {
    LOW:
    .for (var i=0;i<rows;i++){
        .byte <screenMemory + (i *40)
    }

    HIGH:
    .for (var i=0;i<rows;i++){
        .byte >screenMemory + (i *40)
    }
}
