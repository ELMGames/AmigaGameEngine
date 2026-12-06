;==============================================================================
; Auto-generated Level Metadata for Level_08
; Generated from: Level_08.tmx
;==============================================================================

Level_08_MapWidth:        dc.w    20
Level_08_MapHeight:       dc.w    28
Level_08_MapSize:         dc.w    560
Level_08_TileWidth:       dc.w    16
Level_08_TileHeight:      dc.w    16
Level_08_LayerCount:      dc.w    4

;------------------------------------------------------------------------------
; Tilemap Layer Binaries
;------------------------------------------------------------------------------
Level_08_BackgroundMap:
    incbin     "assets/levels/Level_08/Level_08-background.map"
    even

Level_08_SceneryMap = Level_08_BackgroundMap

Level_08_PlatformMap:
    incbin     "assets/levels/Level_08/Level_08-platform.map"
    even

Level_08_LadderMap:
    incbin     "assets/levels/Level_08/Level_08-ladder.map"
    even

Level_08_ForegroundMap:
    incbin     "assets/levels/Level_08/Level_08-foreground.map"
    even

Level_08_WaterMap = 0

;------------------------------------------------------------------------------
; Ordered Tilemap Layer Table (Blit Reference Source for NonDisplayScreen)
; Format: Pointers to each layer's binary map, terminated by 0
; Order: 1. Scenery/Background, 2. Platforms, 3. Ladders, 4. Foreground
;------------------------------------------------------------------------------
Level_08_LayerList:
    dc.l    Level_08_BackgroundMap
    dc.l    Level_08_PlatformMap
    dc.l    Level_08_LadderMap
    dc.l    Level_08_ForegroundMap
    dc.l    0                           ; Null termination

Level_08_CompositeMap:
    incbin     "assets/levels/Level_08/Level_08.map"
    even

;------------------------------------------------------------------------------
; 1D GameMap Binary (20 cols x 28 rows = 560 bytes)
; Format: 1 byte per tile, containing BLOCK_xxx values
;------------------------------------------------------------------------------
Level_08_GameMap:
    incbin     "assets/levels/Level_08/Level_08-gamemap.bin"
    even

;------------------------------------------------------------------------------
; Player Starting Coordinates
;------------------------------------------------------------------------------
Level_08_PlayerStartX:    dc.w    16
Level_08_PlayerStartY:    dc.w    400
Level_08_PlayerCol:       dc.w    1
Level_08_PlayerRow:       dc.w    25
Level_08_PlayerXDec:      dc.w    8
Level_08_PlayerDir:       dc.w    1       ; -1=Left, +1=Right

;------------------------------------------------------------------------------
; Player 2 Starting Coordinates (0 if solo)
;------------------------------------------------------------------------------
Level_08_Player2StartX:   dc.w    0
Level_08_Player2StartY:   dc.w    0
Level_08_Player2Col:      dc.w    0
Level_08_Player2Row:      dc.w    0
Level_08_Player2XDec:     dc.w    0
Level_08_Player2Dir:      dc.w    0       ; -1=Left, +1=Right (0=Solo)

