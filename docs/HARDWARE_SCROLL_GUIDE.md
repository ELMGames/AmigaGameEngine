# Hardware Scroll Guide: How Meadow Run Scrolls Sideways with BPLCON1

*Meadow Run* scrolls a level 2,048 pixels wide past a 320-pixel window, one pixel at a time, in both directions, at 50 frames a second. No pixels are moved to do it. The CPU changes five values each frame, the Copper loads them into the custom chips just above the display window, and the hardware does the rest.

This guide shows how, step by step, with pictures drawn from the game's real data: the exported Level 1, its tile sheet and palette, and the formulas in the code. Every number in it can be checked in the source:

* `engine/graphics/hscroll.asm`: `HsInit`, `HsSetCamera` and the column drawing.
* `engine/include/hscroll_variables.i`: the `HS_*` constants.
* `games/meadow_run/main.asm`: the Copper list.
* `games/meadow_run/include/gameplay/player.asm`: `CameraFollow`.

The hardware side follows the *Amiga Hardware Reference Manual*'s playfield chapter (display window, data fetch, `BPLCON1` and modulos). The book covers the same ground more briefly in Sections 10.1 and 36.2. The figures are made by `docs/tools/make_hscroll_figures.py`, so they can be regenerated if the level or the code changes.

## 1. The Numbers at a Glance

| Quantity | Value | Where it comes from |
|---|---|---|
| Display window | 320 × 216 pixels | `DIWSTRT` = `$2C81`, `DIWSTOP` = `$04C1` |
| One word | 16 lo-res pixels of one bitplane | The bus moves 16 bits at a time |
| Window width in words | 320 ÷ 16 = **20 words** = 40 bytes per plane | |
| Words fetched per plane per line | **21** = 42 bytes = 336 pixels | `DDFSTRT` = `$30`, `DDFSTOP` = `$D0` |
| Words per plane-row in memory | **23** = 46 bytes | `HS_ROW_BYTES` |
| One scanline in memory | 4 planes × 46 = **184 bytes** | `HS_LINE_STRIDE` |
| Bitplane modulo | 184 − 42 = **142 bytes** | `HS_MODULO`, in `BPL1MOD` and `BPL2MOD` |
| Fine scroll | 0 to 15 pixels | `BPLCON1` |
| Level size | 128 × 14 tiles = 2,048 × 224 pixels | `Level_01.tmx` |
| Largest camera X | 2,048 − 320 = **1,728** | `HsMaxCameraX` |
| One screen buffer | 224 × 184 + 2 × 128 + 16 = **41,488 bytes** | `HS_BUF_SIZE` |

The rest of the guide explains where each of these comes from.

## 2. The Level and the Camera

![The whole of Level 1, rendered from its exported maps and the real tile sheet. The window is a camera that slides along it.](images/hscroll/level_overview.png){width=100%}

The camera is a single number, `HsCameraX`: the world pixel at the left edge of the window. `CameraFollow` keeps Mia near the middle of the view, and `HsSetCamera` clamps the camera to the level:

```asm
CameraFollow:
    move.w     PlrX(a5),d0
    sub.w      #HS_VIEW_WIDTH/2-8,d0
    bra        HsSetCamera
```

```asm
    move.w      #HS_MAP_COLS*16-HS_VIEW_WIDTH,HsMaxCameraX(a5)   ; in HsInit: 2048 - 320 = 1728
```

So the camera runs from 0 to 1,728. Everything that follows turns that one number into register values.

## 3. Pixels Live in Words

![One screen at CameraX = 0. The 320 pixels across are 20 words of 16 pixels.](images/hscroll/screen_words.png){width=80%}

The screen has four bitplanes. In each plane, one bit per pixel says whether that plane is set, and the four bits together make the pixel's colour index (0 to 15). The chips read and write memory a 16-bit word at a time, so in each plane a line of 320 pixels is 20 words, or 40 bytes.

![One real word of the picture: 16 pixels of a grass tile and the four plane words that make them.](images/hscroll/one_word.png){width=100%}

The bitplane pointers can only move in whole words: 2 bytes, 16 pixels. Pointing the display 2 bytes further on moves the picture 16 pixels, never 1. That is why scrolling needs two mechanisms: the pointers for steps of 16 pixels, and `BPLCON1` for the 0 to 15 pixels in between.

