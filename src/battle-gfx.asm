//================================================================
// constants
//================================================================
constant MENU_INPUT_SUMMON_SEL  = $16
constant MENU_INPUT_SCROLL_DOWN = $17
constant MENU_INPUT_SCROLL_UP   = $18
constant MENU_INPUT_SUMMON_OPEN = $03           // was MENU_INPUT_3 (unused)
constant MENU_INPUT_MAGIC_CLOSE = $14
constant MENU_WINDOW_MAGIC_OPEN = $0B
constant MENU_INPUT_QUEUE_SUMMN = $06           // -> WAIT, $16 (SUMMON_SELECT)
constant FIRST_ESPER_ATTACK     = $36           // spell ID of the first esper spell
constant NUM_ESPERS             = 27            // total number of espers
constant SUMMON_MAX_SCROLL      = 10            // 14 rows - 4 visible
constant SUMMON_COLOR_GRAY      = $04           // or'd into color $21 -> $25
constant CMD_SUMMON             = $19           // Summon command ID

//================================================================
// battle RAM
//================================================================
constant wMenuInput       = $7BC2               // current menu cursor state
constant wMenuWindowState = $7BF0               // current menu window state
constant wCloseMenu       = $7BCB               // close menu
constant wListInitCount   = $7BA5               // bit 7 set while window rows are drawn
constant wListInitRow     = $7BA6               // row drawn this frame during init
constant wScrollFrames    = $7BA8               // menu window scroll speed
constant wScrollLine      = $7AFD
constant wMPNeeded        = $6178
constant wCharSlot        = $62CA               // active character
constant wListTextBuf     = $5755
constant wSummonScroll    = $3ECB               // 4 bytes, per character slot, previously unused
constant wSummonCursor    = $3ECF               // 4 bytes, per slot: row * 2 + column, previously unused
constant wCurMP           = $3C08               // curent MP, +X = slot * 2 (16-bit)
constant wStatus1         = $3EE4               // current status 1, bit 5 = imp
constant wEspers          = $1A69               // available espers, 4 bytes, bit n = esper n
constant wCursorConfig    = $1D4E               // config data, bit 6 set = cursor memory

//================================================================
// battle menu command buffer / target select RAM
//================================================================
constant wMenuCmd         = $2BAF               // +Y (from GetMenuSlotPtr): command
constant wTargetAttack    = $7A85               // attack for target select (esper index for summon)
constant wTargetFlags     = $7A84               // targeting byte for target select

//================================================================
// C1 subroutines
//================================================================
constant InitListTextTfr        = $C14E07
constant DrawListText           = $C163AB
constant CloseMagicWindow       = $C156E9
constant SetListRowTfr          = $C15729       // carry set after 4th row
constant ClearListRowBuf        = $C15A17
constant LoadMenuInputQueue     = $C15A2C
constant GetCursorInput         = $C180DB
constant SetScrollLineTfr       = $C18269
constant UpdateMenuScrollArrows = $C1898F
constant ListCursorYPosTbl      = $C1828D
constant GetMenuSlotPtr         = $C16D56       // Y = (wMenuSlot & 3) * 8
constant StartTargetSelect      = $C17795       // queue target select, return state = wMenuInput

//================================================================
// cursor/menu state jump table, entry $03
//================================================================
seek($C15532)
        dw InitSummonSelect & $FFFF

//================================================================
// InitCmdSelectTbl, command $19 (Summon)
//================================================================
seek($C17D1B)
        dw InitSummonSelect & $FFFF

//================================================================
// pressing Up at top row no longer opens the esper window
// replaces JSR $829B / BCS / JMP $5A01
// keeps the cursor sound at $818C
//================================================================
seek($C18193)
        bra $C181A4

//================================================================
// menu state $03: open summon window
// old $C14E1E-$C14E59 block
// free $C14E23-$C14E59 (55 bytes)
//================================================================
seek($C14E1E)
InitSummonSelect:
        jsl SummonInitFar
        rts

//================================================================
// menu state $16: summon select
// old $C182B3-$C18307 block
// free $C182B8-$C18307 (80 bytes)
//================================================================
seek($C182B3)
SummonSelect:
        jsl SummonSelectFar
        rts

//================================================================
// free space in another bank
//================================================================
seek(FREE_C0)
SummonCodeStart:

//================================================================
// open summon window
// called every frame until the 4 rows are drawn
//================================================================
SummonInitFar:
        lda.b #MENU_INPUT_SUMMON_OPEN
        sta.w wMenuInput
        ldy.w wCharSlot
        lda.w wListInitCount
        bmi SummonInitDrawRow       // branch if already initialized

        lda.w wCursorConfig
        and.b #$40
        bne SummonInitKeepCursor    // branch if cursor memory is on
        lda.b #$00
        sta.w wSummonScroll,y
        sta.w wSummonCursor,y
