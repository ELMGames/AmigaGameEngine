# AMIGA Game Engine

<p align="center">
  <a href="https://www.amazon.com/dp/B0HTVWHN5J" target="_blank">
    <img src="docs/book_cover.jpg" alt="Building an Amiga Game Engine Book Cover" width="300">
  </a>
  <br><br>
  <strong>Official companion repository for the engineering guide:</strong><br>
  <a href="https://www.amazon.com/dp/B0HTVWHN5J" target="_blank">
    <strong>Building an AMIGA Game Engine: A Developer's Guide to Amiga 68000 Assembly</strong>
  </a>
  <br>
  <em>545 pages · 36 chapters · 9 appendices · 65 original architecture &amp; timing diagrams</em><br>
  <em>Available worldwide as a Full Colour Paperback, Black &amp; White Hardcover, and Kindle eBook</em>
  <br><br>
  <a href="https://www.elmgames.com/AMIGA" target="_blank">
    <img src="https://img.shields.io/badge/47--Page%20Preview-Read%20PDF-0088cc?style=for-the-badge" alt="Read 47-Page Preview PDF">
  </a>
  <a href="https://www.amazon.com/dp/B0HTVWHN5J" target="_blank">
    <img src="https://img.shields.io/badge/Amazon%20KDP-Order%20the%20Book-orange?style=for-the-badge&logo=amazon" alt="Order on Amazon">
  </a>
  <a href="https://github.com/ELMGames/AmigaGameEngine/pulls">
    <img src="https://img.shields.io/badge/PRs-Welcome-brightgreen?style=for-the-badge" alt="PRs Welcome">
  </a>
  <a href="https://github.com/ELMGames/AmigaGameEngine/issues">
    <img src="https://img.shields.io/badge/Issues-Bugs%20%26%20Suggestions-blue?style=for-the-badge" alt="Issues">
  </a>
  <br><br>
  <strong>Buy on Amazon:</strong>
  <a href="https://www.amazon.com/dp/B0HTVWHN5J" target="_blank">US</a> ·
  <a href="https://www.amazon.co.uk/dp/B0HTVWHN5J" target="_blank">UK</a> ·
  <a href="https://www.amazon.de/dp/B0HTVWHN5J" target="_blank">DE</a> ·
  <a href="https://www.amazon.se/dp/B0HTVWHN5J" target="_blank">SE (Print)</a> ·
  <a href="https://www.amazon.fr/dp/B0HTVWHN5J" target="_blank">FR</a> ·
  <a href="https://www.amazon.nl/dp/B0HTVWHN5J" target="_blank">NL</a> ·
  <a href="https://www.amazon.pl/dp/B0HTVWHN5J" target="_blank">PL (Print)</a> ·
  <a href="https://www.amazon.ca/dp/B0HTVWHN5J" target="_blank">CA</a> ·
  <a href="https://www.amazon.com.au/dp/B0HTMG4RQN" target="_blank">AU (Kindle/Hardcover)</a>
  <br>
  <sub>Nordic Kindle &amp; Australian colour-paperback buyers can order via Amazon.com · Print to Norway via DE / UK / US</sub>
</p>

---