## 4. The Hardware: Coarse and Fine Scroll

**Coarse scroll (16-pixel steps).** Agnus fetches each line's bitplane data from wherever the pointers `BPL1PT` to `BPL4PT` point. Add 2 bytes to every pointer and the whole picture moves 16 pixels left. The Copper writes the pointers, so a coarse step costs eight Copper `MOVE`s and no copying.

**Fine scroll (0 to 15 pixels).** Denise turns the fetched words into pixels. Each word Agnus fetches lands in one of Denise's data registers (`BPL1DAT` to `BPL4DAT`), and when the word for plane 1 (the Hardware Reference Manual counts from 1) arrives, all four are loaded into shift registers that output one bit per pixel. `BPLCON1` delays that load by 0 to 15 lo-res pixels, so the line comes out that many pixels further *right*. Only the timing inside Denise changes, so the fine scroll costs no bus time at all.

![BPLCON1 holds two delays. A single playfield sets both to the same value.](images/hscroll/bplcon1.png){width=100%}

The two delays exist for dual playfield, where the odd and even planes form two layers that scroll independently. In this book planes are numbered from 0, so the "odd" planes, fetched through `BPL1PT` and `BPL3PT`, are planes 0 and 2. *Meadow Run* has one playfield, so it writes the same delay into both fields.

The delay can only push the picture *right*. As the camera moves right, the scenery must move left, so the delay must *fall* as `CameraX` rises:

$$\text{delay} = (-\text{CameraX}) \;\&\; 15 \qquad \text{BPLCON1} = \text{delay} \;|\; (\text{delay} \ll 4)$$

## 5. Fetching One Word Early

A delay of *d* pushes the picture *d* pixels right, which opens a gap of *d* pixels at the left edge of the window. Something has to fill it. The Hardware Reference Manual's answer is to fetch one extra word *before* the window opens: its pixels sit just off the left edge, and the delay slides them into view.

The standard lo-res fetch for a 320-pixel window starts at `DDFSTRT` = `$38` and stops at `DDFSTOP` = `$D0`. In lo-res a word is fetched every 8 colour clocks, so the number of words is

$$\frac{\text{DDFSTOP} - \text{DDFSTRT}}{8} + 1$$

which is 20 words from `$38`. A scrolling display starts one word earlier, at `$30`, which gives 21 words: 336 pixels, 42 bytes per plane. *Meadow Run*'s Copper list sets this up once:

```asm
    dc.w       DIWSTRT,WINDOW_START    ; 320 x 216 window (patched for NTSC)
    dc.w       DIWSTOP,WINDOW_STOP
    dc.w       DDFSTRT,HS_FETCH_START  ; $30: one extra word for BPLCON1
    dc.w       DDFSTOP,FETCH_STOP      ; $d0
    dc.w       BPLCON0,$4200           ; 4 bitplanes, colour on
    dc.w       BPLCON2,$0024           ; sprites in front
    dc.w       BPL1MOD,HS_MODULO       ; 184 - 42 = 142
    dc.w       BPL2MOD,HS_MODULO
```

![21 words are fetched; the window shows 320 pixels of them. At delay 0, the first fetched word sits entirely left of the window.](images/hscroll/fetch_window.png){width=100%}

With a delay of 0, the extra word lies wholly off the left edge. With a delay of 15, 15 of its pixels are in view, and only one pixel of the last word is.

*Breaks as:* forget to move `DDFSTRT` to `$30` and the first *d* pixels of every line show the background colour whenever the delay is not 0, a dark stripe at the left edge that grows and shrinks as the game scrolls.

## 6. The Fine Scroll, Step by Step

Which word is fetched first, and what delay goes with it, both come from `CameraX`. `HsSetCamera` works them out like this:

$$\text{first word} = \left\lfloor \frac{\text{CameraX} + 15}{16} \right\rfloor - 1 \qquad \text{delay} = (-\text{CameraX}) \;\&\; 15$$

Check that this shows the right pixels. With the fetch one word early, fetched pixel 16 lines up with the left edge of the window at delay 0, so screen pixel *x* shows fetched pixel 16 − delay + *x*. Fetched pixel 0 is world pixel 16 × first word, so screen pixel *x* shows world pixel

