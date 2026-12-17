//=======================================
// printPC
// print a hirom offset
//=======================================
macro printPC(variable pc) {
    if pc < 0x400000 {
        evaluate pc({pc} + 0xC00000)    
    }
    putchar('$')
    evaluate number((pc & 0xF00000) >> 20)
    getChar({number})
    evaluate number((pc & 0x0F0000) >> 16)
    getChar({number})
    evaluate number((pc & 0x00F000) >> 12)
    getChar({number})
    evaluate number((pc & 0x000F00) >> 8)
    getChar({number})
    evaluate number((pc & 0x0000F0) >> 4)
    getChar({number})
    evaluate number(pc & 0x00000F)
    getChar({number})
}

//=======================================
// printNum
// print an amount of bytes
//=======================================
macro printNum(variable num) {
    putchar('$')
    evaluate number((num & 0x0F00) >> 8)
    getChar({number})
    evaluate number((num & 0x00F0) >> 4)
    getChar({number})
    evaluate number(num & 0x000F)
    getChar({number})
}

//=======================================
// getChar
// print a number char from a number
//=======================================
macro getChar(evaluate number) {
    if {number} == 0 {
        putchar('0')
    } else if {number} == 1 {
        putchar('1')
    } else if {number} == 2 {
        putchar('2')
    } else if {number} == 3 {
        putchar('3')
    } else if {number} == 4 {
        putchar('4')
    } else if {number} == 5 {
        putchar('5')
    } else if {number} == 6 {
        putchar('6')
    } else if {number} == 7 {
        putchar('7')
    } else if {number} == 8 {
        putchar('8')
    } else if {number} == 9 {
        putchar('9')
    } else if {number} == 10 {
        putchar('A')
    } else if {number} == 11 {
        putchar('B')
    } else if {number} == 12 {
        putchar('C')
    } else if {number} == 13 {
        putchar('D')
    } else if {number} == 14 {
        putchar('E')
    } else if {number} == 15 {
        putchar('F')
    }
}

//=======================================
// seek
// set an offset as assembling base
//=======================================
macro seek(variable offset) {
  origin (offset & $3FFFFF)
  base offset
}

//=======================================
// acc8
// set accumulator to 8-bit
//=======================================
macro acc8() {
	sep #$20
}

//=======================================
// ind8
// set indexes to 8-bit
//=======================================
macro ind8() {
	sep #$10
}

//=======================================
// accind8
// set accumulator to 8-bit
// set indexes to 8-bit
//=======================================
macro accind8() {
	sep #$30
}

//=======================================
// acc16
// set accumulator to 16-bit
//=======================================
macro acc16() {
	rep #$20
}

//=======================================
// ind16
// set indexes to 16-bit
//=======================================
macro ind16() {
	rep #$10
}

//=======================================
// accind16
// set accumulator to 16-bit
// set indexes to 16-bit
//=======================================
macro accind16() {
	rep #$30
}