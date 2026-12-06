;==============================================================================
; DUCK RESCUE
; instructions_text.asm  -  Gameplay page of the instructions screen
;==============================================================================
;
; engine/screens/instructions.asm draws page 3 from these tables: four
; section headings and ten body lines, null-terminated, in display order
; (contract binding, see engine/ENGINE_CONTRACT.md section 10).
;
; Destroys: none (preserves all registers)
;==============================================================================

GameInstructionsHeadings:
    dc.l    InstrGameplayHeading1
    dc.l    InstrGameplayHeading2
    dc.l    InstrGameplayHeading3
    dc.l    InstrGameplayHeading4

GameInstructionsText:
    dc.l    InstrGameplayLine1
    dc.l    InstrGameplayLine2
    dc.l    InstrGameplayLine3
    dc.l    InstrGameplayLine4
    dc.l    InstrGameplayLine5
    dc.l    InstrGameplayLine6
    dc.l    InstrGameplayLine7
    dc.l    InstrGameplayLine8
    dc.l    InstrGameplayLine9
    dc.l    InstrGameplayLine10

InstrGameplayLine1  dc.b    "JOY / CURSORS : RUN, CLIMB & TURN",0
InstrGameplayLine2  dc.b    "FIRE / SPACE  : CANE STUN & LEVERS",0
InstrGameplayLine3  dc.b    "HOLD FIRE + AWAY: HOOK & PULL CRATE",0
InstrGameplayLine4  dc.b    "F9 OR HOLD FIRE : VHS TIME REWIND",0
InstrGameplayLine5  dc.b    "UNLIMITED REWINDS TO FIX MISTAKES",0
InstrGameplayLine6  dc.b    "PLATES & LEVERS EXTEND BRIDGES",0
InstrGameplayLine7  dc.b    "PUSH OR PULL CRATES INTO SPIKE PITS",0
InstrGameplayLine8  dc.b    "RESCUE ALL DUCKLINGS TO CLEAR LEVEL",0
InstrGameplayLine9  dc.b    "P: PAUSE  F8: RESTART  ESC: TITLE",0
InstrGameplayLine10 dc.b    "10 LEVELS - CLASSIC 6 + 4 NEW STAGES",0
InstrGameplayHeading1  dc.b    "CONTROLS & MOVEMENT:",0
InstrGameplayHeading2  dc.b    "REWIND / UNDO (VHS EFFECT):",0
InstrGameplayHeading3  dc.b    "INTERACTION & HAZARDS:",0
InstrGameplayHeading4  dc.b    "OBJECTIVE & GAME KEYS:",0
    even