SummonInitKeepCursor:
        lda.w wSummonScroll,y
        sta.w wListInitRow          // first row to draw = scroll position
        jsr UpdateSummonMP
        jsrC1(ClearListRowBuf)
        lda.b #$80
        sta.w wListInitCount

SummonInitDrawRow:
        lda.w wListInitRow
        jsr DrawSummonRow           // Y = character slot (preserved)
        jsrC1(SetListRowTfr)
        bcc SummonInitDone
        lda.b #MENU_WINDOW_MAGIC_OPEN
        sta.w wMenuWindowState
        lda.b #MENU_INPUT_QUEUE_SUMMN
        jsrC1(LoadMenuInputQueue)
SummonInitDone:
        rtl

//================================================================
// summon select
// menu state $16
//================================================================
SummonSelectFar:
        stz.w $88EF                 // hide scroll arrows
        stz.w $88E3                 // hide main cursor
        lda.w wCloseMenu
        beq +
        lda.b #MENU_INPUT_MAGIC_CLOSE
        sta.w wMenuInput
        rtl

+;      ldy.w wCharSlot
        lda.w wSummonCursor,y
        and.b #$01
        sta.b $36                   // cursor x
        lda.w wSummonCursor,y
        lsr
        sta.b $37                   // cursor y
        lda.b #$01
        sta.b $39                   // 2 columns
        jsrC1(GetCursorInput)       // $3C: 0 = none, + = scroll down, - = scroll up
        lda.b $3C
        beq SummonStoreCursor
        bmi SummonScrollUp

        lda.w wSummonScroll,y       // scroll down
        cmp.b #SUMMON_MAX_SCROLL
        beq SummonCheckButtons
        inc
        sta.w wSummonScroll,y
        inc.b $94
        jsr ScrollSummonDown
        bra SummonStoreCursor

SummonScrollUp:
        lda.w wSummonScroll,y
        beq SummonCheckButtons
        dec
        sta.w wSummonScroll,y
        inc.b $94
        jsr ScrollSummonUp

SummonStoreCursor:
        lda.b $37
        asl
        ora.b $36
        sta.w wSummonCursor,y

SummonCheckButtons:
        lda.b $04
        bpl SummonCheckB            // branch if A not pressed
        lda.w wSummonScroll,y
        asl
        clc
        adc.w wSummonCursor,y       // list index = scroll * 2 + cursor
        jsr GetEsperAt
        pha
        jsr IsSummonDisabled
        bcc SummonCast
        pla
        inc.b $95                   // error sound (empty, imp or not enough mp)
        bra SummonCheckB


// same as vanilla esper select (C1/82DF)
SummonCast:
        inc.b $96                   // confirm sound
        jsrC1(GetMenuSlotPtr)       // Y = command buffer offset
        lda.b #CMD_SUMMON
        sta.w wMenuCmd,y
        pla
        sta.w wTargetAttack         // esper index (C2 adds $36, C2/4E3C)
        jsr GetEsperSpellOfs
        lda.l SpellData,x
        sta.w wTargetFlags          // spell targeting
        jsrC1(StartTargetSelect)    // cancel returns to state $16
        rtl

SummonCheckB:
        lda.b $09
        bpl +                       // branch if B not pressed
        inc.b $96
        jsrC1(CloseMagicWindow)     // window $0C, queue CMD
        rtl

+;      jsr UpdateSummonMP
        lda.b #SUMMON_MAX_SCROLL
        sta.b $36
        acc16()
        lda.w #$2400 / SUMMON_MAX_SCROLL    // scroll arrow step = $0399
        sta.b $2E
        acc8()
        lda.w wSummonScroll,y
        jsrC1(UpdateMenuScrollArrows)

        tdc                         // clear B before TAX (X is 16-bit)
        lda.w wSummonCursor,y
        and.b #$01
        tax
        lda.l SummonCursorXTbl,x
        sta.w $88E4
        lda.w wSummonCursor,y
        lsr
        tax
        lda.l ListCursorYPosTbl,x
        sta.w $88E5
        inc.w $88E3                 // show main cursor
        rtl

//================================================================
// scroll list down/up
// A = new scroll position, Y = character slot
//================================================================
ScrollSummonDown:
        clc
        adc.b #$03
        jsr DrawSummonRow           // new bottom row
        lda.b #MENU_INPUT_SCROLL_DOWN
        sta.w wMenuInput
        jsrC1(SetScrollLineTfr)
        lda.w wScrollLine
        cmp.b #$04
        beq +
        inc
        bra ++
+;      lda.b #$00
+;      sta.w wScrollLine
        bra ScrollSummonEnd

ScrollSummonUp:
        jsr DrawSummonRow           // new top row
        lda.b #MENU_INPUT_SCROLL_UP
        sta.w wMenuInput
        jsrC1(SetScrollLineTfr)
        lda.w wScrollLine
        beq +
        dec
        bra ++
+;      lda.b #$04
+;      sta.w wScrollLine

