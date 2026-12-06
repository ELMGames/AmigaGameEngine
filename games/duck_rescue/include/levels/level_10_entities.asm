;==============================================================================
; Auto-generated Level Metadata for Level_10
; Generated from: Level_10.tmx
;==============================================================================

Level_10_MapWidth:        dc.w    20
Level_10_MapHeight:       dc.w    40
Level_10_MapSize:         dc.w    800
Level_10_TileWidth:       dc.w    16
Level_10_TileHeight:      dc.w    16
Level_10_LayerCount:      dc.w    4

;------------------------------------------------------------------------------
; Tilemap Layer Binaries
;------------------------------------------------------------------------------
Level_10_BackgroundMap:
    incbin     "assets/levels/Level_10/Level_10-background.map"
    even

Level_10_SceneryMap = Level_10_BackgroundMap

Level_10_PlatformMap:
    incbin     "assets/levels/Level_10/Level_10-platform.map"
    even

Level_10_LadderMap:
    incbin     "assets/levels/Level_10/Level_10-ladder.map"
    even

Level_10_ForegroundMap:
    incbin     "assets/levels/Level_10/Level_10-foreground.map"
    even

Level_10_WaterMap:
    incbin     "assets/levels/Level_10/Level_10-water.map"
    even

;------------------------------------------------------------------------------
; Ordered Tilemap Layer Table (Blit Reference Source for NonDisplayScreen)
; Format: Pointers to each layer's binary map, terminated by 0
; Order: 1. Scenery/Background, 2. Platforms, 3. Ladders, 4. Foreground
;------------------------------------------------------------------------------
Level_10_LayerList:
    dc.l    Level_10_BackgroundMap
    dc.l    Level_10_PlatformMap
    dc.l    Level_10_LadderMap
    dc.l    Level_10_ForegroundMap
    dc.l    0                           ; Null termination

Level_10_CompositeMap:
    incbin     "assets/levels/Level_10/Level_10.map"
    even

;------------------------------------------------------------------------------
; 1D GameMap Binary (20 cols x 40 rows = 800 bytes)
; Format: 1 byte per tile, containing BLOCK_xxx values
;------------------------------------------------------------------------------
Level_10_GameMap:
    incbin     "assets/levels/Level_10/Level_10-gamemap.bin"
    even

;------------------------------------------------------------------------------
; Player Starting Coordinates
;------------------------------------------------------------------------------
Level_10_PlayerStartX:    dc.w    32
Level_10_PlayerStartY:    dc.w    592
Level_10_PlayerCol:       dc.w    2
Level_10_PlayerRow:       dc.w    37
Level_10_PlayerXDec:      dc.w    8
Level_10_PlayerDir:       dc.w    1       ; -1=Left, +1=Right

;------------------------------------------------------------------------------
; Player 2 Starting Coordinates (0 if solo)
;------------------------------------------------------------------------------
Level_10_Player2StartX:   dc.w    0
Level_10_Player2StartY:   dc.w    0
Level_10_Player2Col:      dc.w    0
Level_10_Player2Row:      dc.w    0
Level_10_Player2XDec:     dc.w    0
Level_10_Player2Dir:      dc.w    0       ; -1=Left, +1=Right (0=Solo)

