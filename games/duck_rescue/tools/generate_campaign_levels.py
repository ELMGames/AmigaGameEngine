#!/usr/bin/env python3
"""
Generate Levels 07..10 (.tmx) for Duck Rescue's 10-level campaign
(keeping the original v1.0 Levels 01..06 intact + 4 new verified stages).

Each level is validated against:
  1. export_level._lint_layout (zero ladder warnings)
  2. A full exact-physics state-space puzzle solver (no jumping, exact gravity,
     crate pushing, cane-hook crate pulling, crate falling, pressure plates,
     cane levers, dynamic bridges, and lethal spike pits) proving all 10 levels
     are 100% completable!
"""

import sys
from pathlib import Path
from collections import deque
from types import SimpleNamespace

GAME_ROOT = Path(__file__).resolve().parent.parent
LEVELS_DIR = GAME_ROOT / "assets" / "levels"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import export_level as ex

# GIDs matching Level_06.tmx tileset header
GRASS_L, GRASS_M, GRASS_R = 1, 2, 3
STONE_L, STONE_M, STONE_R, LEDGE = 5, 6, 7, 8
SOIL_M = 9
TREE_Y_TOP, TREE_G_TOP = 17, 18
TREE_Y_MID, TREE_G_MID = 21, 22
TREE_Y_BOT, TREE_G_BOT = 25, 26
# Dedicated pixel-art mechanic tiles in tileset-plants (compact slots 49, 50, 51)
SPIKES_TILE = 17 + 19    # GID 36 -> compact slot 49 (metallic spike pit)
PLATE_TILE  = 17 + 20    # GID 37 -> compact slot 50 (pressure plate)
LEVER_TILE  = 17 + 22    # GID 39 -> compact slot 51 (cane switch lever)
WATER_SURF, WATER_DEEP = 41, 42
LADDER_TOP, LADDER_MID = 43, 44
CRATE, OXYGEN = 45, 46
ENM_MUSH, ENM_HORNET, ENM_HEDGE = 47, 51, 55
FRD_DUCK = 67
PLAYER_START = 71