ScrollSummonEnd:
        lda.b #$03
        sta.w wScrollFrames
        lda.b #MENU_INPUT_SUMMON_SEL
        sta.w wMenuInput + 1        // state to return to after scrolling
        rts

//================================================================
// draw one list row
// A = row index, Y = character slot (preserved)
//================================================================
DrawSummonRow:
        phy
        asl
        pha                         // left list index = row * 2
        ldx.w #$0000
-;      lda.l SummonListText,x
        sta.w wListTextBuf,x
        inx
        cpx.w #SummonListText.size
        bne -
        lda $01,s
        jsr GetEsperAt
        sta.w wListTextBuf + 5
        jsr IsSummonDisabled
        bcc +
        lda.b #SUMMON_COLOR_GRAY
        tsb.w wListTextBuf + 3      // left text color $21 -> $25
+;      pla
        inc
        jsr GetEsperAt
        sta.w wListTextBuf + 11
        jsr IsSummonDisabled
        bcc +
        lda.b #SUMMON_COLOR_GRAY
        tsb.w wListTextBuf + 9      // right text color $21 -> $25
+;      jsrC1(InitListTextTfr)
        jsrC1(DrawListText)
        ply
        rts

//================================================================
// set MP needed display for the esper under the cursor
// Y = character slot
//================================================================
UpdateSummonMP:
        lda.w wSummonScroll,y
        asl
        clc
        adc.w wSummonCursor,y       // list index = scroll * 2 + cursor
        jsr GetEsperAt
        cmp.b #$FF
        beq +
        jsr GetSummonCost
        bra ++
+;      lda.b #$00
+;      sta.w wMPNeeded
        rts

//================================================================
// get esper at list index
// A = list index (0-27)
// returns A = esper index, or $FF if not acquired
// X, Y preserved; uses $2C
//================================================================
GetEsperAt:
        cmp.b #NUM_ESPERS
        bcs GetEsperAtNone          // index 27: always empty
        phx
        pha
        acc16()
        and.w #$00FF
        lsr
        lsr
        lsr
        tax                         // X = byte offset in wEspers
        acc8()                      // B = 0 from here
        lda.w wEspers,x
        sta.b $2C
        lda $01,s
        and.b #$07
        tax                         // X = bit number (B = 0, so X high = 0)
        inx
-;      lsr.b $2C                   // last shift puts bit n in carry
        dex                         // dex/bne leave carry untouched
        bne -
        pla                         // A = list index = esper index
        plx
        bcs +                       // branch if acquired
GetEsperAtNone:
        lda.b #$FF
+;      rts

//================================================================
// get spell data offset for esper
// A = esper index
// returns X = (esper + $36) * 14
// A = 0 (B cleared); uses $2C
//================================================================
GetEsperSpellOfs:
        clc
        adc.b #FIRST_ESPER_ATTACK
        acc16()
        and.w #$00FF
        asl
        sta.b $2C
        asl
        asl
        asl
        sec
        sbc.b $2C                   // attack * 14
        tax
        tdc                         // A = 0 (clears B before TYA/TAX)
        acc8()
        rts

//================================================================
// get esper mp cost (raw spell data cost, relics ignored)
// A = esper index, Y = character slot
// returns A = $2C = mp cost, X = slot * 2
//================================================================
GetSummonCost:
        jsr GetEsperSpellOfs
        lda.l SpellData + 5,x
        sta.b $2C
        tya
        asl
        tax                         // X = slot * 2
        lda.b $2C
        rts

//================================================================
// check if esper can be summoned
// A = esper index ($FF = empty slot), Y = character slot
// carry set = disabled (empty, imp, or cost > current mp)
//================================================================
IsSummonDisabled:
        cmp.b #$FF
        beq IsSummonDisabledEnd     // cmp equal -> carry already set
        jsr GetSummonCost           // $2C = cost, X = slot * 2
        lda.w wStatus1,x
        and.b #$20
        bne SummonDisabled          // imp
        lda.w wCurMP + 1,x
        bne SummonEnabled           // mp >= 256
        lda.w wCurMP,x
        cmp.b $2C                   // carry clear if mp < cost
        bcc SummonDisabled
SummonEnabled:
        clc
        rts
SummonDisabled:
        sec
IsSummonDisabledEnd:
        rts

//================================================================
// data
//================================================================
// "{tab:3}{color:0x21}{esper:0}  {color:0x21}{esper:0}{tab:8}{0}"
// esper names at tiles 3-10 and 13-20, row ends at tile 28 like magic rows
SummonListText:
        db $05, $03, $04, $21, $1A, $FF, $FF, $FF, $04, $21, $1A, $FF, $05, $08, $00

constant SummonListText.size = 15

SummonCursorXTbl:
        db $08, $58

SummonCodeEnd:

print "C2 code end: $", hex:SummonCodeEnd, ", size: ", SummonCodeEnd - SummonCodeStart, "\n"