;------------------------------------------------------------------------------
; Enemy Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), PatrolMinX (w), PatrolMaxX (w), Speed (w)
;------------------------------------------------------------------------------
Level_10_EnemyCount:      dc.w    6
Level_10_EnemyList:
    dc.w    3, 10, 3, 160, 48, 64, 192, 1   ; Enemy 1
    dc.w    2, 9, 7, 144, 112, 80, 272, 2   ; Enemy 2
    dc.w    3, 11, 17, 176, 272, 96, 288, 1   ; Enemy 3
    dc.w    2, 7, 22, 112, 352, 16, 144, 2   ; Enemy 4
    dc.w    3, 6, 32, 96, 512, 0, 128, 1   ; Enemy 5
    dc.w    1, 9, 37, 144, 592, 0, 288, 1   ; Enemy 6
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Animal Friends Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), Res1 (w), Res2 (w), Res3 (w)
;   Type: 1=DOG1 (Shiba), 2=DOG2 (Puppy), 3=DUCKLING
;------------------------------------------------------------------------------
Level_10_FriendCount:     dc.w    8
Level_10_FriendList:
    dc.w    3, 7, 3, 112, 48, 0, 0, 0   ; Friend 1: DUCKLING
    dc.w    3, 15, 7, 240, 112, 0, 0, 0   ; Friend 2: DUCKLING
    dc.w    3, 2, 12, 32, 192, 0, 0, 0   ; Friend 3: DUCKLING
    dc.w    3, 17, 17, 272, 272, 0, 0, 0   ; Friend 4: DUCKLING
    dc.w    3, 2, 22, 32, 352, 0, 0, 0   ; Friend 5: DUCKLING
    dc.w    3, 18, 27, 288, 432, 0, 0, 0   ; Friend 6: DUCKLING
    dc.w    3, 3, 32, 48, 512, 0, 0, 0   ; Friend 7: DUCKLING
    dc.w    3, 12, 37, 192, 592, 0, 0, 0   ; Friend 8: DUCKLING
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Pushable / Movable Blocks Table
; Format: Col (w), Row (w), SpriteIndex (w), Reserved (w)
;------------------------------------------------------------------------------
Level_10_BlockCount:      dc.w    3
Level_10_BlockList:
    dc.w    19, 12, 18, 0   ; Block 1: CRATE_1
    dc.w    13, 22, 18, 0   ; Block 2: CRATE_2
    dc.w    12, 32, 18, 0   ; Block 3: CRATE_3
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Ladder Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_10_LadderCount:     dc.w    7
Level_10_LadderList:
    dc.w    4, 4, 8, 12   ; Ladder 1 (x=64, y=128, w=16, h=80)
    dc.w    4, 4, 28, 32   ; Ladder 2 (x=64, y=448, w=16, h=80)
    dc.w    5, 5, 18, 22   ; Ladder 3 (x=80, y=288, w=16, h=80)
    dc.w    13, 13, 4, 7   ; Ladder 4 (x=208, y=64, w=16, h=64)
    dc.w    15, 15, 13, 17   ; Ladder 5 (x=240, y=208, w=16, h=80)
    dc.w    16, 16, 23, 27   ; Ladder 6 (x=256, y=368, w=16, h=80)
    dc.w    16, 16, 33, 37   ; Ladder 7 (x=256, y=528, w=16, h=80)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Solid Platform Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_10_SolidCount:      dc.w    22
