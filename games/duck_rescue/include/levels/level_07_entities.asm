;==============================================================================
; Auto-generated Level Metadata for Level_07
; Generated from: Level_07.tmx
;==============================================================================

Level_07_MapWidth:        dc.w    20
Level_07_MapHeight:       dc.w    22
Level_07_MapSize:         dc.w    440
Level_07_TileWidth:       dc.w    16
Level_07_TileHeight:      dc.w    16
Level_07_LayerCount:      dc.w    4

;------------------------------------------------------------------------------
; Tilemap Layer Binaries
;------------------------------------------------------------------------------
Level_07_BackgroundMap:
    incbin     "assets/levels/Level_07/Level_07-background.map"
    even

Level_07_SceneryMap = Level_07_BackgroundMap

Level_07_PlatformMap:
    incbin     "assets/levels/Level_07/Level_07-platform.map"
    even

Level_07_LadderMap:
    incbin     "assets/levels/Level_07/Level_07-ladder.map"
    even

Level_07_ForegroundMap:
    incbin     "assets/levels/Level_07/Level_07-foreground.map"
    even

Level_07_WaterMap = 0

;------------------------------------------------------------------------------
; Ordered Tilemap Layer Table (Blit Reference Source for NonDisplayScreen)
; Format: Pointers to each layer's binary map, terminated by 0
; Order: 1. Scenery/Background, 2. Platforms, 3. Ladders, 4. Foreground
;------------------------------------------------------------------------------
Level_07_LayerList:
    dc.l    Level_07_BackgroundMap
    dc.l    Level_07_PlatformMap
    dc.l    Level_07_LadderMap
    dc.l    Level_07_ForegroundMap
    dc.l    0                           ; Null termination

Level_07_CompositeMap:
    incbin     "assets/levels/Level_07/Level_07.map"
    even

;------------------------------------------------------------------------------
; 1D GameMap Binary (20 cols x 22 rows = 440 bytes)
; Format: 1 byte per tile, containing BLOCK_xxx values
;------------------------------------------------------------------------------
Level_07_GameMap:
    incbin     "assets/levels/Level_07/Level_07-gamemap.bin"
    even

;------------------------------------------------------------------------------
; Player Starting Coordinates
;------------------------------------------------------------------------------
Level_07_PlayerStartX:    dc.w    16
Level_07_PlayerStartY:    dc.w    304
Level_07_PlayerCol:       dc.w    1
Level_07_PlayerRow:       dc.w    19
Level_07_PlayerXDec:      dc.w    8
Level_07_PlayerDir:       dc.w    1       ; -1=Left, +1=Right

;------------------------------------------------------------------------------
; Player 2 Starting Coordinates (0 if solo)
;------------------------------------------------------------------------------
Level_07_Player2StartX:   dc.w    0
Level_07_Player2StartY:   dc.w    0
Level_07_Player2Col:      dc.w    0
Level_07_Player2Row:      dc.w    0
Level_07_Player2XDec:     dc.w    0
Level_07_Player2Dir:      dc.w    0       ; -1=Left, +1=Right (0=Solo)

;------------------------------------------------------------------------------
; Enemy Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), PatrolMinX (w), PatrolMaxX (w), Speed (w)
;------------------------------------------------------------------------------
Level_07_EnemyCount:      dc.w    3
Level_07_EnemyList:
    dc.w    3, 8, 4, 128, 64, 96, 224, 1   ; Enemy 1
    dc.w    2, 13, 9, 208, 144, 192, 288, 2   ; Enemy 2
    dc.w    1, 12, 19, 192, 304, 0, 288, 1   ; Enemy 3
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Animal Friends Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), Res1 (w), Res2 (w), Res3 (w)
;   Type: 1=DOG1 (Shiba), 2=DOG2 (Puppy), 3=DUCKLING
;------------------------------------------------------------------------------
Level_07_FriendCount:     dc.w    4
Level_07_FriendList:
    dc.w    3, 10, 4, 160, 64, 0, 0, 0   ; Friend 1: DUCKLING
    dc.w    3, 2, 9, 32, 144, 0, 0, 0   ; Friend 2: DUCKLING
    dc.w    3, 18, 14, 288, 224, 0, 0, 0   ; Friend 3: DUCKLING
    dc.w    3, 17, 19, 272, 304, 0, 0, 0   ; Friend 4: DUCKLING
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Pushable / Movable Blocks Table
; Format: Col (w), Row (w), SpriteIndex (w), Reserved (w)
;------------------------------------------------------------------------------
Level_07_BlockCount:      dc.w    1
Level_07_BlockList:
    dc.w    5, 14, 18, 0   ; Block 1: CRATE_1
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Ladder Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_07_LadderCount:     dc.w    4
Level_07_LadderList:
    dc.w    5, 5, 5, 9   ; Ladder 1 (x=80, y=80, w=16, h=80)
    dc.w    7, 7, 15, 19   ; Ladder 2 (x=112, y=240, w=16, h=80)
    dc.w    11, 11, 10, 14   ; Ladder 3 (x=176, y=160, w=16, h=80)
    dc.w    15, 15, 5, 9   ; Ladder 4 (x=240, y=80, w=16, h=80)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Solid Platform Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_07_SolidCount:      dc.w    10
