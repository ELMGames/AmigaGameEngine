# Macro Reference Guide: The Engine's 27 Macros

*A companion to the book's Chapter 18, which explains how the engine's macros work and takes six of them apart. This guide lists every macro in `engine/core/macros.asm`.*

Complete reference for every macro defined in [`engine/core/macros.asm`](../engine/core/macros.asm), the engine's standard library. All 27 macros used anywhere in the codebase are listed below; none are omitted. The listings are reformatted to fit the page, their comments are shortened, and some long macros are abridged where noted.

---

## 1. Register Preservation

### `PUSH` / `POP`
Save or restore a single register as a longword.

```asm
PUSH    MACRO
        move.l  \1,-(sp)
        ENDM

POP     MACRO
        move.l  (sp)+,\1
        ENDM
```

### `PUSHM` / `POPM`
Selective register-list preservation. `\1` is any MOVEM register list (e.g. `d0-d3/a0-a1`).

```asm
PUSHM   MACRO
        movem.l \1,-(sp)
        ENDM

POPM    MACRO
        movem.l (sp)+,\1
        ENDM
```

### `PUSHMOST` / `POPMOST`
Saves `d0-d7`/`a0-a4` (13 registers, 52 bytes) — every working register except the pinned `a5`/`a6`. Used by subroutines that must preserve the caller's context but don't need to touch the global base pointers.

```asm
PUSHMOST    MACRO
            movem.l d0-a4,-(sp)
            ENDM

POPMOST     MACRO
            movem.l (sp)+,d0-a4
            ENDM
```

### `PUSHALL` / `POPALL`
Saves all 15 registers, `d0-d7`/`a0-a6` (60 bytes). Used by routines that must hand every register back unchanged, such as `TitleRun` and the undo routines.

```asm
PUSHALL     MACRO
            movem.l d0-a6,-(sp)
            ENDM

POPALL      MACRO
            movem.l (sp)+,d0-a6
            ENDM
```

---

## 2. Hardware Synchronisation

### `WAITBLIT`
Spin-waits on `DMACONR` bit 6 (Blitter Busy). The initial dummy read flushes the bus write pipeline so the busy bit reads reliably.

```asm
WAITBLIT    MACRO
            tst.w   DMACONR(a6)        ; flush bus pipeline & sync Agnus
.\@         btst    #6,DMACONR(a6)     ; bit 6 = blitter busy
            bne.b   .\@
            ENDM
```