> [!NOTE]
> ### 📖 The Official Companion Book
> This repository contains the complete codebase accompanying the engineering manual **_Building an AMIGA Game Engine_**.
> 
> * **The Custom Chips:** Step-by-step breakdown of Agnus (DMA & Blitter), Denise (display windows & sprites), and Paula (4-channel stereo audio & CIA timers).
> * **Engine Patterns:** Bare-metal OS takeover, pinned `a5` registers, computed-goto state dispatch, beam-racing frame models, and Elias Gamma ZX0 asset decompression.
> * **47-Page Technical Preview PDF:** Read the full Table of Contents, Chapters 10 & 21, and Appendix C free at [elmgames.com/AMIGA](https://www.elmgames.com/AMIGA).
> * **Available Worldwide on Amazon:** [US](https://www.amazon.com/dp/B0HTVWHN5J) · [UK](https://www.amazon.co.uk/dp/B0HTVWHN5J) · [DE](https://www.amazon.de/dp/B0HTVWHN5J) · [SE (Print)](https://www.amazon.se/dp/B0HTVWHN5J) · [FR](https://www.amazon.fr/dp/B0HTVWHN5J) · [NL](https://www.amazon.nl/dp/B0HTVWHN5J) · [PL (Print)](https://www.amazon.pl/dp/B0HTVWHN5J) · [CA](https://www.amazon.ca/dp/B0HTVWHN5J) · [AU (Kindle/Hardcover)](https://www.amazon.com.au/dp/B0HTMG4RQN) — available as a **Full Colour Paperback** (recommended for the 65 colour diagrams & syntax-highlighted 68000 listings), **Black & White Hardcover**, and **Kindle eBook**.

> [!TIP]
> ### 🛠️ Community Contributions, Suggestions, & Bug Reports Welcome
> Building a bare-metal game engine from scratch across vintage custom silicon is a large, intricate engineering undertaking. While every routine across this engine has been tested in cycle-exact WinUAE, **there will inevitably be bugs, edge cases, and opportunities for performance refinement**.
> 
> I believe in the power of an open retro computing community. Developers, demoscene coders, and assembly enthusiasts are warmly encouraged to contribute:
> * **Submit Pull Requests:** Found a bug, an unhandled hardware quirk, or a cleaner structural pattern? Fork the repository and open a pull request!
> * **Propose Optimizations:** Squeezed extra cycles out of a Blitter minterm, Copper list, or 68000 inner loop? We welcome cycle-saving optimizations.
> * **Share Suggestions & Additions:** From new toolchain utilities to expanded game mechanics, feedback and additions are always welcome.

---

A Motorola 68000 assembly game engine for Commodore Amiga OCS/ECS systems. Its target is the machine most players owned: an **A500** (OCS, 68000 at 7.09 MHz PAL) with 512 KB of Chip RAM plus the 512 KB trapdoor expansion (Slow RAM, or 512 KB of Fast RAM), 1 MB in all. It also runs on the A600 and A2000 and on NTSC machines.

> [!IMPORTANT]
> The code that matches the first edition of the book is tagged **`v1.0-book`**. To follow the book exactly, clone that tag:
> ```
> git clone --branch v1.0-book https://github.com/ELMGames/AmigaGameEngine.git
> ```

Out of the box, it features a complete boot-to-gameplay pipeline: custom OS takeover with clean CLI exit, intro flash banner splash, a retro ZX Spectrum-style tape loading sequence, an interactive title screen with dynamic Copper aurora effects, a 3-track ProTracker soundtrack composed by JAM (`h3xaflight`), playable adventurer **Mia** (featuring custom animations and ponytail physics), a 10-level **Duck Rescue** campaign (the 6 classic stages plus 4 vertical-scrolling puzzle-action levels with themed Copper skies), a terminal-style **GAME OVER** sequence, a starfield victory **Game Complete** screen, and a modern **Tiled `.tmx` level editor pipeline** supporting multi-layer 16×16 tilemaps, tall scrolling levels (up to 50 rows / 800 scanlines), cookie-cut Player & Enemy Blitter Objects (BOBs), asynchronous crate pushing and cane-hook pulling, pressure plates, 5-second timed switch levers, dynamic bridges, recessed spike pits, duckling rescue objectives, full 8-channel hardware sprite HUDs, rising water flood mechanics, VHS tape rewind/undo, and frame-by-frame debug stepping.

---

## Key Features

* **Modern Tiled (`.tmx`) Workflow & Solvability Verification:** Author multi-layer levels in the standard Tiled map editor. The Python pipeline (`games/duck_rescue/tools/export_level.py`) compiles `Level_01`–`Level_10` into planar tileset graphics, blitter masks, composite maps, 1D collision logic maps, and 68000 assembly entity tables under `games/duck_rescue/include/levels/`. An automated no-jump state-space solver (`games/duck_rescue/tools/generate_campaign_levels.py`, wired into `tests/test_level_lint.py`) verifies that every campaign stage is solvable.
* **Playable Protagonist (Mia):** Play as **Mia**, a female adventurer featuring custom animated ponytail physics and red adventurer tunic across all actions (walk, idle, ladder climbing, cane attack, flailing fall, and collapse death), with 5-frame directional/fire input buffering and turn-in-place cane strikes. Her master right-facing graphics stream directly from Chip RAM (`data_chip`). Dynamic boot-time horizontal mirroring (`PlayerInitFlippedSprites`) mirrors her right-facing master graphics into a single set of left-facing Chip RAM BSS buffers, cutting asset disk footprint in half while maintaining full 512 KB Chip RAM compatibility.
* **Beam-Raced Blitter Pipeline:** A single displayed buffer, drawn top of the screen first. Objects in the top three tile rows (and the player, when it is up there) are erased and cookie-cut (`BLTCON0 = $0FCA`) as priority work at the start of the frame, before the beam reaches them; everything lower follows in screen order behind the beam. Redraws made during the game logic wait for the beam to clear their lines. The order and its rules are in the [Blit Order Guide](docs/BLIT_ORDER_GUIDE.pdf).
* **16-Colour Player & Enemy BOBs with Boot-Time Mirroring:** Dedicated conversion tools (`games/duck_rescue/tools/convert_player_bob.py`, `games/duck_rescue/tools/convert_enemies.py`) generate 4-bitplane, 16-colour Blitter Objects (BOBs) with separate blitter masks and white flash/invulnerability silhouettes. At boot, `EntityInitFlippedSprites` mirrors left-moving Hedgehogs (including white recovery flash frames) and right-of-center Ducklings (so ducks on the right half of the screen look inward toward the center) into compact Chip RAM buffers.
* **Distinct Enemy AI:** Three patrolling enemy types with distinct behaviors — hopping Mushrooms with crouch telegraphs, sine-bobbing Hornets, and line-of-sight charging Hedgehogs that accelerate along unobstructed platform segments — all dynamically blocked by walls and pushed crates.
* **Pushable & Cane-Pullable Crates (`BLOCK_PUSH`):** Walk into a crate to push it with quadratic easing, or **hold Fire beside a crate and press away** to hook and pull it tile by tile until Fire is released. Crates pushed or pulled off ledges fall asynchronously in parallel so Mia can keep moving immediately, bridge recessed spike pits flush with the floor, hold down pressure plates, and permanently squash enemies they land on.
* **Interactive Puzzle Mechanics & Themed Copper Skies:** Pressure plates (`TriggerID 1..7`) and cane-activated switch levers (`TriggerID 11..17`) control dynamic bridges across gaps (`games/duck_rescue/include/gameplay/level_mechanics.asm`). Hitting a switch lever visually flips its handle (`LEVER_TILE_OFF` ↔ `LEVER_TILE_ON`) and starts a 5-second (`250`-tick) countdown displayed above the lever on `SPR5` with warning pings at 2s and 1s before reverting and retracting its bridge. Recessed spike pits kill Mia on contact unless bridged by a crate. Four Copper sky palettes theme the campaign stages (*Orchard*, *Foundry*, *Cistern*, and *Ziggurat*), accompanied by subtle 2-scanline Copper screen shake on heavy crate impacts and deaths.
* **Terminal-Style "GAME OVER" Sequence:** Losing all 3 lives transitions to a dedicated retro computer-terminal screen (`purge.png`), featuring a deep crimson backdrop (`COLOR00 = $0711`), terminal header/telemetry, white horizontal dashed lines, and centered flashing Michroma typography (`GAME` / `OVER`) with a 4-second timeout returning cleanly to the Title Menu (or skippable via fire/key).
* **Hardware Sprite HUD Subsystem (All 8 Channels):** Real-time HUD and world overlay elements rendered via hardware sprites, costing no Blitter time and almost no CPU time (a frame update swaps a pointer in the Copper list):
  * **SPR0:** Player Lives counter indicator (0–3 hearts).
  * **SPR1:** Off-screen duckling direction radar arrow (points up/down toward the nearest off-screen duckling).
  * **SPR2:** Oxygen Kit inventory pickup.
  * **SPR3:** Ducklings Remaining counter (17 pre-rendered frames, 0 to 16).
  * **SPR4:** Oxygen (lung) gauge, shown only while Mia is submerged (with critical-air sonar pings).
  * **SPR5:** Floating 5-second countdown (`5`–`1`) positioned directly above an active timed switch lever.
  * **SPR6:** In-world rising air bubble.
  * **SPR7:** Floating world feedback popups (`+1` rescue, `250` crate squash, `OK!` pickup).
* **Duckling Rescue Objective:** Rescue all ducklings across 10 levels (classic `Level_01`–`Level_06` plus 4 new scrolling puzzle stages `Level_07`–`Level_10`) with animated ducklings, ascending-pitch rescue streak chimes, and safe dry-platform respawning (preventing respawns inside holes, spike pits, or retracted bridges).
* **Dynamic Rising Water Flood:** Scaled PAL/NTSC timer-driven rising water layer (`engine/effects/water_effects.asm`) with an animated 4-line surface wave crest, automatic deep-water fill (`50%` cyan dither stipple) across all rows below the level's starting waterline down to the bottom of the map, continuous `cpGameSky` Copper sky gradient blending through the underwater stipple (with VBlank/bottom-margin `COLOR00` reset), water-row surge audio cues, and real-time actor submersion dimming.
* **Oxygen Depletion & Collectibles:** Submerged breath depletion meter with rising air bubbles, drowning hazards, and collectible oxygen refill canisters.
* **Interactive Slow Mode & Step Debugging:** Press **S** at any time to pause the gameloop and enter SLOW MODE with a real-time on-screen telemetry overlay. Tap **A** to advance the engine exactly one frame, or hold **A** to advance at full speed.
* **VHS Rewind & Undo Subsystem:** Press **F9** (or **hold Fire** in the open on joystick — automatically suppressed while beside a crate) to step backward through a 16-entry circular undo snapshot buffer (`engine/gameplay/undo.asm`, `engine/effects/vhs_rewind.asm`), restoring player, crate, enemy, duckling, switch/bridge/lever timer, oxygen, and rising water state with a 40-frame (0.8 s PAL) VHS tape rewind effect (top/bottom tracking snow bands, horizontal LFSR line-smear tear, and `REW <<` OSD overlay) while preserving all composited actors on screen.
* **Randomized Colored Block Screen Wipes:** Transitions between loading, menus, and levels (`engine/graphics/screenutils.asm`, `engine/gameplay/levelutils.asm`) render a 20×9 grid of `16×24` beveled 3D blocks using a randomized palette theme per wipe (`RANDOMWORD` mixed with the Agnus `VHPOSR` beam position), followed by a short hold before advancing.
* **Memory Model:** Strict separation between Chip RAM (DMA-accessible copper lists, screen bitplanes, audio, and BOB buffers) and Fast RAM (code, state tables, level logic, and BSS variables). Runs in **512 KB Chip RAM** with about **172 KB free headroom**, in Chip sections of 80 KB or less so it still loads when Workbench has fragmented Chip RAM.
* **Audio & Soundtrack:** Built-in 4-channel ProTracker playback engine powered by Frank Wille's PTPlayer with 11 synthesised sound effects (plus the intro fanfare) and a complete 3-track soundtrack composed by **JAM (`h3xaflight`)**:
  * Title Theme: *Heatwave Cruise*
  * Level Theme: *XLR8*
  * Completion Theme: *10k Reggae Dub*
* **Clean OS Takeover & Exit:** Suspends AmigaOS (saving viewports, DMACON, interrupt vectors and the CIA timers it borrows) and restores the system cleanly on exit. Starts from the Shell or from its own Workbench icon, and returns to whichever it came from.
* **Fault Screen:** Any CPU exception (bus or address error, illegal instruction, zero divide, privilege violation, line-A/F, trap) or a failed bounds check stops on a readable report: the exception name, `PC`, `SR`, the faulting address (decoded for every CPU from the 68000 to the 68060), the opcode and every register, with a flashing FAULT. It fits PAL and NTSC screens.

---

## Quick Start

### Prerequisites
* **Assembler & Linker:** `vasmm68k_mot` and `vlink` (available on `PATH`, configured in `AMIGA_TOOLCHAIN`, or bundled with the [amiga-assembly](https://marketplace.visualstudio.com/items?itemName=prb28.amiga-assembly) VS Code extension).
* **Python 3** with Pillow (`pip install Pillow`): required for the asset and level pipeline.
* **Emulator:** WinUAE on Windows, or FS-UAE on macOS, Linux and Windows, with a Kickstart 1.3 ROM, or the free AROS ROM built into WinUAE (see the [launch profiles guide](docs/VSCODE_LAUNCH_PROFILES_GUIDE.pdf)). The `FS-UAE A500` profile uses the FS-UAE build that comes with the amiga-assembly extension, so there is nothing else to install. On macOS, use `python3`, and on Apple Silicon install Rosetta 2 (`softwareupdate --install-rosetta`), because the extension's tools are Intel builds.
* **Optional:** `pip install amitools` for the floppy image (`xdftool`). Without it, the build prints a note and carries on.
* **Kickstart ROMs:** copy your own into the `roms/` folder (see [`roms/README.md`](roms/README.md)). Git ignores them, as they are copyrighted.

### Building and Running in VS Code (recommended)

The root `main.asm` chooses which game is built:

```asm
    include "games/duck_rescue/main.asm"    ; or games/starter/main.asm, games/meadow_run/main.asm
```

Press **F5** in VS Code: the `amigaassembly: build` task assembles and links it to `uae/dh0/main`, then the selected launch profile boots it in WinUAE or FS-UAE. The A500, Workbench and FS-UAE profiles run `build + ADF` instead, which also writes a bootable floppy image, `adfs/game.adf` (see below). `Ctrl+Shift+B` builds without running. F5 assembles code only: after changing art, palettes or levels, regenerate the assets with `python tools/build.py --assets`.

### Building from the Command Line

```powershell
python tools/build.py --game duck_rescue  # Export Tiled levels + convert assets + assemble + link to uae/dh0/main
python tools/build.py --assets            # Regenerate all converted assets (art, levels, SFX, data tables)
python tools/build.py --check             # Run the test suite first; build only if it passes
python tools/build.py --game X --explain  # On a failed build, list every missing contract symbol
```

The compiled Amiga executable lands by default at `uae/dh0/main` (`--out` changes it). The launch profiles mount `uae/dh0` as `dh0:`, and the same file runs on a real Amiga.

### A Bootable Floppy Image

```powershell
python tools/make_adf.py                  # release build of the current game -> adfs/game.adf
```

The disk holds the game, its Workbench icon and an `S/Startup-Sequence`. It boots on its own from `DF0:` or a Gotek, and the Workbench launch profile puts it in `DF1:` next to a Workbench 1.3 disk, so the game appears as a disk icon. Put your own Workbench disk image in `adfs/` (see [`adfs/README.md`](adfs/README.md)): like the ROMs, it is copyrighted, so Git ignores it.

### Running the Tests

```powershell
python -m unittest discover tests   # converter and executable golden files, engine contract, book references
python tests/update_golden.py       # accept an intentional converter/art change
python tests/update_golden.py --executables  # accept an intentional code change, once checked in the emulator
```

A small demo, `games/meadow_run/`, shows how horizontal hardware scrolling works: one rough level, built from the starter on the engine's sideways-scrolling module (`engine/graphics/hscroll.asm`). It is a demo of the technique, not a finished game; the book's Chapter 36 walks through it. Build it with `python tools/build.py --game meadow_run`.

Starting a new game? Copy `games/starter/` and follow the [Making a Game guide](docs/MAKING_A_GAME_GUIDE.pdf). Naming and layout rules are in the [Coding Conventions guide](docs/CODING_CONVENTIONS_GUIDE.pdf). All ten companion guides (draw order, ring buffer, asset pipeline, launch profiles and more) are PDFs in [`docs/`](docs/).

### Controls

| Input | Context | Function |
| :--- | :--- | :--- |
| **Cursor Keys / Joystick** | In-Game | Player movement, crate pushing, and ladder climbing |
| **Space / Fire** (Tap) | In-Game | Cane strike (stun enemies & flip timed switch levers) |
| **Hold Fire + Left/Right** | In-Game (beside crate) | **Cane-hook pull** adjacent crate tile by tile until Fire is released |
| **F9 / Hold Fire** (in open) | In-Game | **VHS Rewind / Undo** last move (restores snapshot with `REW <<` tape effect) |
| **F8** | In-Game | Restart the current level |
| **P** | In-Game | Toggle **PAUSE** / **UNPAUSE** (displays a `PAUSED` banner) |
| **S** | In-Game | Toggle **SLOW MODE** on/off (activates debug HUD with `MODE:SLOW`) |
| **A** (Tap) | In-Game (Slow Mode) | **Step gameloop** forward by exactly one frame |
| **A** (Hold) | In-Game (Slow Mode) | Advance gameloop at full speed while held down |
| **D** | In-Game | Toggle the **Debug Telemetry HUD** while in Slow Mode (`CAM`, `PLY`, `ACT`, `DIR`, `ENM`, `WTR`, `MODE`) |
| **ESC** | In-Game | Fade out and return to the Title Screen |
| **F5** | In-Game | Toggle developer debug mode (enables F1/F2 level skip and F4 complete skip) |
| **F1 / F2** | In-Game (Debug Mode) | Skip to previous / next level |
| **F4** | In-Game (Debug Mode) | Jump directly to Game Complete ending screen |
| **F3** | In-Game (Debug Mode) | Toggle raster CPU-timing bar (yellow = priority blits for the top rows, green = the rest of the frame, red = overrun) |
| **Cursor Keys / Joystick** | Title Menu | Navigate menu options (Play Level, Instructions, Credits, Quit) |
| **Return / Fire / Space** | Title Menu | Confirm selection |
| **A–P / Backspace** | Title Menu | Enter a level password |
| **F5** | Title Menu | Toggle developer debug mode |
| **Fire / Return / ESC** | Game Over | Skip 4-second delay and return immediately to Title Screen |
| **ESC** | Title Screen | **Quit to OS** (clean return to CLI prompt) |
| **F6** | Loading Screen | Skip tape-loading animation |

---

## Architecture & Hardware Allocation

### Hardware Sprite Channel Mapping

| Sprite Channel | Copper Offset | Purpose | Characteristics |
| :---: | :---: | :--- | :--- |
| **SPR0** | `cpSprites + 0` | Player Lives Counter | Visual heart HUD counter for player lives (0–3) |
| **SPR1** | `cpSprites + 8` | Off-Screen Duckling Radar | Directional up/down arrow pointing toward the nearest off-screen duckling |
| **SPR2** | `cpSprites + 16` | Oxygen Kit Indicator | Collectible scuba inventory item display |
| **SPR3** | `cpSprites + 24` | Ducklings Remaining Counter | Duckling icon + the number still to rescue (pre-rendered frames 0 to 16) |
| **SPR4** | `cpSprites + 32` | Oxygen Gauge | Lung gauge, 28 lines, shown only when submerged or depleted |
| **SPR5** | `cpSprites + 40` | Switch Lever Countdown | Floating `5`–`1` timer above an active timed cane switch lever |
| **SPR6** | `cpSprites + 48` | Air Bubble | Dynamic in-world air bubble (16×8) |
| **SPR7** | `cpSprites + 56` | World Feedback Popup | Floating `+1` (rescue), `250` (crate squash), or `OK!` (pickup) icon |

### Memory Footprint

Section sizes as `vasm` reports them in the build terminal (F5 or `python tools/build.py`); `games/duck_rescue/tools/chip_ram_report.py` gives a per-file breakdown:

| Section | Target RAM | Allocation | Description |
| :--- | :--- | :---: | :--- |
| **`main` (Code)** | Fast/Chip RAM | ~64.0 KB | Complete 68000 instruction stream assembled as a single translation unit |
| **`data_fast`** | Fast RAM | ~251.4 KB | Read-only tables (sine, easing), Copper sky palettes, ZX0 loading assets, intro fanfare, end-screen audio (staged into Chip RAM), 10 TMX level tilemaps |
| **`mem_fast` (BSS)** | Fast RAM | ~58.0 KB | Game state, actor records (`a5` base), keyboard buffer, undo snapshot ring buffer, stack |
| **`data_chip`, `chip_audio`, `chip_sfx`, `chip_gfx`** | Chip RAM | ~150.4 KB | Copper lists, fonts, level music (`xlr8.mod`), SFX PCM samples, BOBs (Mia), tilesets, enemies |
| **`mem_chip`, `chip_display`, `chip_backdrop` (BSS)** | Chip RAM | ~189.5 KB | `DisplayScreen` and `NonDisplayScreen` (a section each), dynamic flipped player/entity frames (`PlayerLeft*`, `HedgehogLeft*`, `DuckLeft*`), null sprites |

* **Total Chip RAM Usage:** **348,084 bytes (~339.9 KB)**, in seven sections of 80 KB or less so the game still loads when Chip RAM is fragmented.
* **Chip RAM Free Headroom:** **176,204 bytes (~172.1 KB)** within the standard **512 KB** limit.

---

### State Machine (`engine/gameplay/gamestatus.asm`)

Game execution is dispatched every video frame via `GameStatus(a5)`:

| State Index | Identifier | Handler | Implementation File | Description |
| :---: | :--- | :--- | :--- | :--- |
| `0` | `GAME_INIT` | `LoadingSetup` | [`engine/screens/loading.asm`](engine/screens/loading.asm) | One-shot tape loading initialization |
| `1` | `GAME_LOADING` | `LoadingRun` | [`engine/screens/loading.asm`](engine/screens/loading.asm) | Per-frame tape loader animation, then a block wipe to the title (F6 skips) |
| `2` | `GAME_RUN` | `GameRun` | [`engine/gameplay/gamestatus.asm`](engine/gameplay/gamestatus.asm) | Active gameplay loop (player, actors, blits, VHS rewind, slow mode) |
| `3` | `LEVEL_INIT` | `LevelTransitionRun` | [`engine/gameplay/levelutils.asm`](engine/gameplay/levelutils.asm) | One-shot per-level initialization and random wipe color selection |
| `4` | `LEVEL_WIPE` | `LevelTransitionRun` | [`engine/gameplay/levelutils.asm`](engine/gameplay/levelutils.asm) | Blits the end-of-level beveled coloured block wipe, then holds |
| `5` | `LEVEL_HOLD` | `LevelTransitionRun` | [`engine/gameplay/levelutils.asm`](engine/gameplay/levelutils.asm) | Stages next level while screen is covered |
| `6` | `LEVEL_REVEAL` | `LevelTransitionRun` | [`engine/gameplay/levelutils.asm`](engine/gameplay/levelutils.asm) | Reverse-wipe level reveal transition |
| `7–8` | `LEVEL_COMPLETE_*` | `LevelCompleteSetup/Run` | [`engine/screens/levelcomplete.asm`](engine/screens/levelcomplete.asm) | Level victory summary, portrait, and password screen |
| `9` | `TITLE_SETUP` | `TitleSetup` | [`engine/screens/titlescreen.asm`](engine/screens/titlescreen.asm) | Title screen init (copper aurora, title logo, menu) |
| `10` | `TITLE_RUN` | `TitleRun` | [`engine/screens/titlescreen.asm`](engine/screens/titlescreen.asm) | Interactive title menu & background animation |
| `11–16`, `25–26` | `INSTR_*` | `InstrPage*Setup/Run` | [`engine/screens/instructions.asm`](engine/screens/instructions.asm) | Four-page how-to-play booklet (page 4 uses states 25–26) |
| `17–18` | `CREDITS_*` | `CreditsSetup/Run` | [`engine/screens/credits.asm`](engine/screens/credits.asm) | Audio, graphics, tools, and engine credits screen |
| `19–20` | `GAME_COMPLETE_*` | `GameCompleteSetup/Run` | [`engine/screens/gamecomplete.asm`](engine/screens/gamecomplete.asm) | Game complete victory sequence & credits starfield |
| `21–22` | `GAME_OVER_*` | `GameOverSetup/Run` | [`engine/screens/gameover.asm`](engine/screens/gameover.asm) | Terminal-style Game Over sequence |
| `23–24` | `FLASH_*` | `FlashSetup/Run` | [`engine/screens/flashscreen.asm`](engine/screens/flashscreen.asm) | Initial boot splash banner & trumpet fanfare |

---

## Asset & Level Pipeline

All game assets are processed deterministically via scripts in [`games/duck_rescue/tools/`](games/duck_rescue/tools/), and every output is pinned by the golden-file tests in [`tests/`](tests/):

1. **Level Authoring & Verification (`games/duck_rescue/tools/export_level.py`, `generate_campaign_levels.py`)**:
   - Converts Tiled `.tmx` maps (`games/duck_rescue/assets/levels/Level_01/` through `Level_10/`) into planar Amiga data.
   - Outputs:
     - 16-colour planar raw tileset (`tileset-compact_176x80.raw`, including dedicated mechanic tiles `49`–`52` for spike pits, pressure plates, and OFF/ON switch levers) and blitter mask (`.msk`).
     - Multi-layer binary maps: `*-background.map`, `*-platform.map`, `*-ladder.map`, `*-foreground.map`, `*-water.map`, and composite `*.map`.
     - 1D logic collision map (`*-gamemap.bin`).
     - 68000 assembly definitions (`games/duck_rescue/include/levels/level_XX_entities.asm`) specifying player spawns, ladders, patrol paths, push blocks, triggers, dynamic bridges, hazard pits, oxygen pickups, and ducklings.
   - `generate_campaign_levels.py` includes an exact no-jump + crate-push/pull state-space solver (run automatically by `tests/test_level_lint.py`).

2. **Player BOB Pipeline (`games/duck_rescue/tools/convert_player_bob.py`)**:
   - Generates 16-colour, 4-bitplane raw graphic sheets, blitter masks (`.msk`), and pure-white silhouettes (`_white.raw`) for **Mia** (`player_bobs_female_128x144.*`) (9,216 bytes).
   - Mia's sprite sheet features an animated ponytail across all 6 action rows (idle, walk, attack, death, ladder, falling) and custom red adventurer tunic.
   - At boot, `PlayerInitFlippedSprites` dynamically flips right-facing master graphics into a single set of left-facing Chip RAM BSS buffers (`PlayerLeftRaw`, `PlayerLeftMsk`, `PlayerLeftWhiteRaw`), cutting disk footprint in half and conserving precious Chip RAM.
   - Pass `--preview` to export a visual contact sheet (`player_female_preview.png`) for inspection.

3. **Duckling & Enemy Pipelines (`convert_animals.py`, `convert_enemies.py`)**:
   - Exports planar graphics, blitter masks, and optional animated GIF/PNG previews (via `--preview`) for enemies, dizzy stars, and ducklings. At boot, `EntityInitFlippedSprites` (`entity_bobs.asm`) mirrors left-facing Hedgehog and Duckling rows into compact Chip RAM buffers (`HedgehogLeft*`, `DuckLeft*`).

4. **Audio & Sound Effects Pipeline (`generate_sfx.py`)**:
   - Synthesizes 8-bit signed PCM audio samples for game SFX (cane swing, crate push/impact, enemy stun, duck rescue, oxygen, player death, bubble pop, level complete, game over, VHS rewind, and the intro fanfare).

5. **Data Tables (`convert_data_tables.py`)**:
   - Builds `sin.bin` and `quadratic.bin` from the readable sources `assets/data/sin.txt` and `quadratic.txt` on every build.

6. **Loading Screen & ZX0 (`convert_loading_screen.py`, `engine/system/zx0_faster.asm`)**:
   - Converts the 32-colour loading picture to 5 interleaved bitplanes (40,000 bytes) and compresses it with Einar Saukas' ZX0 (v2) to 19,634 bytes. Run it by hand when the picture changes; `tools/build.py` does not run it. It needs `amigeconv` and `zx0`, which are not included: see `get_amigeconv.txt` and `get_zx0.txt` in `games/duck_rescue/tools/`.
   - At boot the 68000 decompresses it from Fast RAM straight into Chip RAM.

---

## Repository Structure

```
.
├── main.asm                        # Root build file: includes the game to build (F5 in VS Code)
├── tools/
│   ├── build.py                    # Command-line build driver (assets, --check, --explain)
│   └── make_adf.py                 # Bootable floppy image of the current game -> adfs/game.adf
├── .vscode/                        # Build tasks and launch profiles: WinUAE (Kickstart 1.3, AROS, NTSC,
│                                   #   A600, A1200, A4000, Workbench + DF1:) and FS-UAE (macOS, Linux, Windows)
├── adfs/                           # game.adf (made by tools/make_adf.py) and your own Workbench disk (ignored by Git)
├── roms/                           # Your own Kickstart ROMs (ignored by Git; see roms/README.md)
├── uae/dh0/                        # The emulated hard drive: main, starter, meadow_run, their icons, S/startup-sequence
├── docs/                           # Companion guides (Markdown and PDF), THIRD_PARTY_NOTICES.md, the book cover
├── engine/                         # Reusable bare-metal 68000 game engine
│   ├── audio/                      # Audio driver & PTPlayer integration (audio.asm, ptplayer.asm, zxsfx.asm)
│   ├── core/                       # Engine macros (macros.asm)
│   ├── effects/                    # Visual & environmental effects (vhs_rewind.asm, water_effects.asm)
│   ├── gameplay/                   # State machine, actors and physics, entities, undo snapshots, level transitions
│   ├── graphics/                   # Copper lists and sky, BOB compositor, TMX renderer, screen wipes, fades, debug HUD
│   ├── include/                    # Constants, structures and variables (engine_const.i, engine_variables.i, *_struct.i), hardware headers
│   ├── screens/                    # Screen state handlers (loading, titlescreen, instructions,
│   │                               #   credits, levelcomplete, gamecomplete, gameover, flashscreen, pause)
│   └── system/                     # OS takeover, fault trap, keyboard, controls, tools, zx0_faster
├── games/
│   ├── starter/                    # Minimal template for a new game: gradient, HELLO / WORLD, ESC quits (see docs/MAKING_A_GAME_GUIDE.pdf)
│   ├── meadow_run/                 # Rough one-level demo of horizontal hardware scrolling, built from the starter (book Chapter 36)
│   └── duck_rescue/                # Example game: Duck Rescue (starring Mia)
│       ├── main.asm                # Game entry point, memory sections, main loop, VBlank ISR
│       ├── assets/                 # Game-specific graphics, Tiled .tmx levels, ProTracker music, SFX
│       ├── include/                # Game code: hooks, core/, gameplay/ (player_*.asm, level_mechanics.asm), graphics/ (HUD sprites, BOBs), levels/
│       └── tools/                  # Level exporter & campaign solver, asset converters (BOBs, animals, enemies, SFX, data tables), Chip RAM report
└── tests/                          # Golden-file, engine-contract and book-reference tests
```

---

## Verification & Diagnostics

* **Tear-Free Draw Order:** Every blit runs in screen order ahead of the beam (top rows first as priority work), and out-of-pass redraws wait for the beam; see the [Blit Order Guide](docs/BLIT_ORDER_GUIDE.pdf).
* **Fault Screen:** If a CPU exception or an invalid game state occurs, the engine stops on a report of the exception, `PC`, `SR`, faulting address, opcode and every register, with a flashing FAULT, until the Amiga is reset. Chapter 20 of the book has a Try-it that triggers each kind of fault.
* **Frame Budget Raster Meter:** Press **F5** then **F3** in-game to display the real-time raster bar. Yellow marks the priority blits for the top three tile rows (it starts in the top border; a few lines into the playfield is normal), green the rest of the frame's work, and red a frame overrun.
* **On-Screen Diagnostic Overlay:** Press **S** (Slow Mode) to view live camera coordinates, player X/Y tile and sub-tile positions, action state, direction, active enemy count, waterline row, and current loop speed mode (`RUN` or `SLOW`). In Slow Mode, **D** hides or shows the overlay.
* **Frame Step Debugger:** Press **S** to halt execution and inspect animations, collision logic, crate movement, and enemy patrol behaviors frame-by-frame with the **A** key.

## Third-Party Code

ptplayer and the ZX0 decompressor keep their own terms: see [`docs/THIRD_PARTY_NOTICES.md`](docs/THIRD_PARTY_NOTICES.md).
