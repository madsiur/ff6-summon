//================================================================
// C2 subroutines
//================================================================

//================================================================
// C2: summon mp cost = spell data cost
// C2/4F08 looks up mp cost via the $3084 spell list pointer.
// Esper entries ($30BA-$30D4) are zeroed at C2/5554, so every
// esper used slot 0 of the character's spell list (the equipped
// esper, relic-modified cost). Command $19 now takes the monster
// path at C2/4F47 (raw cost from $C46AC5).
// C2 context here: M=8-bit, X=8-bit, A = command
//================================================================
constant C2_SetUseMpLore  = $C24F1A         // BEQ $4F24 after CMP #$0C
constant C2_SetUseMpRaw   = $C24F47         // A = attack: cost = $C46AC5 + attack * 14
constant wCmdAttack       = $3A7B           // attack index (esper + $36)

seek($C24F14)
        jmp SummonMPCostC2          // replaces CMP #$19 / BEQ $4F24
        nop

//================================================================
// C2 free space
//================================================================
seek(FREE_C2)
SummonCodeC2Start:
SummonMPCostC2:
        cmp.b #CMD_SUMMON
        beq +
        cmp.b #$0C                  // lore (replaced code)
        jmp C2_SetUseMpLore
+;      rep #$10                    // X 16-bit for attack * 14 (P restored by PLP)
        lda.w wCmdAttack
        jmp C2_SetUseMpRaw
SummonCodeC2End:

print "C2 code end: $", hex:SummonCodeC2End, ", size: ", SummonCodeC2End - SummonCodeC2Start, "\n"