class LevelBuilder:
    def __init__(self, num: int, height: int, title: str, subtitle: str,
                 palette_theme: str = "orchard", stone: bool = False):
        self.num = num
        self.width = 20
        self.height = height
        self.title = title
        self.subtitle = subtitle
        self.palette_theme = palette_theme
        self.music = "LevelMod"
        self.stone = stone

        n = self.width * self.height
        self.scenery = [0] * n
        self.platforms = [0] * n
        self.ladders = [0] * n
        self.entities = [0] * n
        self.foreground = [0] * n
        self.water = [0] * n
        self.objects = []
        self.obj_id = 1

    def idx(self, c: int, r: int) -> int:
        assert 0 <= c < self.width and 0 <= r < self.height, f"OOB ({c},{r})"
        return r * self.width + c

    def floor_row(self, r: int, stone: bool | None = None):
        self.platform(0, 19, r, stone=stone)

    def platform(self, c0: int, c1: int, r: int, stone: bool | None = None):
        use_stone = self.stone if stone is None else stone
        tl, tm, tr = (STONE_L, STONE_M, STONE_R) if use_stone else (GRASS_L, GRASS_M, GRASS_R)
        for c in range(c0, c1 + 1):
            if c0 == c1:
                g = LEDGE if use_stone else tm
            elif c == c0:
                g = tl
            elif c == c1:
                g = tr
            else:
                g = tm
            self.platforms[self.idx(c, r)] = g

    def fill_bedrock(self, r: int):
        for c in range(self.width):
            self.platforms[self.idx(c, r)] = SOIL_M

    def ladder(self, c: int, r_top: int, r_bot: int):
        for r in range(r_top, r_bot + 1):
            self.platforms[self.idx(c, r)] = 0
            self.ladders[self.idx(c, r)] = LADDER_TOP if r == r_top else LADDER_MID

    def player(self, c: int, r: int):
        self.entities[self.idx(c, r)] = PLAYER_START

    def crate(self, c: int, r: int):
        self.entities[self.idx(c, r)] = CRATE

    def oxygen(self, c: int, r: int):
        self.entities[self.idx(c, r)] = OXYGEN

    def duck(self, c: int, r: int):
        self.entities[self.idx(c, r)] = FRD_DUCK

    def enemy(self, c: int, r: int, kind: str = "mush"):
        gid = {"mush": ENM_MUSH, "hornet": ENM_HORNET, "hedge": ENM_HEDGE}[kind]
        self.entities[self.idx(c, r)] = gid

    def tree(self, c: int, r_base: int, yellow: bool = False):
        if r_base >= 2:
            self.scenery[self.idx(c, r_base - 2)] = TREE_Y_TOP if yellow else TREE_G_TOP
        if r_base >= 1:
            self.scenery[self.idx(c, r_base - 1)] = TREE_Y_MID if yellow else TREE_G_MID
        self.scenery[self.idx(c, r_base)] = TREE_Y_BOT if yellow else TREE_G_BOT

    def water_line(self, r_surface: int):
        for c in range(self.width):
            self.water[self.idx(c, r_surface)] = WATER_SURF

    def _add_obj(self, name: str, otype: str, c0: int, r0: int, w_tiles: int, h_tiles: int, props: dict):
        self.objects.append({
            "id": self.obj_id, "name": name, "type": otype,
            "x": c0 * 16, "y": r0 * 16, "w": w_tiles * 16, "h": h_tiles * 16,
            "props": props,
        })
        self.obj_id += 1

    def pressure_plate(self, c: int, r: int, bridge_id: int):
        self.scenery[self.idx(c, r)] = PLATE_TILE
        self._add_obj(f"Plate_{bridge_id}", "trigger", c, r, 1, 1, {"trigger_id": bridge_id})

    def cane_lever(self, c: int, r: int, bridge_id: int):
        self.scenery[self.idx(c, r)] = LEVER_TILE
        self._add_obj(f"Lever_{bridge_id}", "trigger", c, r, 1, 1, {"trigger_id": 10 + bridge_id})

    def bridge(self, c0: int, c1: int, r: int, bridge_id: int):
        for c in range(c0, c1 + 1):
            self.platforms[self.idx(c, r)] = 0
        self._add_obj(f"Bridge_{bridge_id}", "bridge", c0, r, (c1 - c0 + 1), 1, {"bridge_id": bridge_id})

    def spike_pit(self, c: int, r_floor: int):
        """
        Carve a 1-tile-deep recessed spike pit in floor row r_floor with solid support below.
        Renders using the dedicated metallic SPIKES_TILE (compact slot 49).
        """
        assert r_floor + 1 < self.height, f"spike_pit at bottom row {r_floor}"
        self.platforms[self.idx(c, r_floor)] = 0
        if self.platforms[self.idx(c, r_floor + 1)] == 0:
            self.platforms[self.idx(c, r_floor + 1)] = LEDGE if self.stone else SOIL_M
        self.scenery[self.idx(c, r_floor)] = SPIKES_TILE
        self._add_obj("Spikes", "hazard", c, r_floor, 1, 1, {"damage": 1})

    def to_tmx(self) -> str:
        max_cam = max(0, self.height * 16 - 216)

        def csv_grid(arr):
            rows = []
            for r in range(self.height):
                row_vals = arr[r * self.width:(r + 1) * self.width]
                rows.append(",".join(str(v) for v in row_vals))
            return ",\n".join(rows)

        obj_xml = ""
        if self.objects:
            lines = [' <objectgroup id="7" name="objects">']
            for o in self.objects:
                lines.append(
                    f'  <object id="{o["id"]}" name="{o["name"]}" type="{o["type"]}" '
                    f'x="{o["x"]}" y="{o["y"]}" width="{o["w"]}" height="{o["h"]}">'
                )
                if o["props"]:
                    lines.append('   <properties>')
                    for k, v in o["props"].items():
                        ptype = "int" if isinstance(v, int) else "string"
                        lines.append(f'    <property name="{k}" type="{ptype}" value="{v}"/>')
                    lines.append('   </properties>')
                lines.append('  </object>')
            lines.append(' </objectgroup>')
            obj_xml = "\n" + "\n".join(lines)

        return f'''<?xml version="1.0" encoding="UTF-8"?>
<map version="1.10" tiledversion="1.12.2" orientation="orthogonal" renderorder="right-down" width="{self.width}" height="{self.height}" tilewidth="16" tileheight="16" infinite="0" nextlayerid="8" nextobjectid="{self.obj_id}">
 <properties>
  <property name="max_camera_y" type="int" value="{max_cam}"/>
  <property name="min_camera_y" type="int" value="0"/>
  <property name="music" value="{self.music}"/>
  <property name="palette_theme" value="{self.palette_theme}"/>
  <property name="sub_title" value="{self.subtitle}"/>
  <property name="title" value="{self.title}"/>
 </properties>
 <tileset firstgid="1" source="../../graphics/tiles/tileset-platforms.tsx"/>
 <tileset firstgid="17" source="../../graphics/tiles/tileset-plants.tsx"/>
 <tileset firstgid="41" source="../../graphics/tiles/tileset-water.tsx"/>
 <tileset firstgid="43" source="../../graphics/tiles/tileset-ladders.tsx"/>
 <tileset firstgid="45" source="../../graphics/tiles/tileset-entities.tsx"/>
 <tileset firstgid="47" source="../../graphics/enemies/Enemies.tsx"/>
 <tileset firstgid="59" source="../../graphics/animals/Friends.tsx"/>
 <tileset firstgid="71" source="../../graphics/player/Player.tsx"/>
 <layer id="1" name="scenery" width="{self.width}" height="{self.height}">
  <data encoding="csv">
{csv_grid(self.scenery)}
</data>
 </layer>
 <layer id="2" name="platforms" width="{self.width}" height="{self.height}">
  <data encoding="csv">
{csv_grid(self.platforms)}
</data>
 </layer>
 <layer id="3" name="ladders" width="{self.width}" height="{self.height}">
  <data encoding="csv">
{csv_grid(self.ladders)}
</data>
 </layer>
 <layer id="4" name="entities" width="{self.width}" height="{self.height}">
  <data encoding="csv">
{csv_grid(self.entities)}
</data>
 </layer>
 <layer id="5" name="foreground" width="{self.width}" height="{self.height}">
  <data encoding="csv">
{csv_grid(self.foreground)}
</data>
 </layer>
 <layer id="6" name="water" width="{self.width}" height="{self.height}">
  <data encoding="csv">
{csv_grid(self.water)}
</data>
 </layer>{obj_xml}
</map>
'''