;------------------------------------------------------------------------------
; Enemy Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), PatrolMinX (w), PatrolMaxX (w), Speed (w)
;------------------------------------------------------------------------------
Level_08_EnemyCount:      dc.w    4
Level_08_EnemyList:
    dc.w    3, 10, 5, 160, 80, 64, 192, 1   ; Enemy 1
    dc.w    2, 14, 10, 224, 160, 176, 288, 2   ; Enemy 2
    dc.w    1, 6, 15, 96, 240, 16, 128, 1   ; Enemy 3
    dc.w    3, 14, 25, 224, 400, 176, 288, 1   ; Enemy 4
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Animal Friends Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), Res1 (w), Res2 (w), Res3 (w)
;   Type: 1=DOG1 (Shiba), 2=DOG2 (Puppy), 3=DUCKLING
;------------------------------------------------------------------------------
Level_08_FriendCount:     dc.w    5
Level_08_FriendList:
    dc.w    3, 7, 5, 112, 80, 0, 0, 0   ; Friend 1: DUCKLING
    dc.w    3, 18, 10, 288, 160, 0, 0, 0   ; Friend 2: DUCKLING
    dc.w    3, 2, 15, 32, 240, 0, 0, 0   ; Friend 3: DUCKLING
    dc.w    3, 17, 20, 272, 320, 0, 0, 0   ; Friend 4: DUCKLING
    dc.w    3, 18, 25, 288, 400, 0, 0, 0   ; Friend 5: DUCKLING
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Pushable / Movable Blocks Table
; Format: Col (w), Row (w), SpriteIndex (w), Reserved (w)
;------------------------------------------------------------------------------
Level_08_BlockCount:      dc.w    3
Level_08_BlockList:
    dc.w    12, 15, 18, 0   ; Block 1: CRATE_1
    dc.w    0, 20, 18, 0   ; Block 2: CRATE_2
    dc.w    7, 25, 18, 0   ; Block 3: CRATE_3
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Ladder Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_08_LadderCount:     dc.w    4
Level_08_LadderList:
    dc.w    3, 3, 11, 15   ; Ladder 1 (x=48, y=176, w=16, h=80)
    dc.w    4, 4, 21, 25   ; Ladder 2 (x=64, y=336, w=16, h=80)
    dc.w    13, 13, 6, 10   ; Ladder 3 (x=208, y=96, w=16, h=80)
    dc.w    15, 15, 16, 20   ; Ladder 4 (x=240, y=256, w=16, h=80)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Solid Platform Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_08_SolidCount:      dc.w    15
