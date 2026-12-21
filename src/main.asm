//================================================================
// Master asm file, assembling entry point.
//================================================================

architecture snes.cpu

include "global.asm"
include "functions.asm"
include "battle-gfx.asm"
include "battle-engine.asm"

//================================================================
// ROM internal header
//================================================================
seek($C0FFB0)
// game code (C3F6  ) 
db $43, $33, $46, $36, $20, $20

db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00

// game title (FF6 ESPER COMMAND    )
db $46, $46, $36, $20, $45, $53, $50, $45, $52, $20, $43, $4F, $4D, $4D, $41, $4E, $44, $20, $20, $20, $20

db $31         // ROM makeup (HiROM / FastROM)           

db $02         // ROM type (ROM / RAM)

db $0C         // ROM size (24 Mbit)

db $03         // SRAM size (8 KB)

db $01         // Country code (NTSC)

db $33         // License code (extended header present at $FFB0)

db $00         // Game version (1.0)