Level_10_SolidList:
    dc.w    4, 12, 4, 4   ; Solid 1 (x=64, y=64, w=144, h=16)
    dc.w    14, 16, 4, 4   ; Solid 2 (x=224, y=64, w=48, h=16)
    dc.w    2, 3, 8, 8   ; Solid 3 (x=32, y=128, w=32, h=16)
    dc.w    5, 17, 8, 8   ; Solid 4 (x=80, y=128, w=208, h=16)
    dc.w    0, 8, 13, 13   ; Solid 5 (x=0, y=208, w=144, h=16)
    dc.w    12, 14, 13, 13   ; Solid 6 (x=192, y=208, w=48, h=16)
    dc.w    16, 19, 13, 13   ; Solid 7 (x=256, y=208, w=64, h=16)
    dc.w    0, 4, 18, 18   ; Solid 8 (x=0, y=288, w=80, h=16)
    dc.w    6, 19, 18, 18   ; Solid 9 (x=96, y=288, w=224, h=16)
    dc.w    1, 9, 23, 23   ; Solid 10 (x=16, y=368, w=144, h=16)
    dc.w    11, 15, 23, 23   ; Solid 11 (x=176, y=368, w=80, h=16)
    dc.w    17, 18, 23, 23   ; Solid 12 (x=272, y=368, w=32, h=16)
    dc.w    10, 10, 24, 24   ; Solid 13 (x=160, y=384, w=16, h=16)
    dc.w    0, 3, 28, 28   ; Solid 14 (x=0, y=448, w=64, h=16)
    dc.w    5, 9, 28, 28   ; Solid 15 (x=80, y=448, w=80, h=16)
    dc.w    13, 19, 28, 28   ; Solid 16 (x=208, y=448, w=112, h=16)
    dc.w    0, 8, 33, 33   ; Solid 17 (x=0, y=528, w=144, h=16)
    dc.w    10, 15, 33, 33   ; Solid 18 (x=160, y=528, w=96, h=16)
    dc.w    17, 19, 33, 33   ; Solid 19 (x=272, y=528, w=48, h=16)
    dc.w    9, 9, 34, 34   ; Solid 20 (x=144, y=544, w=16, h=16)
    dc.w    0, 19, 38, 38   ; Solid 21 (x=0, y=608, w=320, h=16)
    dc.w    0, 19, 39, 39   ; Solid 22 (x=0, y=624, w=320, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Triggers & Level Event Zones
; Format: TriggerID (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_10_TriggerCount:    dc.w    2
Level_10_TriggerList:
    dc.w    11, 112, 432, 128, 448
    dc.w    2, 272, 192, 288, 208
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Hazard Zones
; Format: Damage (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_10_HazardCount:     dc.w    2
Level_10_HazardList:
    dc.w    1, 144, 528, 160, 544
    dc.w    1, 160, 368, 176, 384
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Bridge Zones
; Format: LeftX (w), RightX (w), PlatformRow (w), Reserved (w)
;------------------------------------------------------------------------------
Level_10_BridgeCount:     dc.w    2
Level_10_BridgeList:
    dc.w    160, 208, 28, 1   ; Bridge id=1 (x=160, y=448, w=48, h=16)
    dc.w    144, 192, 13, 2   ; Bridge id=2 (x=144, y=208, w=48, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Oxygen Refills Table
; Format: Col (w), Row (w), PixelX (w), PixelY (w), TileId (w), Reserved (3 words)
;------------------------------------------------------------------------------
Level_10_OxygenCount:     dc.w    2
Level_10_OxygenList:
    dc.w    17, 22, 272, 352, 46, 0, 0, 0   ; Oxygen Refill 1
    dc.w    2, 32, 32, 512, 46, 0, 0, 0   ; Oxygen Refill 2
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Tile Physical Attributes Table (256 bytes)
; Maps tile indices to collision flags: 0=Empty, 1=Solid, 2=Ladder, 3=Hazard, 4=Passthrough
;------------------------------------------------------------------------------
Level_10_TileAttributesTable:
    ; Index 00: Empty space
    dc.b    ATTR_EMPTY
    dc.b    ATTR_LADDER, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID
    dc.b    ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID, ATTR_SOLID
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    dc.b    ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY, ATTR_EMPTY
    even

;------------------------------------------------------------------------------
; 16-Color OCS Level Palette
; Format: 16 words (RGB444: 0x0RGB)
;------------------------------------------------------------------------------
Level_10_Palette:
    dc.w    $0000, $01be, $0332, $0fff, $0437, $065a, $0f91, $033b
    dc.w    $0fc2, $0db8, $0968, $0813, $0d12, $0a8c, $0379, $0ca8
    even

;------------------------------------------------------------------------------
; Level Text Strings
;------------------------------------------------------------------------------
Level_10_TitleStr:
    dc.b    "THE GRAND FLOODGATE",0
    even

Level_10_SubTitleStr:
    dc.b    "RESCUE ALL DUCKLINGS BEFORE THE FLOOD",0
    even
Level_10_HintStr = Level_10_SubTitleStr

;==============================================================================
; Level Descriptor Definition
; Conforms to LevelDef record structure in include/resources/struct.asm
;==============================================================================
Level_10_Def:
    ; --- Visuals & Audio ---
    dc.l    GameTilesRaw                ; Tileset graphics pointer
    dc.l    GameTilesMsk                ; Tileset mask pointer
    dc.l    Level_10_Palette            ; Palette pointer (16 RGB words)
    dc.l    LevelMod                    ; BGM ProTracker MOD pointer

    ; --- Geometry & Binary Maps ---
    dc.w    20, 40                      ; Map width, height in tiles
    dc.l    Level_10_BackgroundMap      ; Background layer binary pointer (0 if none)
    dc.l    Level_10_PlatformMap        ; Platform layer binary pointer (0 if none)
    dc.l    Level_10_LadderMap          ; Ladder layer binary pointer (0 if none)
    dc.l    Level_10_ForegroundMap      ; Foreground layer binary pointer (0 if none)
    dc.l    Level_10_WaterMap           ; Water layer binary pointer (0 if none)
    dc.w    4, 0                        ; Number of ordered tile layers, reserved
    dc.l    Level_10_LayerList          ; Ordered layer list pointer (TMX order)
    dc.l    Level_10_GameMap            ; 1D collision GameMap binary pointer

    ; --- Camera Bounds & Margins ---
    dc.w    0, 424                      ; MinCameraY, MaxCameraY
    dc.w    424                         ; InitialCameraY
    dc.w    16, 176                     ; CamMarginTop, CamMarginBottom

    ; --- Player Starts ---
    dc.w    2, 37, 1                    ; Player 1: Col, Row, Facing (+1=Right, -1=Left)
    dc.w    0, 0, 0                     ; Player 2: Col, Row, Facing (0=None/Solo)

    ; --- Entity & Object Lists ---
    dc.l    Level_10_EnemyList          ; Enemy spawn table
    dc.l    Level_10_FriendList         ; Animal friends spawn table
    dc.l    Level_10_BlockList          ; Pushable blocks table
    dc.l    Level_10_LadderList         ; Ladder zones table
    dc.l    Level_10_SolidList          ; Solid platform zones table
    dc.l    Level_10_TriggerList        ; Triggers / switches table
    dc.l    Level_10_HazardList         ; Hazard zones table
    dc.l    Level_10_BridgeList         ; Bridge zones table
    dc.l    Level_10_OxygenList         ; Oxygen refills table

    ; --- Banner Text ---
    dc.l    Level_10_TitleStr           ; Null-terminated title string
    dc.l    Level_10_SubTitleStr        ; Null-terminated subtitle string
    even