Level_07_SolidList:
    dc.w    2, 4, 5, 5   ; Solid 1 (x=32, y=80, w=48, h=16)
    dc.w    6, 14, 5, 5   ; Solid 2 (x=96, y=80, w=144, h=16)
    dc.w    16, 17, 5, 5   ; Solid 3 (x=256, y=80, w=32, h=16)
    dc.w    0, 7, 10, 10   ; Solid 4 (x=0, y=160, w=128, h=16)
    dc.w    12, 19, 10, 10   ; Solid 5 (x=192, y=160, w=128, h=16)
    dc.w    0, 6, 15, 15   ; Solid 6 (x=0, y=240, w=112, h=16)
    dc.w    8, 12, 15, 15   ; Solid 7 (x=128, y=240, w=80, h=16)
    dc.w    16, 19, 15, 15   ; Solid 8 (x=256, y=240, w=64, h=16)
    dc.w    0, 19, 20, 20   ; Solid 9 (x=0, y=320, w=320, h=16)
    dc.w    0, 19, 21, 21   ; Solid 10 (x=0, y=336, w=320, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Triggers & Level Event Zones
; Format: TriggerID (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_07_TriggerCount:    dc.w    2
Level_07_TriggerList:
    dc.w    1, 32, 224, 48, 240
    dc.w    12, 256, 144, 272, 160
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Hazard Zones
; Format: Damage (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_07_HazardCount:     dc.w    0
Level_07_HazardList:
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Bridge Zones
; Format: LeftX (w), RightX (w), PlatformRow (w), Reserved (w)
;------------------------------------------------------------------------------
Level_07_BridgeCount:     dc.w    2
Level_07_BridgeList:
    dc.w    208, 256, 15, 1   ; Bridge id=1 (x=208, y=240, w=48, h=16)
    dc.w    128, 176, 10, 2   ; Bridge id=2 (x=128, y=160, w=48, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Oxygen Refills Table
; Format: Col (w), Row (w), PixelX (w), PixelY (w), TileId (w), Reserved (3 words)
;------------------------------------------------------------------------------
Level_07_OxygenCount:     dc.w    0
Level_07_OxygenList:
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Tile Physical Attributes Table (256 bytes)
; Maps tile indices to collision flags: 0=Empty, 1=Solid, 2=Ladder, 3=Hazard, 4=Passthrough
;------------------------------------------------------------------------------
Level_07_TileAttributesTable:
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
Level_07_Palette:
    dc.w    $0000, $01be, $0332, $0fff, $0274, $0193, $0f91, $025c
    dc.w    $0fc2, $0da6, $0b74, $0813, $0d12, $089b, $0177, $0ca8
    even

;------------------------------------------------------------------------------
; Level Text Strings
;------------------------------------------------------------------------------
Level_07_TitleStr:
    dc.b    "ORCHARD SWITCHYARD",0
    even

Level_07_SubTitleStr:
    dc.b    "WEIGH PLATES AND HIT LEVERS",0
    even
Level_07_HintStr = Level_07_SubTitleStr

;==============================================================================
; Level Descriptor Definition
; Conforms to LevelDef record structure in include/resources/struct.asm
;==============================================================================
Level_07_Def:
    ; --- Visuals & Audio ---
    dc.l    GameTilesRaw                ; Tileset graphics pointer
    dc.l    GameTilesMsk                ; Tileset mask pointer
    dc.l    Level_07_Palette            ; Palette pointer (16 RGB words)
    dc.l    LevelMod                    ; BGM ProTracker MOD pointer

    ; --- Geometry & Binary Maps ---
    dc.w    20, 22                      ; Map width, height in tiles
    dc.l    Level_07_BackgroundMap      ; Background layer binary pointer (0 if none)
    dc.l    Level_07_PlatformMap        ; Platform layer binary pointer (0 if none)
    dc.l    Level_07_LadderMap          ; Ladder layer binary pointer (0 if none)
    dc.l    Level_07_ForegroundMap      ; Foreground layer binary pointer (0 if none)
    dc.l    0                           ; Water layer binary pointer (0 if none)
    dc.w    4, 0                        ; Number of ordered tile layers, reserved
    dc.l    Level_07_LayerList          ; Ordered layer list pointer (TMX order)
    dc.l    Level_07_GameMap            ; 1D collision GameMap binary pointer

    ; --- Camera Bounds & Margins ---
    dc.w    0, 136                      ; MinCameraY, MaxCameraY
    dc.w    136                         ; InitialCameraY
    dc.w    16, 176                     ; CamMarginTop, CamMarginBottom

    ; --- Player Starts ---
    dc.w    1, 19, 1                    ; Player 1: Col, Row, Facing (+1=Right, -1=Left)
    dc.w    0, 0, 0                     ; Player 2: Col, Row, Facing (0=None/Solo)

    ; --- Entity & Object Lists ---
    dc.l    Level_07_EnemyList          ; Enemy spawn table
    dc.l    Level_07_FriendList         ; Animal friends spawn table
    dc.l    Level_07_BlockList          ; Pushable blocks table
    dc.l    Level_07_LadderList         ; Ladder zones table
    dc.l    Level_07_SolidList          ; Solid platform zones table
    dc.l    Level_07_TriggerList        ; Triggers / switches table
    dc.l    Level_07_HazardList         ; Hazard zones table
    dc.l    Level_07_BridgeList         ; Bridge zones table
    dc.l    Level_07_OxygenList         ; Oxygen refills table

    ; --- Banner Text ---
    dc.l    Level_07_TitleStr           ; Null-terminated title string
    dc.l    Level_07_SubTitleStr        ; Null-terminated subtitle string
    even