def build_levels() -> list[LevelBuilder]:
    levels = []

    # =========================================================================
    # LEVEL 07: ORCHARD SWITCHYARD (20x22, Orchard)
    # Introduces pressure plates, dynamic bridges, cane levers & crate pulling!
    # =========================================================================
    lv = LevelBuilder(7, 22, "ORCHARD SWITCHYARD", "WEIGH PLATES AND HIT LEVERS",
                      palette_theme="orchard", stone=False)
    lv.floor_row(20)
    lv.fill_bedrock(21)
    # Tier 3 (row 15): climb ladder 7, push crate LEFT (5 -> 2) onto Plate 1 -> Bridge 1 opens!
    lv.platform(0, 12, 15)
    lv.platform(16, 19, 15)
    lv.bridge(13, 15, 15, bridge_id=1)
    lv.ladder(7, 15, 19)
    # Tier 2 (row 10): climb ladder 11 (right side), strike Lever 2 at (16, 9) -> Bridge 2 opens!
    lv.platform(0, 7, 10)
    lv.platform(11, 19, 10)
    lv.bridge(8, 10, 10, bridge_id=2)
    lv.ladder(11, 10, 14)
    # Tier 1 (row 5)
    lv.platform(2, 17, 5)
    lv.ladder(5, 5, 9)
    lv.ladder(15, 5, 9)
    # Scenery
    lv.tree(1, 19)
    lv.tree(18, 19, yellow=True)
    lv.tree(18, 9)
    # Mechanics & Entities (ducklings only!)
    lv.player(1, 19)
    lv.crate(5, 14)
    lv.pressure_plate(2, 14, bridge_id=1)
    lv.cane_lever(16, 9, bridge_id=2)
    lv.duck(17, 19)
    lv.duck(18, 14)
    lv.duck(2, 9)
    lv.duck(10, 4)
    lv.enemy(12, 19, "mush")
    lv.enemy(13, 9, "hornet")
    lv.enemy(8, 4, "hedge")
    levels.append(lv)

    # =========================================================================
    # LEVEL 08: SMELTER SHAFT (20x28, Foundry)
    # Recessed metallic spike pits + cane-hook crate pull off wall edge!
    # =========================================================================
    lv = LevelBuilder(8, 28, "SMELTER SHAFT", "HOLD FIRE TO HOOK AND PULL CRATES",
                      palette_theme="foundry", stone=True)
    lv.floor_row(26)
    lv.fill_bedrock(27)
    lv.spike_pit(10, 26)                    # push crate (7, 25) RIGHT into pit (10, 26)
    # Row 21: crate sits against LEFT wall (0, 20) — HOLD FIRE + RIGHT to pull onto Plate 1 (2, 20)!
    lv.platform(0, 8, 21)
    lv.platform(12, 19, 21)
    lv.bridge(9, 11, 21, bridge_id=1)
    lv.ladder(4, 21, 25)
    # Row 16: spike pit at (9, 16), crate at (12, 15) pushed LEFT into pit (9, 16)!
    lv.platform(1, 18, 16)
    lv.spike_pit(9, 16)
    lv.ladder(15, 16, 20)
    # Row 11: Lever 2 on LEFT at (6, 10) -> opens Bridge 2!
    lv.platform(0, 7, 11)
    lv.platform(11, 19, 11)
    lv.bridge(8, 10, 11, bridge_id=2)
    lv.ladder(3, 11, 15)
    # Row 6
    lv.platform(4, 16, 6)
    lv.ladder(13, 6, 10)
    # Mechanics & Entities
    lv.crate(7, 25)                         # fills ground spike pit (10, 26)
    lv.crate(0, 20)                         # MUST hook & pull RIGHT onto Plate 1 at (2, 20)!
    lv.pressure_plate(2, 20, bridge_id=1)
    lv.crate(12, 15)                        # push LEFT into spike pit (9, 16)
    lv.cane_lever(6, 10, bridge_id=2)
    lv.player(1, 25)
    lv.duck(18, 25)
    lv.duck(17, 20)
    lv.duck(2, 15)
    lv.duck(18, 10)
    lv.duck(7, 5)
    lv.enemy(14, 25, "hedge")
    lv.enemy(6, 15, "mush")
    lv.enemy(14, 10, "hornet")
    lv.enemy(10, 5, "hedge")
    levels.append(lv)

    # =========================================================================
    # LEVEL 09: SLUICE CATACOMBS (20x34, Cistern, Rising Water!)
    # Pull-from-wall pressure plate, spike pit, cane lever & rising flood!
    # =========================================================================
    lv = LevelBuilder(9, 34, "SLUICE CATACOMBS", "PULL CRATES ONTO PLATES TO ESCAPE",
                      palette_theme="cistern", stone=True)
    lv.floor_row(32)
    lv.fill_bedrock(33)
    lv.water_line(31)
    # Row 27: spike pit at (10, 27), crate at (7, 26) pushed RIGHT to cross!
    lv.platform(0, 19, 27)
    lv.spike_pit(10, 27)
    lv.ladder(4, 27, 31)
    lv.ladder(16, 27, 31)
    # Row 22: crate against left edge (0, 21) — HOLD FIRE + RIGHT to pull onto Plate 1 at (3, 21)!
    lv.platform(0, 8, 22)
    lv.platform(12, 19, 22)
    lv.bridge(9, 11, 22, bridge_id=1)
    lv.ladder(6, 22, 26)
    # Row 17
    lv.platform(1, 18, 17)
    lv.ladder(15, 17, 21)
    # Row 12
    lv.platform(0, 7, 12)
    lv.platform(11, 19, 12)
    lv.bridge(8, 10, 12, bridge_id=2)
    lv.ladder(4, 12, 16)
    # Row 7
    lv.platform(2, 17, 7)
    lv.ladder(14, 7, 11)
    # Row 3
    lv.platform(5, 14, 3)
    lv.ladder(7, 3, 6)
    # Mechanics & Entities
    lv.oxygen(18, 31)
    lv.crate(7, 26)
    lv.crate(0, 21)                         # against left wall: pull RIGHT onto Plate 1 at (3, 21)!
    lv.pressure_plate(3, 21, bridge_id=1)
    lv.oxygen(2, 16)
    lv.cane_lever(6, 11, bridge_id=2)
    lv.player(2, 31)
    lv.duck(14, 31)
    lv.duck(18, 26)
    lv.duck(18, 21)
    lv.duck(4, 16)
    lv.duck(18, 11)
    lv.duck(5, 6)
    lv.duck(12, 2)
    lv.enemy(10, 31, "mush")
    lv.enemy(13, 26, "hedge")
    lv.enemy(10, 16, "hornet")
    lv.enemy(14, 11, "hedge")
    lv.enemy(10, 6, "hornet")
    lv.enemy(9, 2, "mush")
    levels.append(lv)

    # =========================================================================
    # LEVEL 10: THE GRAND FLOODGATE (20x40, Ziggurat, Rising Water Finale!)
    # Grand finale: rising tide, 2 spike pits, pull-to-plate bridge, lever bridge!
    # =========================================================================
    lv = LevelBuilder(10, 40, "THE GRAND FLOODGATE", "RESCUE ALL DUCKLINGS BEFORE THE FLOOD",
                      palette_theme="ziggurat", stone=True)
    lv.floor_row(38)
    lv.fill_bedrock(39)
    lv.water_line(36)
    # Row 33: spike pit at (9, 33), crate at (12, 32) pushed LEFT into pit!
    lv.platform(0, 19, 33)
    lv.spike_pit(9, 33)
    lv.ladder(16, 33, 37)
    # Row 28: Lever 1 at (7, 27) -> opens Bridge 1!
    lv.platform(0, 9, 28)
    lv.platform(13, 19, 28)
    lv.bridge(10, 12, 28, bridge_id=1)
    lv.ladder(4, 28, 32)
    # Row 23: spike pit at (10, 23), crate at (13, 22) pushed LEFT into pit (10, 23)!
    lv.platform(1, 18, 23)
    lv.spike_pit(10, 23)
    lv.ladder(16, 23, 27)
    # Row 18
    lv.platform(0, 19, 18)
    lv.ladder(5, 18, 22)
    # Row 13: crate against right wall (19, 12) -> pull LEFT onto Plate 2 at (17, 12)!
    lv.platform(0, 8, 13)
    lv.platform(12, 19, 13)
    lv.bridge(9, 11, 13, bridge_id=2)
    lv.ladder(15, 13, 17)
    # Row 8
    lv.platform(2, 17, 8)
    lv.ladder(4, 8, 12)
    # Row 4
    lv.platform(4, 16, 4)
    lv.ladder(13, 4, 7)
    # Mechanics & Entities
    lv.crate(12, 32)
    lv.oxygen(2, 32)
    lv.cane_lever(7, 27, bridge_id=1)
    lv.crate(13, 22)                        # push LEFT into spike pit (10, 23)
    lv.oxygen(17, 22)
    lv.crate(19, 12)                        # against right wall: pull LEFT onto Plate 2 (17, 12)!
    lv.pressure_plate(17, 12, bridge_id=2)
    lv.player(2, 37)
    lv.duck(12, 37)
    lv.duck(3, 32)
    lv.duck(18, 27)
    lv.duck(2, 22)
    lv.duck(17, 17)
    lv.duck(2, 12)
    lv.duck(15, 7)
    lv.duck(7, 3)
    lv.enemy(9, 37, "mush")
    lv.enemy(6, 32, "hedge")
    lv.enemy(7, 22, "hornet")
    lv.enemy(11, 17, "hedge")
    lv.enemy(9, 7, "hornet")
    lv.enemy(10, 3, "hedge")
    levels.append(lv)

    return levels