Level_08_SolidList:
    dc.w    4, 12, 6, 6   ; Solid 1 (x=64, y=96, w=144, h=16)
    dc.w    14, 16, 6, 6   ; Solid 2 (x=224, y=96, w=48, h=16)
    dc.w    0, 2, 11, 11   ; Solid 3 (x=0, y=176, w=48, h=16)
    dc.w    4, 7, 11, 11   ; Solid 4 (x=64, y=176, w=64, h=16)
    dc.w    11, 19, 11, 11   ; Solid 5 (x=176, y=176, w=144, h=16)
    dc.w    1, 8, 16, 16   ; Solid 6 (x=16, y=256, w=128, h=16)
    dc.w    10, 14, 16, 16   ; Solid 7 (x=160, y=256, w=80, h=16)
    dc.w    16, 18, 16, 16   ; Solid 8 (x=256, y=256, w=48, h=16)
    dc.w    9, 9, 17, 17   ; Solid 9 (x=144, y=272, w=16, h=16)
    dc.w    0, 3, 21, 21   ; Solid 10 (x=0, y=336, w=64, h=16)
    dc.w    5, 8, 21, 21   ; Solid 11 (x=80, y=336, w=64, h=16)
    dc.w    12, 19, 21, 21   ; Solid 12 (x=192, y=336, w=128, h=16)
    dc.w    0, 9, 26, 26   ; Solid 13 (x=0, y=416, w=160, h=16)
    dc.w    11, 19, 26, 26   ; Solid 14 (x=176, y=416, w=144, h=16)
    dc.w    0, 19, 27, 27   ; Solid 15 (x=0, y=432, w=320, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Triggers & Level Event Zones
; Format: TriggerID (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_08_TriggerCount:    dc.w    2
Level_08_TriggerList:
    dc.w    1, 32, 320, 48, 336
    dc.w    12, 96, 160, 112, 176
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Hazard Zones
; Format: Damage (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_08_HazardCount:     dc.w    2
Level_08_HazardList:
    dc.w    1, 160, 416, 176, 432
    dc.w    1, 144, 256, 160, 272
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Bridge Zones
; Format: LeftX (w), RightX (w), PlatformRow (w), Reserved (w)
;------------------------------------------------------------------------------
Level_08_BridgeCount:     dc.w    2
Level_08_BridgeList:
    dc.w    144, 192, 21, 1   ; Bridge id=1 (x=144, y=336, w=48, h=16)
    dc.w    128, 176, 11, 2   ; Bridge id=2 (x=128, y=176, w=48, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Oxygen Refills Table
; Format: Col (w), Row (w), PixelX (w), PixelY (w), TileId (w), Reserved (3 words)
;------------------------------------------------------------------------------
Level_08_OxygenCount:     dc.w    0
Level_08_OxygenList:
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Tile Physical Attributes Table (256 bytes)
; Maps tile indices to collision flags: 0=Empty, 1=Solid, 2=Ladder, 3=Hazard, 4=Passthrough
;------------------------------------------------------------------------------
Level_08_TileAttributesTable:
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
Level_08_Palette:
    dc.w    $0000, $01be, $0332, $0fff, $0653, $0974, $0f91, $025c
    dc.w    $0fc2, $0c95, $0953, $0813, $0d12, $0989, $0567, $0ca8
    even

;------------------------------------------------------------------------------
; Level Text Strings
;------------------------------------------------------------------------------
Level_08_TitleStr:
    dc.b    "SMELTER SHAFT",0
    even

Level_08_SubTitleStr:
    dc.b    "HOLD FIRE TO HOOK AND PULL CRATES",0
    even
Level_08_HintStr = Level_08_SubTitleStr

;==============================================================================
; Level Descriptor Definition
; Conforms to LevelDef record structure in include/resources/struct.asm
;==============================================================================
Level_08_Def:
    ; --- Visuals & Audio ---
    dc.l    GameTilesRaw                ; Tileset graphics pointer
    dc.l    GameTilesMsk                ; Tileset mask pointer
    dc.l    Level_08_Palette            ; Palette pointer (16 RGB words)
    dc.l    LevelMod                    ; BGM ProTracker MOD pointer

    ; --- Geometry & Binary Maps ---
    dc.w    20, 28                      ; Map width, height in tiles
    dc.l    Level_08_BackgroundMap      ; Background layer binary pointer (0 if none)
    dc.l    Level_08_PlatformMap        ; Platform layer binary pointer (0 if none)
    dc.l    Level_08_LadderMap          ; Ladder layer binary pointer (0 if none)
    dc.l    Level_08_ForegroundMap      ; Foreground layer binary pointer (0 if none)
    dc.l    0                           ; Water layer binary pointer (0 if none)
    dc.w    4, 0                        ; Number of ordered tile layers, reserved
    dc.l    Level_08_LayerList          ; Ordered layer list pointer (TMX order)
    dc.l    Level_08_GameMap            ; 1D collision GameMap binary pointer

    ; --- Camera Bounds & Margins ---
    dc.w    0, 232                      ; MinCameraY, MaxCameraY
    dc.w    232                         ; InitialCameraY
    dc.w    16, 176                     ; CamMarginTop, CamMarginBottom

    ; --- Player Starts ---
    dc.w    1, 25, 1                    ; Player 1: Col, Row, Facing (+1=Right, -1=Left)
    dc.w    0, 0, 0                     ; Player 2: Col, Row, Facing (0=None/Solo)

    ; --- Entity & Object Lists ---
    dc.l    Level_08_EnemyList          ; Enemy spawn table
    dc.l    Level_08_FriendList         ; Animal friends spawn table
    dc.l    Level_08_BlockList          ; Pushable blocks table
    dc.l    Level_08_LadderList         ; Ladder zones table
    dc.l    Level_08_SolidList          ; Solid platform zones table
    dc.l    Level_08_TriggerList        ; Triggers / switches table
    dc.l    Level_08_HazardList         ; Hazard zones table
    dc.l    Level_08_BridgeList         ; Bridge zones table
    dc.l    Level_08_OxygenList         ; Oxygen refills table

    ; --- Banner Text ---
    dc.l    Level_08_TitleStr           ; Null-terminated title string
    dc.l    Level_08_SubTitleStr        ; Null-terminated subtitle string
    even

