# WinUAE Debugger Guide: Debugging the Engine Below VS Code

*A companion to the book's Chapters 20 and 21, on debugging and profiling. This guide covers WinUAE's own console debugger and its visual DMA debugger.*

VS Code handles source-level breakpoints and symbol inspection. Hardware-level bugs need WinUAE's built-in console debugger and visual profiler: a desynchronised Copper list, Blitter memory corruption, an unacknowledged interrupt, or DMA starvation.

This guide provides a complete operational guide to operating the WinUAE hardware console debugger, interpreting custom chip state, and diagnosing bus contention.

---

## 1. VS Code and WinUAE Together

To maximise developer productivity and prevent tooling collisions, divide your debugging workflow into two distinct tiers:

| Tier | Tool | Use it for |
| :--- | :--- | :--- |
| 1 | VS Code | Day-to-day game logic, physics, state machines and breakpoints |
| 2 | The WinUAE console (`Shift+F12`) | Custom chip problems: the DMA visualiser, hardware watchpoints, decoding the Copper list, the Blitter registers |

### Tier 1: In-IDE Source Debugging (VS Code)

Use VS Code for everything at the level of the source: game logic, physics, state machines, breakpoints, stepping and register and variable watches (the book's Section 4.4).

> **Environment discipline: the golden rule**  
> Always pause execution using VS Code's Pause button (or `F6`) — never press `Shift + F12` while attached to VS Code.  
> When launched from VS Code, the `amiga-assembly` extension connects to WinUAE via an active GDB protocol bridge. If you press `Shift + F12` in WinUAE, the GDB bridge intercepts the halt and VS Code shows an unhandled `ILLEGAL` instruction exception instead of the interactive console opening.
> 
> To use the WinUAE Hardware Console (`Shift + F12`), you must run WinUAE in a standalone session outside of VS Code, booting a standalone floppy ADF image generated with `exe2adf`.

---

### Tier 2: Silicon Hardware Debugging (Standalone WinUAE Console)

Use the standalone WinUAE console for timing problems you cannot trace at the 68000 source level. Typical examples are Copper list desynchronisation, screen tearing, Blitter memory clobbering, DMA bus contention, and freezes from unacknowledged interrupts.

#### Opening the Console Debugger

1. **Package a Standalone ADF:**  
   Compile your game binary, then package it into a self-booting floppy ADF using `exe2adf` (available for Linux, macOS, and Windows from [www.exe2adf.com](https://www.exe2adf.com); see the book's Section 23.3.1):
   ```bash
   exe2adf -i main -a main.adf
   ```

2. **Launch Standalone WinUAE:**  
   Open an independent WinUAE window directly on your host desktop, outside Visual Studio Code.

3. **Boot the ADF:**  
   Insert `main.adf` into virtual floppy drive `DF0:` and start the emulation.

4. **Halt and Enter Console:**  
   While the game is running, press `Shift + F12` on Windows (or `F12 + D` in FS-UAE on macOS/Linux).

Emulation halts wherever the CPU happens to be. In this engine that is usually near the start of a frame, part-way through its game logic. To stop at a known instruction instead, set a breakpoint on the frame wait at the top of `MainLoop` (*Finding the Engine in Memory*, below, shows how to work out its address) and let the game run on. The console opens again by itself when the CPU reaches it:

```text
>f c0782a
Breakpoint added.
>g
Breakpoint 0 triggered.
VPOS: 043 ($02b) HPOS: 155 ($09b) COP: $000108e8
  D0 00030008   D1 00000398   D2 0000FFFF   D3 00000190
  D4 0000C000   D5 00000001   D6 00000000   D7 0000FFFF
  A0 00C4F6FE   A1 0002ED5C   A2 0004247E   A3 00C4D4FF
  A4 00C4F306   A5 00C4CCA6   A6 00DFF000   A7 00C59A9E
USP  00C59A9E ISP  00C80000
SR=0004 T=00 S=0 M=0 X=0 N=0 Z=1 V=0 C=0 IM=0 STP=0
Prefetch 4a6d (TST) 0850 (BCHG) Chip latch 0000B5B6
00c0782a 4a6d 0850                tst.w (a5,$0850) == $00c4d4f6 [0000]
Next PC: 00c0782e
>
```

#### Reading the Break Output
* **Beam & Copper Coordinates (`VPOS`, `HPOS`, `COP`):**  
  The CRT raster position when the break occurred (vertical line 43, horizontal cycle 155, near the top of the display window), and the Copper's program counter (`$000108E8`).

* **Registers & Pinned Conventions (`D0`–`D7`, `A0`–`A7`):**  
  Notice the engine's register pinning: `A6` is pinned to `$00DFF000` (the custom chipset base) and `A5` points to `$00C4CCA6` (the global `Variables` table, here in Slow RAM).

* **CPU Status Flags (`SR`):**  
  Decodes the 68000 condition codes (`X`, `N`, `Z`, `V`, `C`), supervisor mode (`S=0`), and current interrupt priority mask (`IM=0`).

* **Disassembly & Prefetch:**  
  Reveals the instruction at the Program Counter: `tst.w (a5,$0850)`, which is `tst.w FramePending(a5)` at the top of `MainLoop` (`engine/system/engine_main.asm`), with `FramePending` at offset `$0850` in `Variables`. The CPU reached it on line 43: it finished this frame's game logic with most of the frame to spare, and now waits for the next one. The debugger resolves the effective address (`$00C4D4F6`) and shows the word there in brackets: `[0000]`, so `VBlankTick` has not yet signalled a new frame. The `Prefetch` line shows the two words already fetched: the opcode `$4A6D` and its displacement `$0850`, which the debugger also decodes as if it were an instruction (`BCHG`); ignore that second label.

> **Hexadecimal Number Notation:**  
> All memory addresses, register values, offsets, and byte parameters typed into the console debugger are interpreted in hexadecimal by default. Do not prefix values with `$` or `0x`. For instance, to inspect address `$00C4CCA6`, type `m c4cca6 4`. The one exception in this guide is the line number given to `v` (Section 3), which is decimal.

#### Finding the Engine in Memory

The addresses in this guide come from one session of the book's build on the A500 profile. AmigaOS loads a program wherever it finds free memory, so the addresses move when the build changes, and can move from one boot to the next: rebuilding the floppy image moved everything in this session down by 8 bytes. Two fixed points find everything else.

* **`Variables`:** `r` shows its base in `A5`. A field's address is `A5` plus the field's offset. `FramePending` is at offset `$0850`, so here it is at `$00C4CCA6 + $0850 = $00C4D4F6`, the address the disassembly above resolved.
* **Code:** `i` (Section 2) shows the level 3 interrupt vector, which points at `VBlankTick`. In this build `VBlankTick` is `$0E00` bytes into the code and the frame wait in `MainLoop` `$004A`, so the vector's `$00C085E0` puts the start of the code at `$00C077E0` and the frame wait at `$00C0782A`.

The offsets come from an assembler listing. Run the assembler that `tools/build.py` uses from the repository root, with the same options plus `-L`:

```bash
vasmm68k_mot -m68000 -Fhunk -ignore-mult-inc -nowarn=2047 -nowarn=2069 -o build/list.o -L build/main.lst -Lall games/duck_rescue/main.asm
```

The symbol table at the end of `build/main.lst` gives each `Variables` field as an offset (`FramePending E:00000850`, `PlayerLives E:00002A30`) and each code label as a section and an offset into it (`MainLoop 01:0000004A`, `VBlankTick 01:00000E00`).

---

## 2. The WinUAE Console Debugger

### 1. Execution Control & Breakpoints

The debugger allows single-stepping instructions, stepping over subroutines, and setting hardware execution breakpoints:

| Command | Syntax | Description | Example |
| :--- | :--- | :--- | :--- |
| Step Into | `t` | Executes exactly one 68000 instruction and halts. | `> t` |
| Step Over | `z` | Steps over `bsr`, `jsr`, or `dbra` loops without entering. | `> z` |
| Continue | `g` | Resumes full-speed emulation. | `> g` |
| Close Debugger | `x` | Closes debugger console and resumes emulation. | `> x` |
| Run to Address| `g <addr>` | Runs until the Program Counter hits the address. | `> g c0782a` |
| Set Breakpoint| `f <addr>` | Sets an execution breakpoint at a specific address. | `> f c0782a` |
| List Breakpoints| `fl` | Lists all currently active execution breakpoints. | `> fl` |
| Delete Breakpoints| `fd` | Removes all breakpoints; `f <addr>` on an existing breakpoint removes just that one. | `> fd` |
| Break on Exception | `tx` | Stops on the next exception of any kind, before the engine's `FaultTrap` runs, so you land on the faulting instruction. | `> tx` |
| Conditional Breakpoint | `fo <num> <reg> <oper> <val>` | Stops when a register meets a condition. Registers: `D0`–`D7`, `A0`–`A7`, `PC`, `USP`, `ISP`, `VBR`, `SR`. | `> fo 0 a6 != dff000` |

`fl` lists the breakpoint at the frame wait above as `0: PC == 00c0782a`. A conditional breakpoint answers a question the fault screen cannot:

* **When did a base register go wrong?** `fo 0 a6 != dff000` stops the moment any code changes `A6`, the custom chip base (the book's Section 3.1). The same check on `A5`, using the value `r` shows for it, catches a corrupted `Variables` pointer at the very instruction that corrupts it. `fl` lists the `A6` check as `0: A6 != 00dff000`. The debugger tests the condition after every instruction, so clear it with `fd` when you have finished.

> **Triggering breakpoints from source code**  
> Instead of looking up addresses in the linker map, put an `illegal` instruction (or the raw opcode `dc.w $4AFC`) in your code. When the CPU reaches it, it raises an illegal-instruction exception (vector 4). With the VS Code debugger's "All Exceptions" breakpoint enabled, execution stops at that instruction. Without it, the engine's `FaultTrap` handler (installed on vector 4 by `InstallFaultTraps`) takes the exception and shows the fault screen, with the `PC` of the instruction.

---

### 2. Examining & Formatting Memory

Inspecting memory is a developer's most frequent task. WinUAE provides flexible formatting for memory dumps:

```text
>m c4cca6 4
00C4CCA6 0000 00C1 9404 0000 0000 0000 0000 0000  ................
00C4CCB6 0000 0000 0014 000D 0104 0000 0000 0000  ................
00C4CCC6 0000 0000 0000 0000 0000 0000 0000 0000  ................
00C4CCD6 0000 0000 0000 0000 0000 0000 0000 0000  ................
>
```

This is the start of `Variables`, in the order of `engine/include/engine_variables.i`. The first word is `LevelId` (0, the first level), and the long word after it is `CurrentLevelDef`: `$00C19404`, the definition of Level 1, which the search below finds. At offsets `$14` to `$18` are `CurrentMapWidth`, `CurrentMapHeight` and `CurrentMapSize`: 20 × 13 = 260 (`$0104`) game-map cells.

#### Standard Memory Dump (`m`)
`m <address> [lines]` displays addresses in 16-bit hex words alongside ASCII text (8 words / 16 bytes per row).

#### Disassemble Code (`d`)
`d <address> [lines]` disassembles raw 68000 machine code into readable assembly mnemonics:

```text
>d c0782e 4
00c0782e 67fa                     beq.b #$fa == $00c0782a (T)
00c07830 426d 0850                clr.w (a5,$0850) == $00c4d4f6 [0000]
00c07834 3b7c 0001 0852           move.w #$0001,(a5,$0852) == $00c4d4f8 [0000]
00c0783a 0c6d 0002 087a           cmp.w #$0002,(a5,$087a) == $00c4d520 [0000]
```

This is the rest of the frame wait from the break above. `FramePending` is zero, so the `beq.b` is taken (`T`) and branches back to the `tst.w`: the CPU spins on these two instructions until `VBlankTick` sets the flag. The next two instructions run once it does. They clear `FramePending` and set `FrameBusy` (offset `$0852`), so a VBlank that arrives before the frame's work is done counts as an overrun (the book's Section 13.2). The `cmp.w` checks `DebugMode` (offset `$087A`) for the raster profiler.

#### Memory Searching (`s`)
`s "<string>"/<values> [<addr>] [<length>]` searches memory for byte sequences or strings. With no range, it searches all of Chip and Slow RAM:

```text
>s "COPPER ORCHARD"
Searching from 00000000 to 00C80000..
Scanning.. 00000000 - 00200000 (Chip memory)
Scanning.. 00c00000 - 00c80000 (Slow memory)
 00C193D4
>m c193d4
00C193D4 434F 5050 4552 204F 5243 4841 5244 0000  COPPER ORCHARD..
00C193E4 4649 5253 5420 5354 4550 5320 554E 4445  FIRST STEPS UNDE
00C193F4 5220 4120 5241 494E 424F 5720 534B 5900  R A RAINBOW SKY.
00C19404 0002 8C38 0002 A7D8 00C1 93B4 0001 2610  ...8..........&.
00C19414 0014 000D 00C1 86E0 00C1 88F0 00C1 8B00  ................
...
>
```

The search finds Level 1's title, and its subtitle follows it. At `$00C19404`, straight after them, is the level definition that `CurrentLevelDef` points to, in the layout of `LevelDef` (the book's Chapter 27). It starts with pointers to the tileset graphics and mask in Chip RAM (`$00028C38`, `$0002A7D8`), the palette (`$00C193B4`) and the music (`$00012610`), then the map size, 20 by 13 (`$0014`, `$000D`). Further on, past the rows left out above, `LevelDef_TitleStr` and `LevelDef_SubTitleStr` (offsets `$6E` and `$72`, at `$00C19472`) point back at the two strings, `$00C193D4` and `$00C193E4`.

#### Modifying Memory Directly (`W`)
Write new byte or word values directly into memory on the fly using uppercase `W` (`Wf` fills a block, and `Wc` copies a block). Here it gives Mia one life. `PlayerLives` is at `A5 + $2A30`:

```text
>m c4f6d6 1
00C4F6D6 0003 0190 0000 0000 0004 000A 0040 00A0  .............@..
>W c4f6d6 00 01
Wrote 0 (0) at 00C4F6D6.B
Wrote 1 (1) at 00C4F6D7.B
>m c4f6d6 1
00C4F6D6 0001 0190 0000 0000 0004 000A 0040 00A0  .............@..
>g
```

`W` writes bytes, so a word takes two values, high byte first. The word after the lives is `PlayerOxygen`, full at 400 (`$0190`, `OXYGEN_MAX`). When the game resumes, the HUD digit shows 1 and the heart switches to its faster one-life beat (the book's Chapter 12). Work the address out from `A5` and the listing every time: one word out, and `W` writes over a different variable.

---

### 3. Watching Variables & Setting Hardware Memory Traps (`w`)

WinUAE can also set watchpoints. A watchpoint halts execution whenever a specific memory address or range is read or written.

WinUAE's watchpoint command takes a slot number first: `w <num> <address> <length> <R/W/I/F/C> [<value>]`. Type `?` in the debugger for the full syntax on your WinUAE version.

With Mia down to one life, this watchpoint finds the code that takes it away:

```text
>w 0 c4f6d6 2 w
 0: 00C4F6D6 - 00C4F6D7 (2)  W  CPU
>g
Memwatch 0: break at 00C4F6D6.W  W  00000000 PC=00C0E674 CPUDW (000)
VPOS: 039 ($027) HPOS: 216 ($0d8) COP: $000108e8
...
00c0e674 536d 2a30                subq.w #$01,(a5,$2a30) == $00c4f6d6 [0000]
00c0e678 6e0c                     bgt.b #$0c == $00c0e686 (F)
Next PC: 00c0e67a
>d
00c0e67a 426d 2a30                clr.w (a5,$2a30) == $00c4f6d6 [0000]
00c0e67e 3b7c 0015 0520           move.w #$0015,(a5,$0520) == $00c4d1c6 [0002]
00c0e684 4e75                     rts  == $00c0e3aa
...
>w 0
Memwatch 0 removed
```

The game ran on until Mia next lost a life. The `Memwatch` line gives the value written, 0, and in `PC=00C0E674` the instruction that wrote it: `subq.w #1,PlayerLives(a5)`, the first line of `PlayerRespawn` in `games/duck_rescue/include/gameplay/player_water.asm`. The result is zero, so the `bgt.s .has_lives` after it is not taken (`F`), and `d` shows the out-of-lives path: clear the lives, change `GameStatus` (offset `$0520`) from 2, gameplay, to `$15`, `GAME_OVER_SETUP`, and return. The Game Over placard followed.

### Watchpoint Commands
* **Write Watch:** `w 0 <address> <length> w` — Breaks execution when anything writes to this address range.
* **Read Watch:** `w 1 <address> <length> r` — Breaks execution when the range is read.
* **Custom Register Traps:** `w 2 dff096 2 w` — Breaks execution when any routine writes to the `DMACON` register.
* **Value-Conditional Watchpoints:** `w 3 <address> 2 w 3` — Breaks only when the value 3 is written. On `GameStatus` (`A5 + $0520`) with the value 15, it would have caught the change to Game Over above.
* **Managing watchpoints:** `w` on its own lists them, and `w <num>` with no further arguments removes that slot.

### 4. Inspecting Custom Chip & Copper State (`c` & `o`)

WinUAE provides dedicated commands to inspect custom chip coprocessors without guessing register states:

#### Dump Custom Chipset, CIA & Disk Registers (`c`)
Typing `c` displays the active state of both CIAs, floppy drive status, DMA control, interrupts, Copper pointers, and video beam registers. The CIA and disk-drive lines come first; the custom-chip lines below follow them:

```text
>c
...
DMACON: $03e1 INTENA: $6028 ($6028) INTREQ: $0740 ($0740) VPOS: 043 ($02b) HPOS: 161 ($0a1)
INT: $0000 IPL: 0
COP1LC: $000107c4, COP2LC: $000004c0 COPPTR: $000108e8
DIWSTRT: $2c81 DIWSTOP: $04c1 DDFSTRT: $0038 DDFSTOP: $00d0
BPLCON 0: $4200 1: $0000 2: $0024 3: $0c00 4: $0011 LOF=1/1 HDIW=0 VDIW=0
>
```

* **`DMACON: $03e1`:** Master DMA (`$0200`), Bitplanes (`$0100`), Copper (`$0080`), Blitter (`$0040`), Sprites (`$0020`), and Audio channel 0 (`$0001`) are active.
* **`INTENA` / `INTREQ`:** Active interrupt masks (`$6028` enabled, `$0740` requested).
* **`COP1LC: $000107c4`:** Copper List 1 starts at `$000107C4` in Chip RAM, and the Copper program counter (`COPPTR`) is at `$000108E8`, the same address the break output showed as `COP`.
* **`DIWSTRT` / `DIWSTOP` / `DDFSTRT` / `DDFSTOP`:** Display window coordinates (`$2C81` to `$04C1`) and display data fetch timing (`$0038` to `$00D0`).
* **`BPLCON 0: $4200`:** 4 bitplanes enabled (16 colours) with colour burst on.

#### Disassemble Copper Instructions (`o`)
Typing `o <0-2|addr> [<lines>]` decodes memory as symbolic Copper instructions. `o 1` starts at `COP1LC`:

```text
>o 1
 000107c4: 01fc 0000            ;  FMODE := 0x0000
...
 000107ec: 0108 0078            ;  BPL1MOD := 0x0078
 000107f0: 010a 0078            ;  BPL2MOD := 0x0078
 000107f4: 00e0 0003            ;  BPL1PTH := 0x0003
 000107f8: 00e2 c578            ;  BPL1PTL := 0xc578
 000107fc: 00e4 0003            ;  BPL2PTH := 0x0003
 00010800: 00e6 c5a0            ;  BPL2PTL := 0xc5a0
 00010804: 00e8 0003            ;  BPL3PTH := 0x0003
 00010808: 00ea c5c8            ;  BPL3PTL := 0xc5c8
 0001080c: 00ec 0003            ;  BPL4PTH := 0x0003
 00010810: 00ee c5f0            ;  BPL4PTL := 0xc5f0
>
```

The lines left out set the display window, fetch and `BPLCON` registers (Experiment 1 in Section 4 shows them). Then come the modulos and the four bitplane pointers. The planes start 40 bytes apart, at `$0003C578`, `$0003C5A0`, `$0003C5C8` and `$0003C5F0`, and both modulos are 120 (`$0078`): the interleaved layout of the book's Chapter 10, in which one 40-byte line of each plane follows the last.

* `o 1` / `o 2` — Decodes Copper List 1 (`COP1LC`) or Copper List 2 (`COP2LC`); `o <addr> <lines>`, such as `o 107c4 8`, decodes a given number of instructions from any address.
* `od` — Toggles Copper raster beam position tracing (`VPOS`/`HPOS`).
* `ob <addr>` — Sets a hardware breakpoint on a specific Copper list instruction.
* `e` / `ex` — Dumps the entire custom register block (`$DFF000`–`$DFF1FE`), with `ea` decoding AGA colour palettes.

#### Interrupt and Trap Vectors (`i`)
Typing `i` lists the CPU's exception and interrupt vectors. Run it while the game is running to see `InstallFaultTraps` at work: the bus error, address error, illegal instruction, zero divide, privilege violation, line-A, line-F and `TRAP #0` vectors all point at the engine's `FaultVec` stubs (the book's Chapter 20). After the game quits, the same command shows that `SystemRestore` has put the original vectors back.

On the A500 profile, part of the listing reads:

```text
>i
$00000000 00:    Reset:SSP $00000000  $00000080 32:      TRAP 00 $00C07C02
$00000004 01:     EXECBASE $00C00276  $00000084 33:      TRAP 01 $00FC0838
$00000008 02:    BUS ERROR $00C07BBC  $00000088 34:      TRAP 02 $00FC083A
$0000000C 03:    ADR ERROR $00C07BC6  $0000008C 35:      TRAP 03 $00FC083C
$00000010 04:    ILLEG OPC $00C07BD0  $00000090 36:      TRAP 04 $00FC083E
$00000014 05:     DIV BY 0 $00C07BDA  $00000094 37:      TRAP 05 $00FC0840
$00000018 06:          CHK $00FC0820  $00000098 38:      TRAP 06 $00FC0842
$0000001C 07:        TRAPV $00FC0822  $0000009C 39:      TRAP 07 $00FC0844
$00000020 08:   PRIVIL VIO $00C07BE4  $000000A0 40:      TRAP 08 $00FC0846
$00000024 09:        TRACE $00FC0826  $000000A4 41:      TRAP 09 $00FC0848
...
$00000068 26:    Lvl 2 Int $00C08710
$0000006C 27:    Lvl 3 Int $00C085E0
...
$00000078 30:    Lvl 6 Int $00C12FA6
```

The line-A and line-F vectors, left out here, point at `FaultVec` stubs too. The fault vectors each point at a different stub, ten bytes apart in the game's code, which here is in Slow RAM at `$C0xxxx`. `CHK`, `TRAPV` and `TRACE` still point into Kickstart ROM at `$FCxxxx`, because the engine leaves them with AmigaOS (the book's Section 20.2). Three interrupt levels point into the game: level 2 at the engine's `KeyboardInterrupt`, level 3 at `VBlankTick`, and level 6 at ptplayer's CIA-B timer handler, `mt_TimerAInt` (`engine/audio/ptplayer/ptplayer.asm`), which plays the music.

#### Switching Layers Off (`M`)
`Ma`, `Mb` and `Ms`, each followed by a mask, turn audio channels, bitplanes or sprites on and off. The commands are case-sensitive: a lowercase `ms` does nothing.

`Ms 0` turns every sprite off, and the debugger confirms it with `Sprite mask: 00`. The mask has one bit per sprite channel: `Ms 1` (`Sprite mask: 01`) shows only `SPR0`, the lives heart and its digit, so you can pick out each sprite in turn against the channel table in the book's Chapter 12. `Ms ff` (`Sprite mask: FF`) turns all eight back on. Turning the sprites off makes the HUD disappear while Mia, the enemies and the tiles stay on screen, which shows at a glance which parts of the picture are hardware sprites and which the Blitter draws (the book's Chapter 12).

---

### 5. Modifying CPU Registers On-The-Fly (`r`)

You can inspect and alter any 68000 register without restarting emulation:

* `r` — Displays the full CPU register dump (`D0`–`D7`, `A0`–`A7`), stack pointers (`USP`, `ISP`), condition flags (`SR`), prefetch latch, and disassembles the next instruction at the Program Counter (`PC`).
* `r <register> <new_hex_value>` — Modifies any register immediately:

```text
> r d0 1           ; Sets D0 to 1
> r a0 30000       ; Redirects pointer A0 to Chip RAM buffer
> r pc c0782a      ; Overrides PC to jump to a routine
```

---

## 3. Seeing the Custom Chips' DMA

WinUAE also has a visual DMA debugger, which shows every memory bus cycle across the frame in real time.

---

### Accessing the Visual DMA Debugger

The visual DMA overlay is enabled directly from the WinUAE hardware console debugger using the `v` command:

1. **Open the Debugger:** Press `Shift + F12` during emulation to halt the 68000 and enter the console debugger prompt.
2. **Turn on the overlay (`v -3`):** Type `v -3`. A map of the whole frame's DMA activity appears over the display, with one row per scanline and one column per bus slot. `v -2` shows the same map at a smaller size.
3. **Resume Emulation:** Type `g` to carry on. The map now updates live as the game runs.
4. **Take the overlay off:** open the debugger again and type `v -1`, then `g`. The debugger replies `DMA debugger enabled, mode=1`: it keeps recording, so the listing in step 5 still works.
5. **List one line by name:** `v` followed by a line number prints that line's slots as text, with the user of each one: `RFS` for memory refresh, `COP` for the Copper, `AUD0` to `AUD3` for audio, `BPL1` to `BPL4` for the bitplanes, and so on. The line number is decimal. If DMA recording is not yet on, the first `v` turns it on instead (`DMA debugger enabled, mode=1`) and prints nothing: type `g`, break again after a frame, and repeat the command.

```text
> v -3
> g
```

The start of line 0 shows the odd and even slot split of the book's Chapter 2 directly:

```text
>v 0
Line: 00   0 HPOS 00   0:
 [00     -]   [01     -]   [02     -]   [03 1C4 3]   [04 1C6 3]   [05 002 3]   [06 004 3]   [07 006 3]
                                        RFS0   038   COP    08C   RFS1   1FE   COP    08C   RFS2   1FE
                                                *B    C    FFFF           *F         01FC
                                          0002D980     00010FB4     0002D982     000107C4     0002D984

                                         1C0   06C    0DA   087    1C1   06C    0E2   083    1C2   06C
...
```

Refresh takes slots 3, 5 and 7 here, and slot 9 in the next block of the listing, and the Copper the even slots between them. In slot 6 it fetches the first instruction of Copper List 1, `01FC` at `$000107C4`, and in slot 8 it carries it out: `FMODE := 0`, the first line of the `o 1` listing in Section 2. Further along the line, the audio channels take odd slots of their own (`AUD0` in slot `$11`, `AUD2` and `AUD3` in `$15` and `$17`).

Line 100 shows the Copper and the bitplanes. `v 100` lists line `$64`, and its header reads `Line: 64 100`. In the left border, in slots `$0A` to `$10`, the Copper writes `COLOR00 := $0327`, this line's sky colour (the book's Chapter 9), then fetches a `WAIT` for line `$65` (`6507 FFFE`) and stops on it (`COPW`). The bitplane fetches start at slot `$3B` (`BPL4`, then `BPL2` in `$3D`) and from there use only odd slots, `BPL3`, `BPL1`, `BPL4` and `BPL2` in every eight, so every even slot stays free for the CPU, the Copper and the Blitter.

These commands and replies are from the WinUAE version used for this book. If yours behaves differently, type `h` in the debugger for its own list of commands.

---

### The Cycle-Exact Requirement
To reproduce real DMA timing, bus arbitration, and slot allocation, the emulator must run in cycle-exact mode. Ensure your WinUAE configuration has cycle-exact mode enabled in `.vscode/launch.json`:

* **Chipset:** Cycle-exact (Full OCS/ECS/AGA hardware emulation).
* **CPU:** 68000 cycle-exact memory and bus cycle synchronisation.

Without cycle-exact mode enabled, the emulator approximates memory timings, making it hard to diagnose microsecond race conditions or cycle-stealing bottlenecks.

---

### Analysing Real-Time Bus Cycles

The DMA visualiser reveals the inner workings of Agnus by colour-coding each $280\text{ ns}$ memory bus slot (one colour clock cycle) across every scanline as it executes:

| Colour | DMA channel |
| :--- | :--- |
| Grey | Memory refresh (4 slots a line) |
| Red | Audio, channels 0 to 3 |
| Yellow | Copper instruction fetches |
| Blue | Bitplanes |
| Magenta | Sprites, channels 0 to 7 |
| Teal | Blitter |
| White | Disk |
| Brown / lilac | CPU instruction fetches / CPU data |
| Dark grey | Idle slots |

These are the default colours in WinUAE's `debug.cpp`, so check them against your version. Blitter line mode shows in green and fill mode in a lighter blue, though this engine uses neither.

![WinUAE's DMA overlay (`v -3`) over *Duck Rescue* on the A500 profile, with one row per scanline and one column per bus slot.](images/guides/WinUAE_DMA_v3.png){width=85%}

Reading the overlay against the key:

* **Blue block:** the bitplane fetches for the four planes, across the whole display window.
* **Yellow stripe at the left of each line:** the Copper rewriting `COLOR00` for the sky on every line (the book's Chapter 9). The yellow dots along the top are the Copper list starting each frame.
* **Red dots:** Paula fetching audio samples for the music.
* **Grey at the far left:** memory refresh, at the start of every line.
* **Magenta near the top:** sprite DMA for the HUD at the top of the screen.
* **Dark grey:** free slots.

The Blitter's teal and the CPU's colours are not visible in this capture. The map is one frame shrunk to fit, so short bursts of activity can be hard to see. To see exactly which chip used each slot, list a single line by name with `v` and its line number (step 5 above).

Each PAL scanline is strictly partitioned into 227 memory bus cycles ($64.0\ \mu\text{s}$ total at $282\text{ ns}$ per slot). Odd-numbered slots are reserved for fixed custom chip DMA (DRAM refresh, disk, audio, sprites, and bitplanes 1–4). The 68000 CPU, Copper, and Blitter share the even slots. (On NTSC machines, scanlines average 227.5 cycles).

### What to Use It For
* **Blitter Beam-Racing Verification:**  
  When single-buffering (the book's Chapters 13 and 21), inspect the position of the teal Blitter blocks relative to the raster scanout. Teal blocks must always finish erasing and drawing actors *ahead of* the beam, on lines it has not reached yet, so no character is shown half-drawn.

* **Audio Starvation & Blitter Nasty Traps:**  
  If the screen displays unbroken solid teal bands across every free slot, the Blitter has seized bus priority (`BLTPRI` set in `DMACON`) and the CPU is locked out of Chip RAM until the blit ends. Audio DMA keeps its own fixed slots, so the red audio blocks still appear and Paula does not miss samples.

* **Bitplane Contention & CPU Stalls:**  
  In 4-bitplane low-resolution modes, Agnus fetches bitplanes only in odd slots, leaving the even slots free for the CPU (brown or lilac when it uses them, dark grey when idle). With 5 or 6 bitplanes, the visualiser shows blue bitplane fetches moving into the even slots, which is why CPU code runs 25% to 50% slower on those lines.

* **Copper Gradient Alignment:**  
  Verify that yellow Copper instruction blocks occur cleanly during horizontal blanking (`HBLANK`) on the left border before the blue bitplane DMA kicks in at `DDFSTRT`.

---

## 4. Two Debugger Experiments

To turn theoretical emulator concepts into muscle memory, launch WinUAE and run these two hands-on experiments directly from the hardware console debugger. Your addresses will differ from the ones shown; *Finding the Engine in Memory* (Section 1) shows how to work out yours.

### Experiment 1: Peeking Inside the Active Copper List (`c` & `o`)
1. While the game is running, press `Shift + F12` to freeze emulation and open the console debugger.
2. Type `c` and press Enter to inspect the custom registers. Note the Copper address:
   `COP1LC: $000107c4` identifies where Copper List 1 resides in Chip RAM.
3. Type `o 107c4 8` (or `o 1` for the whole list) and press Enter:
   ```text
   >o 107c4 8
    000107c4: 01fc 0000            ;  FMODE := 0x0000
    000107c8: 0106 0c00            ;  BPLCON3 := 0x0c00
    000107cc: 010c 0011            ;  BPLCON4 := 0x0011
    000107d0: 008e 2c81            ;  DIWSTRT := 0x2c81
    000107d4: 0090 04c1            ;  DIWSTOP := 0x04c1
    000107d8: 0092 0038            ;  DDFSTRT := 0x0038
    000107dc: 0094 00d0            ;  DDFSTOP := 0x00d0
    000107e0: 0100 4200            ;  BPLCON0 := 0x4200
   >
   ```
   You are viewing the actual display list instructions that Agnus executes in lockstep with the electron beam.
4. Type `x` (or `g`) to resume emulation.

### Experiment 2: Verifying Register Discipline (`r`, `t` & `m`)
1. Press `Shift + F12` during gameplay.
2. Set a breakpoint on the frame wait and resume: `f c0782a`, then `g`. When it triggers, type `fd` to remove it, then `r` to inspect the 68000 execution state. You get the dump shown at the start of this guide (Section 1).
   Notice the engine's strict register discipline: `A6` is pinned to `$00DFF000` (the Amiga custom chip register base) and `A5` points to `$00C4CCA6` (the global `Variables` table, here in Slow RAM).
3. Type `t` (Trace/Step) to execute the next instruction. The `tst.w` has run, and the `PC` has moved on to the `beq.b` at `$00C0782E` that loops back to it.
4. Type `m c4cca6 4` to dump the `Variables` block that `A5` points to (Section 2 reads the dump), then `x` (or `g`) to resume 50 FPS gameplay.