def load_level_ns(tmx_path: Path) -> SimpleNamespace:
    lv = SimpleNamespace(
        tmx_file=str(tmx_path),
        out_dir=None,
        asm_out=None,
        prefix=None,
        package_out=None,
    )
    ex._parse_header(lv)
    ex._parse_tile_layers(lv)
    ex._parse_object_layers(lv)
    ex._build_gamemap(lv)
    return lv


def solve_level(lv_ns: SimpleNamespace, tmx_name: str) -> int:
    """
    Exact Duck Rescue physics solver (NO jumping!).
    Simulates:
      - Solid platforms, ladders, and exact gravity
      - Pushing crates AND cane-hook pulling crates (Hold Fire + Away!)
      - Pressure plates (held by player OR settled crate) & cane levers toggling bridges
      - Lethal spike pits (safe ONLY when Mia walks on row above a crate filling the pit)
      - Rescuing ALL ducklings
    """
    w, h = lv_ns.width, lv_ns.height

    base_solid = set()
    ladders = set()
    for r in range(h):
        for c in range(w):
            v = lv_ns.gamemap[r * w + c]
            if v == ex.BLOCK_SOLID:
                base_solid.add((c, r))
            elif v == ex.BLOCK_LADDER:
                ladders.add((c, r))

    bridges_by_id: dict[int, list[tuple[int, int]]] = {}
    for b in lv_ns.bridges:
        bid = b.get("bridge_id", 1) or 1
        cells = [(c, b["row_start"]) for c in range(b["col_start"], b["col_end"] + 1)]
        bridges_by_id.setdefault(bid, []).extend(cells)

    plates: list[tuple[int, int, int]] = []
    levers: list[tuple[int, int, int]] = []
    for t in lv_ns.triggers:
        tid = t["id"]
        c0, r0 = t["left"] // 16, t["top"] // 16
        if 1 <= tid <= 7:
            plates.append((c0, r0, tid))
        elif 11 <= tid <= 17:
            levers.append((c0, r0, tid - 10))

    hazards: set[tuple[int, int]] = set()
    for hz in lv_ns.hazards:
        c0, r0 = hz["left"] // 16, hz["top"] // 16
        c1, r1 = (hz["right"] - 1) // 16, (hz["bottom"] - 1) // 16
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                hazards.add((c, r))

    friends = [(f["col"], f["row"]) for f in lv_ns.friends]
    friend_index = {pos: i for i, pos in enumerate(friends)}
    all_friends_mask = (1 << len(friends)) - 1

    start_pos = (lv_ns.player_start["col"], lv_ns.player_start["row"])
    init_crates = tuple(sorted(
        (c, r)
        for r in range(h)
        for c in range(w)
        if lv_ns.gamemap[r * w + c] == ex.BLOCK_PUSH
    ))

    def active_bridge_cells(px, py, crates_set, lever_mask):
        mask = lever_mask
        for pc, pr, bid in plates:
            if (px, py) == (pc, pr) or (pc, pr) in crates_set:
                mask |= (1 << (bid - 1))
        cells = set()
        for bid, bcells in bridges_by_id.items():
            if mask & (1 << (bid - 1)):
                cells.update(bcells)
        return cells

    def settle(px, py, crates_list, lever_mask, fmask):
        crates = list(crates_list)
        crates_set = set(crates)
        for _ in range(h + 2):
            changed = False
            bcells = active_bridge_cells(px, py, crates_set, lever_mask)
            solids = base_solid | bcells

            # Drop unsupported crates
            crates.sort(key=lambda p: -p[1])
            new_crates = []
            occupied = set(crates)
            for cc, cr in crates:
                occupied.remove((cc, cr))
                nr = cr
                while nr + 1 < h and (cc, nr + 1) not in solids and (cc, nr + 1) not in occupied and (cc, nr + 1) != (px, py):
                    nr += 1
                if nr != cr:
                    changed = True
                new_crates.append((cc, nr))
                occupied.add((cc, nr))
            crates = new_crates
            crates_set = occupied

            bcells = active_bridge_cells(px, py, crates_set, lever_mask)
            solids = base_solid | bcells

            if (px, py) in hazards:
                return None
            if (px, py) in friend_index:
                fmask |= (1 << friend_index[(px, py)])

            # Drop unsupported player
            if (px, py) not in ladders and (px, py + 1) not in solids and (px, py + 1) not in ladders and (px, py + 1) not in crates_set:
                while py + 1 < h:
                    py += 1
                    changed = True
                    if (px, py) in hazards:
                        return None
                    if (px, py) in friend_index:
                        fmask |= (1 << friend_index[(px, py)])
                    if (px, py) in ladders or (px, py + 1) in solids or (px, py + 1) in ladders or (px, py + 1) in crates_set:
                        break
                else:
                    return None

            if not changed:
                break

        return (px, py, tuple(sorted(crates)), fmask)

    init_settled = settle(start_pos[0], start_pos[1], init_crates, 0, 0)
    assert init_settled is not None, f"{tmx_name}: Player dies at spawn!"
    px0, py0, cr0, fm0 = init_settled
    start_state = (px0, py0, cr0, 0, fm0)

    def bfs_to(start_st, goal_fn, max_states=200000):
        q = deque([(start_st, 0)])
        seen = {start_st}
        while q:
            st, dist = q.popleft()
            if len(seen) > max_states:
                return None
            px, py, crates, lmask, fmask = st
            crates_set = set(crates)
            bcells = active_bridge_cells(px, py, crates_set, lmask)
            solids = base_solid | bcells

            next_states = []

            # 1. Walk Left/Right, Push Crate Left/Right, AND Cane-Hook Pull Crate Left/Right
            for dc in (-1, 1):
                nc = px + dc
                if not (0 <= nc < w):
                    continue
                if (nc, py) in solids:
                    continue
                if (nc, py) in crates_set:
                    # Push crate
                    bc = nc + dc
                    if 0 <= bc < w and (bc, py) not in solids and (bc, py) not in crates_set:
                        new_crates = [p for p in crates if p != (nc, py)]
                        new_crates.append((bc, py))
                        res = settle(nc, py, new_crates, lmask, fmask)
                        if res is not None:
                            next_states.append((res[0], res[1], res[2], lmask, res[3]))
                else:
                    # Normal walk into (nc, py)
                    res = settle(nc, py, crates, lmask, fmask)
                    if res is not None:
                        next_states.append((res[0], res[1], res[2], lmask, res[3]))
                    # Cane-Hook PULL: if NOT on ladder and crate is behind Mia at (px - dc, py)
                    if (px, py) not in ladders and (px - dc, py) in crates_set:
                        new_crates = [p for p in crates if p != (px - dc, py)]
                        new_crates.append((px, py))
                        res = settle(nc, py, new_crates, lmask, fmask)
                        if res is not None:
                            next_states.append((res[0], res[1], res[2], lmask, res[3]))

            # 2. Climb UP (only on ladder)
            if (px, py) in ladders and py > 0:
                if (px, py - 1) not in solids and (px, py - 1) not in crates_set:
                    res = settle(px, py - 1, crates, lmask, fmask)
                    if res is not None:
                        next_states.append((res[0], res[1], res[2], lmask, res[3]))

            # 3. Climb DOWN
            if py + 1 < h and (px, py + 1) not in solids and (px, py + 1) not in crates_set:
                if (px, py + 1) in ladders or (px, py) in ladders:
                    res = settle(px, py + 1, crates, lmask, fmask)
                    if res is not None:
                        next_states.append((res[0], res[1], res[2], lmask, res[3]))

            # 4. Strike Cane Lever
            for lc, lr, bid in levers:
                if lr == py and abs(lc - px) <= 1:
                    nlmask = lmask ^ (1 << (bid - 1))
                    res = settle(px, py, crates, nlmask, fmask)
                    if res is not None:
                        next_states.append((res[0], res[1], res[2], nlmask, res[3]))

            for nst in next_states:
                if nst in seen:
                    continue
                if goal_fn(nst):
                    return (nst, dist + 1)
                seen.add(nst)
                q.append((nst, dist + 1))
        return None

    cur = start_state
    total_steps = 0
    while cur[4] != all_friends_mask:
        cur_mask = cur[4]
        res = bfs_to(cur, lambda s, cm=cur_mask: (s[4] & ~cm) != 0)
        if res is None:
            missing = [friends[i] for i in range(len(friends)) if not (cur_mask & (1 << i))]
            raise AssertionError(
                f"{tmx_name}: UNSOLVABLE under exact Duck Rescue physics! "
                f"From {cur[:2]} (crates={cur[2]}, levers={cur[3]:#x}), cannot reach remaining ducklings {missing}!"
            )
        cur, d = res
        total_steps += d

    return total_steps