$$16 \times \text{first word} + 16 - \text{delay} + x$$

Write CameraX as 16*q* + *r*. If *r* = 0, the first word is *q* − 1 and the delay 0, which gives 16*q* + *x*. If *r* is 1 to 15, the first word is *q* and the delay 16 − *r*, which gives 16*q* + *r* + *x*. Either way, the left edge of the window shows world pixel CameraX, exactly.

While the camera moves from 17 to 32 the first word stays at 1, so the pointers do not change. Only the delay counts down:

![Six camera positions with the same bitplane pointers. The fetched picture (orange word ticks) is pushed right by the delay; the window (blue) stays put.](images/hscroll/fine_delay.png){width=95%}

## 7. The 16-Pixel Jump: When the Pointers Move

When the delay would go below 0, the pointers move on one word instead and the delay goes back to 15. The picture still moves exactly one pixel: 16 pixels left from the pointers, 15 pixels right from the delay.

![Scrolling right from CameraX 30 to 34. Orange lines are world word boundaries as seen through the window: they move one pixel left every step, including across the pointer move between 32 and 33.](images/hscroll/coarse_step_right.png){width=85%}

Scrolling left is the same in reverse. The delay *rises* by one each step, and when it would reach 16 the pointers move back one word and the delay goes to 0:

![Scrolling left from CameraX 34 to 30. Between 33 and 32 the pointers move back 2 bytes and the delay drops from 15 to 0.](images/hscroll/coarse_step_left.png){width=85%}

The values for a run of camera positions, including the two ends of the level. The pointer column is plane 0's offset from the start of the line, 2 × (first word + 2) bytes (Section 9 explains the +2):

| CameraX | First word | Delay | `BPLCON1` | Plane 0 pointer, bytes into the line |
|---:|---:|---:|---:|---:|
| 0 | −1 | 0 | `$0000` | 2 |
| 1 | 0 | 15 | `$00FF` | 4 |
| 2 | 0 | 14 | `$00EE` | 4 |
| 8 | 0 | 8 | `$0088` | 4 |
| 15 | 0 | 1 | `$0011` | 4 |
| 16 | 0 | 0 | `$0000` | 4 |
| 17 | 1 | 15 | `$00FF` | 6 |
| 32 | 1 | 0 | `$0000` | 6 |
| 33 | 2 | 15 | `$00FF` | 8 |
| 1,727 | 107 | 1 | `$0011` | 218 |
| 1,728 | 107 | 0 | `$0000` | 218 |

Reading the table down is scrolling right; reading it up is scrolling left. Each row is one pixel from its neighbours, whether or not the pointers moved.

This is the routine that does it, `HsSetCamera` in `engine/graphics/hscroll.asm`, after it has clamped the camera:

```asm
    ; Fine scroll: delay = (-CameraX) & 15, in both nibbles (odd and even planes)
    move.w      d0,d1
    neg.w       d1
    and.w       #15,d1
    move.w      d1,d2
    lsl.w       #4,d2
    or.w        d2,d1
    move.w      d1,HsCopperScroll+2

    ; Coarse scroll: the first fetched word is world word ((CameraX + 15) >> 4) - 1
    add.w       #15,d0
    lsr.w       #4,d0
    subq.w      #1,d0
    move.w      d0,HsFirstWord(a5)

    ; Bitplane pointers: HsDisplayBuf + 2 * (first word + 2), planes 46 bytes apart
    addq.w      #2,d0
    add.w       d0,d0
    ext.l       d0
    add.l       #HsDisplayBuf,d0
    lea         HsCopperPlanes,a0
    move.l      #HS_ROW_BYTES,d1
    moveq       #HS_PLANES,d7
    bsr         CopperSetPtrs
```

It writes the results into the Copper list, not into the registers. Section 11 explains why.

## 8. Why the Picture Never Tears When It Steps

The pointers and the delay are two halves of one position. If the pointers moved on a word but the delay stayed at 0 for a frame, the picture would jump 16 pixels for that frame, then jump back. That is why both are loaded by the Copper together, in one block of `MOVE`s (Section 11), and why `HsSetCamera` patches both before that block runs.

## 9. The Buffer: 23 Words per Plane-Row