`BLITHOG` (`DMAF_BLITHOG = $0400`) is deliberately not set by this macro. It gives the Blitter every Chip RAM slot the higher-priority DMA channels (refresh, disk, audio, bitplanes, sprites, Copper) leave free, so the CPU waits for any Chip RAM access until the blit ends. Audio DMA is unaffected, since it outranks the Blitter. Without it, the Blitter gives a waiting CPU one slot in four. The engine sets it only around the Phase 1 priority blits and row streaming (the book's Section 11.6).

### `PLANE_TO_COPPER`
Writes a 32-bit address into a Copper list `BPLxPTH`/`BPLxPTL` instruction pair using the SWAP trick, avoiding a second scratch register. `\1` = data register holding the pointer (preserved; `swap` only works on data registers), `\2` = address register pointing at the Copper entry.

```asm
PLANE_TO_COPPER     MACRO
                     move.w  \1,6(\2)   ; low word
                     swap    \1
                     move.w  \1,2(\2)   ; high word
                     swap    \1         ; restore \1
                     ENDM
```

### `BLTSHIFT12`
Packs a 0..15 pixel shift amount into bits 15:12 of `BLTCON0`/`BLTCON1`. The 68000's immediate shift instructions only accept counts 1-8, so a left-12 is split into two legal steps (8 then 4) that sum to 12.

```asm
BLTSHIFT12    MACRO
              lsl.w   #8,\1
              lsl.w   #4,\1       ; \1 = shift << 12
              ENDM
```

### `RASTER_BAND`
Colours the raster bar while a section of code runs, when the profiler is on (`DebugMode = 2`). `\1` is the colour; `SetRasterLogicColor` puts the bar back afterwards (the book's Section 21.5).

```asm
RASTER_BAND        MACRO
                   cmp.w      #2,DebugMode(a5)
                   bne.s      .\@
                   move.w     #\1,COLOR00(a6)
.\@
                   ENDM
```

---

## 3. State Dispatch

### `JMPINDEX`
Computed-GOTO dispatch through a table of signed 16-bit PC-relative offsets. `\1` is a data register holding the 0-based index (destroyed — doubled in place). Because table entries are relative distances rather than absolute addresses, the whole table relocates for free.

```asm
JMPINDEX    MACRO
            add.w   \1,\1                      ; index * 2 (word entries)
            move.w  .\@jmplist(pc,\1.w),\1      ; load signed word offset
            jmp     .\@jmplist(pc,\1.w)         ; jump through offset
.\@jmplist
            ENDM
```

Usage pattern:

```asm
    move.w  ActionStatus(a5),d0
    JMPINDEX d0
.i
    dc.w    HandlerA-.i      ; index 0
    dc.w    HandlerB-.i      ; index 1
```

---

## 4. Arithmetic and Random Numbers

### `RANDOMWORD`
16-bit pseudo-random number generator: a multiply-add generator seeded from `RandomSeed(a5)`. With the 32-bit seed split into halves `hi:lo`, the new seed is `seed_lo * $9D3D + swap(seed)`, where `swap(seed)` is `lo:hi`; the result is the upper word of the new seed. Result lands in `d0.w` with the upper word cleared; `d1` is preserved.

<!-- src: engine/core/macros.asm -->
```asm
RANDOMWORD         MACRO
                   move.l     d1,-(sp)           ; preserve d1
                   move.l     RandomSeed(a5),d0  ; load current 32-bit seed
                   move.l     d0,d1
                   swap.w     d0                 ; d0 = lo:hi (halves swapped)
                   mulu.w     #$9D3D,d1          ; d1 = seed_lo * $9D3D
                   add.l      d1,d0              ; new seed = d1 + swap(seed)
                   move.l     d0,RandomSeed(a5)  ; store new seed
                   clr.w      d0                 ; clear low word
                   swap.w     d0                 ; d0.w = random value (was high word)
                   move.l     (sp)+,d1           ; restore d1
                   ENDM
```

It is not a textbook LCG, which applies one fixed multiplier and increment to the whole seed, and it is not a Galois LFSR. The engine has three of those: `VHS_LFSR_STEP` (§8), used only by the VHS rewind effect, and two written inline, for the loading screen's bar heights (the book's Chapter 24) and the Game Complete star field. The loading screen keeps its LFSR state in `RandomSeed(a5)` too, so `RANDOMWORD` starts from wherever it left off until `LevelInit` reseeds it at the start of each level.

### `LINE_OFFSET`
Converts a buffer line in `\1.w` (0..511) into its byte offset in a 4-plane interleaved screen, `\1.l = line × 160`, using `\2` as a scratch data register. It replaces `mulu.w #TILEMAP_LINE_STRIDE` in the BOB compositor: 38 cycles instead of 46 (the book's Section 34.3). The result can exceed 65,535, so the last shift is a long one, and the macro refuses to assemble if `TILEMAP_LINE_STRIDE` is not 160.

```asm
LINE_OFFSET    MACRO
               move.w  \1,\2
               add.w   \1,\1
               add.w   \1,\1
               add.w   \2,\1          ; \1.w = line * 5
               ext.l   \1              ; clears the high word
               lsl.l   #5,\1           ; \1.l = line * 160
               ENDM
```

### `ROTATE_LONG`
In-place cyclic rotation of `\2` longwords (2..7, evaluated at assembly time) at address `\1`: the first element moves to the end, everything else shifts one slot toward the front. A separate `IFEQ`-gated case is generated per count, expanding to inline MOVEM code with no loop overhead.

```asm
; \2 = 2 case shown; 3..7 follow the same shape with wider MOVEM lists
ROTATE_LONG    MACRO
               ifeq    \2-2
               movem.l (\1)+,d0/d1
               exg     d0,d1
               movem.l d0/d1,-(\1)
               endif
               ENDM
```

### `TODECIMAL`
Converts a binary value in `\1` (destroyed) into `\2`+1 packed BCD digits in `\3`, most-significant digit in the highest nibble. Used by the level counter HUD to extract digits for font rendering.

```asm
TODECIMAL    MACRO
             moveq   #\2,d7          ; digit count - 1
             moveq   #0,\3
.\@loop      divu    #10,\1          ; hi = remainder, lo = quotient
             swap    \1
             or.b    \1,\3
             clr.w   \1
             swap    \1
             ror.w   #4,\3
             dbra    d7,.\@loop
             ENDM
```

### `DECIMAL2`
Simpler two-digit variant of `TODECIMAL`: extracts the tens digit into the high byte of `\2` and the units digit into the low byte.

---

## 5. Input

### `KEYTEST`
Tests one key's state and conditionally sets a bit in `d0`. Used exclusively inside `ReadControls` to build the control byte, once per scan-code. `\1` = byte offset into `Keys[]` (with `a0` = Keys base), `\2` = bit number to set in `d0` if the key is held.

```asm
KEYTEST    MACRO
           tst.b   (\1,a0)
           beq.b   .\@notpressed
           bset    #\2,d0
.\@notpressed
           ENDM
```

---

## 6. HUD and Font Drawing

### `LVLFNT`
Composites one bitplane row of a font digit onto the level-counter working buffer inside `DrawLevelCounter`'s loop. `\1` = bitplane index (0..4); assumes `a0` = destination row, `a2` = source font row, `d5` = precomputed inverted mask.

```asm
LVLFNT    MACRO
          move.b  LEVEL_COUNT_WIDTH_BYTE*\1(a0),d2
          and.b   d5,d2                              ; clear digit area
          or.b    LEVEL_FONT_WIDTH_BYTE*\1(a2),d2     ; OR in font pixel
          move.b  d2,LEVEL_COUNT_WIDTH_BYTE*\1(a0)
          ENDM
```

---

## 7. Palette Fades

### `FADE_STEP_RED` / `FADE_STEP_GREEN` / `FADE_STEP_BLUE`
Step one 4-bit colour channel of an OCS `$0RGB` colour word one unit toward a target value. `\1` = current colour word (modified in place), `\2` = target colour word (read-only). There are three macros, one per channel, because each channel sits at a different bit position and needs its own shift and mask: `FADE_STEP_RED` shifts its nibble down with `lsr.w #8`, `FADE_STEP_GREEN` with a shift by 4, and `FADE_STEP_BLUE` needs no shift at all.

```asm
; Blue (bits 3:0) shown — simplest of the three, no shift required
FADE_STEP_BLUE    MACRO
                   move.w  \1,d2
                   and.w   #$000f,d2      ; current nibble
                   move.w  \2,d3
                   and.w   #$000f,d3      ; target nibble
                   cmp.w   d3,d2
                   beq     .\@skip
                   blt     .\@inc
                   subq.w  #1,d2
                   bra     .\@write
.\@inc             addq.w  #1,d2
.\@write           move.w  \1,d3
                   and.w   #$fff0,d3
                   or.w    d2,d3
                   move.w  d3,\1
.\@skip
                   ENDM
```

---

## 8. Audio and Visual Effects

### `PLAYSFX`
Triggers a PTPlayer sound effect while preserving caller registers. `\1` = label of the `SfxStructure` to play (e.g. `SfxCane`). Used by the `AudioPlayXxx` sound-effect wrappers in `games/duck_rescue/include/game_audio.asm`.

```asm
PLAYSFX    MACRO
           movem.l d0-d1/a0,-(sp)
           lea     \1,a0
           jsr     _mt_playfx
           movem.l (sp)+,d0-d1/a0
           ENDM
```

### `VHS_LFSR_STEP`
Steps the VHS rewind effect's 32-bit Galois LFSR (tap mask `VHS_LFSR_POLY`): shift right one bit; if the ejected bit was 1, XOR in the tap mask. `d2` holds the evolving state, updated in place. Inlined (not a `bsr`) since it expands at roughly 15 call sites across `engine/effects/vhs_rewind.asm` — palette noise, tracking-slip snow bands, and tear-line static all draw from this one state word.

```asm
VHS_LFSR_STEP    MACRO
                  lsr.l   #1,d2
                  bcc.s   .\@novhslfsr
                  eor.l   #VHS_LFSR_POLY,d2
.\@novhslfsr
                  ENDM
```

---

## 9. Undo / Snapshot System

### `UNDO_COPY_ARRAY`
Bulk-copies a fixed-size entity array as longwords. Used by Duck Rescue's snapshot hooks in `games/duck_rescue/include/game_hooks.asm` (`GameSnapshotSaveHook`, called from `TakeSnapshot`: live array → snapshot; `GameSnapshotRestoreHook`, called from `UndoMove`: snapshot → live array) in both directions of the undo snapshot across the enemy, friend, and oxygen arrays. `\1` = source base, `\2` = destination base, `\3` = per-element sizeof (e.g. `Enemy_Sizeof`), `\4` = max-count symbol (e.g. `MAX_ACTIVE_ENEMIES`). `\3*\4` must be a multiple of 4.

```asm
UNDO_COPY_ARRAY    MACRO
                    lea     \1,a1
                    lea     \2,a2
                    move.w  #(\3*\4/4)-1,d7
.\@copy             move.l  (a1)+,(a2)+
                    dbra    d7,.\@copy
                    ENDM
```

### `UNDO_CLEAN_PREV`
Used by the same snapshot-restore hook in `game_hooks.asm`. After `UndoMove` restores the enemy/friend arrays, clears each slot's `Drawn` flag and copies `X`/`Y` into `PrevX`/`PrevY` so the next redraw doesn't erase a stale pre-undo footprint. `\1` = entity base, `\2` = max-count symbol, `\3` = struct field prefix including trailing underscore (e.g. `Enemy_`). Oxygen pickups have no `Prev*` fields and are cleaned inline instead.

```asm
UNDO_CLEAN_PREV    MACRO
                    lea     \1,a1
                    move.w  #\2-1,d7
.\@loop             clr.w   \3Drawn(a1)
                    move.w  \3X(a1),\3PrevX(a1)
                    move.w  \3Y(a1),\3PrevY(a1)
                    lea     \3Sizeof(a1),a1
                    dbra    d7,.\@loop
                    ENDM
```