def main():
    levels = build_levels()
    for lv in levels:
        folder = LEVELS_DIR / f"Level_{lv.num:02d}"
        folder.mkdir(parents=True, exist_ok=True)
        tmx_path = folder / f"Level_{lv.num:02d}.tmx"
        tmx_path.write_text(lv.to_tmx(), encoding="utf-8")

        lv_ns = load_level_ns(tmx_path)
        warnings = ex._lint_layout(lv_ns)
        if warnings:
            raise AssertionError(f"Level_{lv.num:02d} lint warnings:\n" + "\n".join(warnings))
        for f in lv_ns.friends:
            assert f["type"] == 3, f"Level_{lv.num:02d}: expected ducklings only, got {f}"
        steps = solve_level(lv_ns, f"Level_{lv.num:02d}")

        ex.export_tmx(str(tmx_path))
        print(
            f"[OK] Level_{lv.num:02d} ({lv.title}): 20x{lv.height}, "
            f"{len(lv_ns.friends)} ducklings, {len(lv_ns.enemies)} enemies, "
            f"0 lint warnings, SOLVED in {steps} exact steps!"
        )

    for n in range(1, 7):
        tmx_path = LEVELS_DIR / f"Level_{n:02d}" / f"Level_{n:02d}.tmx"
        lv_ns = load_level_ns(tmx_path)
        steps = solve_level(lv_ns, f"Level_{n:02d}")
        print(f"[VERIFIED] Classic Level_{n:02d}: SOLVED in {steps} exact steps!")


if __name__ == "__main__":
    main()