The obvious buffer is as wide as the level: 2,048 pixels ÷ 8 × 224 lines × 4 planes = 229,376 bytes. The game needs two buffers (Section 12), so that is 458,752 bytes, nearly all of an A500's 512 KB of Chip RAM.

`hscroll.asm` uses a buffer that is barely wider than the screen. Each scanline holds the four planes interleaved, and each plane-row is 23 words, not the 21 the display fetches:

![One scanline of the buffer at CameraX = 0. Each pointer fetches 21 of its plane-row's 23 words, then the modulo skips 142 bytes.](images/hscroll/scanline_memory.png){width=100%}

World word *w* of line *y* and plane *p* always lives at the same address:

$$\text{HsDisplayBuf} + y \times 184 + p \times 46 + 2 \times (w + 2)$$

The +2 makes room for world word −2 at the very start of the buffer: at CameraX 0 the first fetched word is −1, and the spare column to its left is −2 (Section 10).

### The Ever-Advancing Pointer: Four Windows on One Shelf

Forget addresses for a moment and think of one line of the buffer as a single long shelf, 92 words long. The four planes each have a *window* on that shelf, 23 words wide, sitting end to end: plane 0's, then plane 1's, then plane 2's, then plane 3's. Each window holds the 23 columns of its plane that are kept drawn, and each bitplane pointer marks where its plane's picture starts inside its window.

When the camera moves one column to the right, **all four windows slide one word to the right, together**:

* Each window now reaches one word further right. That word is where the plane's new column is drawn: right next to the previous column, on the right, exactly where you would expect.
* Each window also lets go of one word on its left: the plane's oldest column, which has just scrolled off the left of the screen.
* The word a window reaches into on the right is the word the window ahead of it has just let go of on *its* left. Plane 0 takes the word plane 1 has just left, plane 1 takes plane 2's, plane 2 takes plane 3's, and plane 3 takes the first word of the next line, which that line's plane 0 has just left.

![One line of the buffer as a shelf. Each row is one column further right: every window has moved one word, and each plane's new column (green outline) sits in the word the window ahead has just left.](images/hscroll/conveyor.png){width=100%}

It works like the carriages of a train moving along a track: each carriage moves into the space the one in front has just moved out of, and no two carriages are ever in the same place. Nothing is drawn on the left, and nothing that is still on screen is ever overwritten.

That is all "word *w* of plane 0 is word *w* − 23 of plane 1" means. It does not mean two columns share memory at the same time. It means one word of memory is used by plane 1 at the start of the level and, 23 columns later, after plane 1 has moved on, by plane 0. The same word, two owners, never at once.

Two things make this safe, and both come from the window size:

* **Every window is 23 words wide**, the 21 fetched plus a spare on each side, so a plane's window never runs into the part of the next plane's window that is still in use. That is why a plane-row is 23 words and not 21: with 21, each plane's spare column would land on a column the next plane still shows.
* **All four windows move by the same amount at the same time**, because `HsSetCamera` moves all four pointers by 2 bytes in one go and draws the new column into every plane.

![The same idea counted in columns. Each colour is one word of memory within a plane's window. Any 23 neighbouring columns use 23 different words, so nothing that is kept drawn ever shares one.](images/hscroll/aliasing.png){width=100%}

### The Whole Buffer Is One Train

A buffer is not 224 separate lines, each needing room to grow. The lines are stored one after another with nothing between them, so line 1's plane 0 window starts right where line 0's plane 3 window ends. The whole buffer is one long train of 224 × 4 = 896 windows, end to end, and the display paints the screen from it: the middle 21 words of each window, line 0 at the top of the picture down to line 215.

When the camera moves one column, the **whole train** moves 2 bytes, every window at once:

* **Camera moves right** (the scenery moves left on screen): the train moves 2 bytes **right** in memory.
* **Camera moves left** (the scenery moves right on screen): the train moves 2 bytes **left** in memory.

Every window moves into the 2 bytes the window ahead of it has just left. Line 0's plane 3 moves into the start of line 1, which line 1's plane 0 has just left, and so on all the way down. Only the very last window, line 223's plane 3, has nothing ahead of it, so it is the only one that ever needs new memory. Meanwhile, the same number of bytes is left behind at the very start of the buffer.

![The whole buffer as one train, at the start of the level, 40 columns in, and at the right-hand end. The train moves as one; only its last window needs space past line 223.](images/hscroll/train.png){width=100%}

That is why the buffer needs only 2 bytes per level column in addition, once, and not once for every line: 2 × 128 = 256 bytes for the whole level, not 2 × 128 × 224 = 57,344. At the right-hand end of the level (`CameraX` = 1,728) the train has moved 216 bytes, and `HS_BUF_SIZE` leaves 272.

### What It Costs

So the buffer is one screen of lines plus the distance the train can travel, with a few bytes to spare:

$$\text{HS\_BUF\_SIZE} = 224 \times 184 + 2 \times 128 + 16 = 41{,}488 \text{ bytes}$$

![Chip RAM for the two screen buffers: level-wide buffers against the ever-advancing pointer.](images/hscroll/buffer_size.png){width=85%}

A wider level adds only 2 bytes per column. A level 10 times as long would cost each buffer about 2.3 KB more, not 2 MB.

The modulo stays the same everywhere: each pointer fetches 42 bytes of its line, then adds 142 to land on the same word of the next line, 184 bytes on.

## 10. Scrolling by a Whole Column, Right and Left

`HsSetCamera` keeps world columns *first word* − 1 to *first word* + 21 drawn in both buffers: 23 columns, one spare beyond each end of the 21 fetched. Nothing is drawn while only the delay changes. A column is drawn only on the frame the pointers move:

* **Scrolling right** (CameraX goes from a multiple of 16 to one more, such as 32 to 33): the first word goes up by one. The new spare on the right, world column *first word* + 21, is drawn into every plane, one word to the right of the plane's previous last column. The column at the far left drops out of the range.
* **Scrolling left** (CameraX goes from one more than a multiple of 16 down to it, such as 33 to 32): the first word goes down by one. The new spare on the left, world column *first word* − 1, is drawn one word to the left of the plane's first column, and the column at the far right drops out.

A spare is never fetched, so a new column is never on screen on the frame it is drawn, and drawing it cannot race the beam. It first shows when the pointers move again, 16 camera pixels later.

![CameraX 160 to 176 and back. Moving right, column 31 is drawn on the right and column 8 leaves on the left; moving back left, column 8 is drawn again and column 31 leaves.](images/hscroll/column_recycle.png){width=100%}

The code first forgets the columns that have left the range, because their words now belong to the plane behind, then draws whatever is missing at each end:

```asm
    ; Columns outside [first - 1, first + 21] share memory with ones inside:
    ; forget them first
    move.w      HsFirstWord(a5),d2
    move.w      d2,d3
    subq.w      #1,d3                   ; d3 = leftmost column to keep
    cmp.w       HsDrawnLeft(a5),d3
    ble.s       .left_kept
    move.w      d3,HsDrawnLeft(a5)
.left_kept:
    add.w       #HS_DRAWN_COLS-1,d3     ; d3 = rightmost column to keep
    cmp.w       HsDrawnRight(a5),d3
    bge.s       .right_kept
    move.w      d3,HsDrawnRight(a5)
.right_kept:
```

Because one spare column is always drawn on each side, a column is drawn at least a frame before it can scroll into view, so drawing it never races the beam. At the speeds *Meadow Run* uses (2 pixels a frame, and never more than 16), at most one column is drawn per side per frame. A jump further than the view, such as starting the level, redraws all 23.

## 11. When the Registers Change: Line 27

![One PAL frame. The CPU patches the Copper list at the start of the frame; the Copper loads the values at line 27, before the window opens at line 44.](images/hscroll/frame_timing.png){width=95%}

The camera is computed during the frame, but the picture for that frame must use it. The scroll registers are therefore not loaded at the top of the Copper list but after a `WAIT` for line 27:

```asm
    ; Line 27, above the window on PAL (line 44) and NTSC (line 28): the
    ; scroll registers are set here, after GameStatusRun has patched them
    dc.w       $1b07,$fffe
HsCopperScroll:
    dc.w       BPLCON1,0               ; fine scroll (HsSetCamera)
HsCopperPlanes:
    dc.w       BPL1PTH,0,BPL1PTL,0     ; coarse scroll (HsSetCamera)
    dc.w       BPL2PTH,0,BPL2PTL,0
    dc.w       BPL3PTH,0,BPL3PTL,0
    dc.w       BPL4PTH,0,BPL4PTL,0
```

`GameStatusRun` calls `PlayerLogic` and then `CameraFollow` first thing in the frame, and they take a few scanlines, so the new values are in the Copper list long before the beam reaches line 27. The Copper loads `BPLCON1` and all four pointers there, just above the window on both PAL (line 44) and NTSC (line 28), and the frame is shown with this frame's camera.

Why it matters: Mia is drawn for this frame's camera. If the scroll lagged a frame behind, every frame the camera moved she would be drawn a pixel or two out of step with the scenery under her.

*Breaks as:* move the scroll `MOVE`s to the top of the Copper list (line 0) and the scenery shows last frame's camera. Mia then shakes against the background whenever the camera moves.

## 12. Two Buffers, but Not for Scrolling

*Meadow Run* has two screen buffers, `HsDisplayBuf` (shown) and `HsCleanBuf` (never shown), exactly as *Duck Rescue* has `DisplayScreen` and `NonDisplayScreen`. The second buffer has nothing to do with the scroll. Both games draw their moving objects straight into the one buffer that is shown, so each keeps a clean copy of the scenery to erase them: `HsEraseBob` copies Mia's old rectangle back from `HsCleanBuf`, and `HsRedrawCell` builds a changed cell there first. Both buffers use the same layout and the same address for every world word, so a column drawn into one is drawn into the other at the same offset, and the pointers only ever point into `HsDisplayBuf`.

Both games scroll in hardware, by moving the bitplane pointers. What differs is how far the pointers move:

* **Sideways**, one 16-pixel column moves the pointers **2 bytes**. Running off the end of a plane-row is harmless, as Section 9 showed, so a buffer is one screen plus 2 bytes per column: about 40 KB.
* **Vertically**, one line moves them **160 bytes**, a whole interleaved scanline. Keeping going would need the whole level's height in memory, so *Duck Rescue* wraps the pointers around a 256-line ring instead and adds a 16-row mirror so the window never has to cross the wrap. Each of its buffers is 512 lines, 80 KB (see the Ring Buffer Guide).

## 13. Why Not Vertically?

If moving the pointers forward through memory makes sideways scrolling so cheap, why does *Duck Rescue* not scroll up and down the same way? It could, but it would save nothing, because the trick only pays when the step in memory is small.

**Sideways, the step is 2 bytes.** Scrolling one column moves every bitplane pointer 2 bytes. The buffer is a train of 896 small windows, 224 lines × 4 planes, and each window moves into the bytes the window ahead has just left. A 16-pixel column really holds 2 bytes × 4 planes × 224 lines = 1,792 bytes of picture, but scrolling past one costs 2 bytes of extra buffer: the rest is recycled from the windows ahead.

**Vertically, the step is a whole line.** Scrolling down one line moves every pointer on by one full line: 160 bytes in *Duck Rescue*'s layout (4 planes × 40 bytes). Now the screen is a single block, its 216 lines one after another, and nothing sits ahead of it to hand memory back. Each line the camera moves down needs 160 fresh bytes at the bottom of the block for the new line, and the 160 bytes it leaves at the top are behind it, never to be visited again while it keeps moving down. The buffer would have to hold every line the camera ever passes, which is the whole height of the level.

![A: sideways, the travel is shared by 896 windows. B: vertically, an advancing pointer needs the whole level's height. C: a vertical ring reuses the line that leaves the top for the line coming in at the bottom.](images/hscroll/vertical.png){width=100%}

| | Extra memory per 16 pixels scrolled | One buffer, tallest or widest level |
|---|---:|---:|
| Sideways, advancing pointer (*Meadow Run*, 128 columns) | 2 bytes | 41,488 bytes |
| Vertically, advancing pointer (*Duck Rescue* Level 6, 688 lines) | 2,560 bytes, a whole tile row | 110,080 bytes |
| Vertically, ring and mirror (*Duck Rescue*, any height up to 50 rows) | 0: rows are reused | 81,920 bytes |

So a vertical scroller has to reuse the memory the camera leaves behind on purpose: it wraps the pointer back to the top. *Duck Rescue* keeps a ring of 16 tile rows (256 lines). The row that scrolls off the top is redrawn as the row coming in at the bottom, in the same memory. The window can then straddle the wrap, so the ring needs either a Copper split at that line or, as *Duck Rescue* does, a 16-row mirror copy of the ring below it, so the screen always reads one unbroken run (the book's Chapter 27 and the *Ring Buffer Guide*).

Sideways, that wrap happens by itself: running off the end of a plane-row lands in memory another window has just given up. Vertically, there is no other window, so the engine has to build the wrap.

The rule: **an advancing pointer is cheap in the direction where one step of scroll is a small step in memory.** Sideways that is 2 bytes per 16 pixels; vertically it is a whole line per pixel.

## 14. Eight-Way Scrolling: Both Techniques Together

A game that scrolls in every direction, in the style of *Turrican* or *The Chaos Engine*, uses each technique in the direction it suits. The two do not get in each other's way, because one works along a line and the other works from line to line.

**Sideways: the advancing pointer, unchanged.** Every plane-row is 23 words, the display fetches 21 from `DDFSTRT` = `$30`, `BPLCON1` gives the fine scroll, and moving one column moves every pointer 2 bytes. As in *Meadow Run*, the buffer needs 2 extra bytes per level column, once, at its end.

**Vertically: a ring of lines.** Instead of one line per line of the level, the buffer holds a ring of lines, for example 16 tile rows plus a spare, and a line's address wraps: line *y* of the level lives at ring line *y* modulo the ring height. Scrolling down one tile row draws the new row at the bottom over the one that has just left the top.

**Putting them together.** World word *w* of level line *y* and plane *p* lives at

$$\text{buffer} + (y \bmod R) \times \text{line stride} + p \times 46 + 2 \times (w + 2)$$

where *R* is the ring height in lines. Sideways moves add 2 bytes to every pointer, exactly as in this guide; vertical moves change which ring line the display starts on.

| Job | Done by |
|---|---|
| Fine sideways scroll, 0–15 pixels | `BPLCON1`, both nibbles |
| Coarse sideways scroll, 16 pixels | every pointer + 2 bytes; a new column drawn at the side |
| Vertical scroll, any number of lines | the pointers start on a different ring line |
| Bringing in a new tile row | drawn into the ring line that has just left the other edge, across the 23 kept columns |
| Bringing in a new tile column | drawn down the side, into the ring's resident rows only |
| The window crossing the ring's wrap | a Copper split (a `WAIT` for that line, then four new pointer pairs), or a mirror of the ring |

Three things need care:

* **The wrap moves.** The screen line where the window crosses the ring's end changes as the camera moves up and down, so the Copper `WAIT` for the split has to be patched each frame, as *Duck Rescue* rebuilds its sky list each frame. The pointers the split loads must carry the same horizontal offset (2 × (first word + 2)) as those at the top of the frame, and `BPLCON1` does not change.
* **A mirror costs twice.** If you avoid the split with a mirror instead, every new column must be drawn into the ring and into its mirror. Sideways scrolling makes that a frequent cost, which is why an 8-way scroller usually takes the split.
* **Draw ahead in both directions.** Keep a spare column at each side, as this guide does, and a spare row above and below the view, so neither a new row nor a new column is ever drawn while the beam is showing it.

The book outlines the same design in Section 35.5.

## 15. Checklist

When you set up a sideways scroller of your own, check that:

1. `DDFSTRT` is one word earlier than the window needs (`$30` for a standard 320-pixel lo-res window) and `DDFSTOP` is unchanged, so 21 words are fetched.
2. The modulo is the line stride minus the 42 fetched bytes, in both `BPL1MOD` and `BPL2MOD`.
3. `BPLCON1` gets `(-CameraX) & 15` in **both** nibbles, and the first fetched word is `((CameraX + 15) >> 4) - 1`.
4. The scroll registers and the bitplane pointers are loaded by the Copper together, after a `WAIT` above the display window, and the CPU patches them before the beam gets there.
5. Each plane-row is at least two words wider than the fetch, so the spare columns never share memory with fetched ones.
6. The buffer is one screen of lines plus 2 bytes per level column, with room for the spare column left of world word 0.
7. A fetch that starts at `$30` costs sprite 7 (Section 12.7 of the book): keep it out of your HUD.
