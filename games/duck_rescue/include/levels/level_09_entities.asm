;==============================================================================
; Auto-generated Level Metadata for Level_09
; Generated from: Level_09.tmx
;==============================================================================

Level_09_MapWidth:        dc.w    20
Level_09_MapHeight:       dc.w    34
Level_09_MapSize:         dc.w    680
Level_09_TileWidth:       dc.w    16
Level_09_TileHeight:      dc.w    16
Level_09_LayerCount:      dc.w    4

;------------------------------------------------------------------------------
; Tilemap Layer Binaries
;------------------------------------------------------------------------------
Level_09_BackgroundMap:
    incbin     "assets/levels/Level_09/Level_09-background.map"
    even

Level_09_SceneryMap = Level_09_BackgroundMap

Level_09_PlatformMap:
    incbin     "assets/levels/Level_09/Level_09-platform.map"
    even

Level_09_LadderMap:
    incbin     "assets/levels/Level_09/Level_09-ladder.map"
    even

Level_09_ForegroundMap:
    incbin     "assets/levels/Level_09/Level_09-foreground.map"
    even

Level_09_WaterMap:
    incbin     "assets/levels/Level_09/Level_09-water.map"
    even

;------------------------------------------------------------------------------
; Ordered Tilemap Layer Table (Blit Reference Source for NonDisplayScreen)
; Format: Pointers to each layer's binary map, terminated by 0
; Order: 1. Scenery/Background, 2. Platforms, 3. Ladders, 4. Foreground
;------------------------------------------------------------------------------
Level_09_LayerList:
    dc.l    Level_09_BackgroundMap
    dc.l    Level_09_PlatformMap
    dc.l    Level_09_LadderMap
    dc.l    Level_09_ForegroundMap
    dc.l    0                           ; Null termination

Level_09_CompositeMap:
    incbin     "assets/levels/Level_09/Level_09.map"
    even

;------------------------------------------------------------------------------
; 1D GameMap Binary (20 cols x 34 rows = 680 bytes)
; Format: 1 byte per tile, containing BLOCK_xxx values
;------------------------------------------------------------------------------
Level_09_GameMap:
    incbin     "assets/levels/Level_09/Level_09-gamemap.bin"
    even

;------------------------------------------------------------------------------
; Player Starting Coordinates
;------------------------------------------------------------------------------
Level_09_PlayerStartX:    dc.w    32
Level_09_PlayerStartY:    dc.w    496
Level_09_PlayerCol:       dc.w    2
Level_09_PlayerRow:       dc.w    31
Level_09_PlayerXDec:      dc.w    8
Level_09_PlayerDir:       dc.w    1       ; -1=Left, +1=Right

;------------------------------------------------------------------------------
; Player 2 Starting Coordinates (0 if solo)
;------------------------------------------------------------------------------
Level_09_Player2StartX:   dc.w    0
Level_09_Player2StartY:   dc.w    0
Level_09_Player2Col:      dc.w    0
Level_09_Player2Row:      dc.w    0
Level_09_Player2XDec:     dc.w    0
Level_09_Player2Dir:      dc.w    0       ; -1=Left, +1=Right (0=Solo)

;------------------------------------------------------------------------------
; Enemy Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), PatrolMinX (w), PatrolMaxX (w), Speed (w)
;------------------------------------------------------------------------------
Level_09_EnemyCount:      dc.w    6
Level_09_EnemyList:
    dc.w    1, 9, 2, 144, 32, 128, 224, 1   ; Enemy 1
    dc.w    2, 10, 6, 160, 96, 32, 208, 2   ; Enemy 2
    dc.w    3, 14, 11, 224, 176, 176, 288, 1   ; Enemy 3
    dc.w    2, 10, 16, 160, 256, 16, 224, 2   ; Enemy 4
    dc.w    3, 13, 26, 208, 416, 176, 240, 1   ; Enemy 5
    dc.w    1, 10, 31, 160, 496, 0, 288, 1   ; Enemy 6
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Animal Friends Spawn Table
; Format: Type (w), Col (w), Row (w), SpawnX (w), SpawnY (w), Res1 (w), Res2 (w), Res3 (w)
;   Type: 1=DOG1 (Shiba), 2=DOG2 (Puppy), 3=DUCKLING
;------------------------------------------------------------------------------
Level_09_FriendCount:     dc.w    7
Level_09_FriendList:
    dc.w    3, 12, 2, 192, 32, 0, 0, 0   ; Friend 1: DUCKLING
    dc.w    3, 5, 6, 80, 96, 0, 0, 0   ; Friend 2: DUCKLING
    dc.w    3, 18, 11, 288, 176, 0, 0, 0   ; Friend 3: DUCKLING
    dc.w    3, 4, 16, 64, 256, 0, 0, 0   ; Friend 4: DUCKLING
    dc.w    3, 18, 21, 288, 336, 0, 0, 0   ; Friend 5: DUCKLING
    dc.w    3, 18, 26, 288, 416, 0, 0, 0   ; Friend 6: DUCKLING
    dc.w    3, 14, 31, 224, 496, 0, 0, 0   ; Friend 7: DUCKLING
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Pushable / Movable Blocks Table
; Format: Col (w), Row (w), SpriteIndex (w), Reserved (w)
;------------------------------------------------------------------------------
Level_09_BlockCount:      dc.w    2
Level_09_BlockList:
    dc.w    0, 21, 18, 0   ; Block 1: CRATE_1
    dc.w    7, 26, 18, 0   ; Block 2: CRATE_2
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Ladder Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_09_LadderCount:     dc.w    7
Level_09_LadderList:
    dc.w    4, 4, 12, 16   ; Ladder 1 (x=64, y=192, w=16, h=80)
    dc.w    4, 4, 27, 31   ; Ladder 2 (x=64, y=432, w=16, h=80)
    dc.w    6, 6, 22, 26   ; Ladder 3 (x=96, y=352, w=16, h=80)
    dc.w    7, 7, 3, 6   ; Ladder 4 (x=112, y=48, w=16, h=64)
    dc.w    14, 14, 7, 11   ; Ladder 5 (x=224, y=112, w=16, h=80)
    dc.w    15, 15, 17, 21   ; Ladder 6 (x=240, y=272, w=16, h=80)
    dc.w    16, 16, 27, 31   ; Ladder 7 (x=256, y=432, w=16, h=80)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Solid Platform Zones
; Format: ColStart (w), ColEnd (w), RowStart (w), RowEnd (w)
;------------------------------------------------------------------------------
Level_09_SolidCount:      dc.w    19
Level_09_SolidList:
    dc.w    5, 6, 3, 3   ; Solid 1 (x=80, y=48, w=32, h=16)
    dc.w    8, 14, 3, 3   ; Solid 2 (x=128, y=48, w=112, h=16)
    dc.w    2, 13, 7, 7   ; Solid 3 (x=32, y=112, w=192, h=16)
    dc.w    15, 17, 7, 7   ; Solid 4 (x=240, y=112, w=48, h=16)
    dc.w    0, 3, 12, 12   ; Solid 5 (x=0, y=192, w=64, h=16)
    dc.w    5, 7, 12, 12   ; Solid 6 (x=80, y=192, w=48, h=16)
    dc.w    11, 19, 12, 12   ; Solid 7 (x=176, y=192, w=144, h=16)
    dc.w    1, 14, 17, 17   ; Solid 8 (x=16, y=272, w=224, h=16)
    dc.w    16, 18, 17, 17   ; Solid 9 (x=256, y=272, w=48, h=16)
    dc.w    0, 5, 22, 22   ; Solid 10 (x=0, y=352, w=96, h=16)
    dc.w    7, 8, 22, 22   ; Solid 11 (x=112, y=352, w=32, h=16)
    dc.w    12, 19, 22, 22   ; Solid 12 (x=192, y=352, w=128, h=16)
    dc.w    0, 3, 27, 27   ; Solid 13 (x=0, y=432, w=64, h=16)
    dc.w    5, 9, 27, 27   ; Solid 14 (x=80, y=432, w=80, h=16)
    dc.w    11, 15, 27, 27   ; Solid 15 (x=176, y=432, w=80, h=16)
    dc.w    17, 19, 27, 27   ; Solid 16 (x=272, y=432, w=48, h=16)
    dc.w    10, 10, 28, 28   ; Solid 17 (x=160, y=448, w=16, h=16)
    dc.w    0, 19, 32, 32   ; Solid 18 (x=0, y=512, w=320, h=16)
    dc.w    0, 19, 33, 33   ; Solid 19 (x=0, y=528, w=320, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Triggers & Level Event Zones
; Format: TriggerID (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_09_TriggerCount:    dc.w    2
Level_09_TriggerList:
    dc.w    1, 48, 336, 64, 352
    dc.w    12, 96, 176, 112, 192
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Hazard Zones
; Format: Damage (w), Left (w), Top (w), Right (w), Bottom (w)
;------------------------------------------------------------------------------
Level_09_HazardCount:     dc.w    1
Level_09_HazardList:
    dc.w    1, 160, 432, 176, 448
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Bridge Zones
; Format: LeftX (w), RightX (w), PlatformRow (w), Reserved (w)
;------------------------------------------------------------------------------
Level_09_BridgeCount:     dc.w    2
Level_09_BridgeList:
    dc.w    144, 192, 22, 1   ; Bridge id=1 (x=144, y=352, w=48, h=16)
    dc.w    128, 176, 12, 2   ; Bridge id=2 (x=128, y=192, w=48, h=16)
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Oxygen Refills Table
; Format: Col (w), Row (w), PixelX (w), PixelY (w), TileId (w), Reserved (3 words)
;------------------------------------------------------------------------------
Level_09_OxygenCount:     dc.w    2
Level_09_OxygenList:
    dc.w    2, 16, 32, 256, 46, 0, 0, 0   ; Oxygen Refill 1
    dc.w    18, 31, 288, 496, 46, 0, 0, 0   ; Oxygen Refill 2
    dc.w    $ffff                       ; End of list marker

;------------------------------------------------------------------------------
; Tile Physical Attributes Table (256 bytes)
; Maps tile indices to collision flags: 0=Empty, 1=Solid, 2=Ladder, 3=Hazard, 4=Passthrough
;------------------------------------------------------------------------------
Level_09_TileAttributesTable:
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
Level_09_Palette:
    dc.w    $0000, $01be, $0332, $0fff, $0166, $0297, $0f91, $014a
    dc.w    $0fc2, $0aba, $0689, $0813, $0d12, $07ac, $0189, $0ca8
    even

;------------------------------------------------------------------------------
; Level Text Strings
;------------------------------------------------------------------------------
Level_09_TitleStr:
    dc.b    "SLUICE CATACOMBS",0
    even

Level_09_SubTitleStr:
    dc.b    "PULL CRATES ONTO PLATES TO ESCAPE",0
    even
Level_09_HintStr = Level_09_SubTitleStr

;==============================================================================
; Level Descriptor Definition
; Conforms to LevelDef record structure in include/resources/struct.asm
;==============================================================================
Level_09_Def:
    ; --- Visuals & Audio ---
    dc.l    GameTilesRaw                ; Tileset graphics pointer
    dc.l    GameTilesMsk                ; Tileset mask pointer
    dc.l    Level_09_Palette            ; Palette pointer (16 RGB words)
    dc.l    LevelMod                    ; BGM ProTracker MOD pointer

    ; --- Geometry & Binary Maps ---
    dc.w    20, 34                      ; Map width, height in tiles
    dc.l    Level_09_BackgroundMap      ; Background layer binary pointer (0 if none)
    dc.l    Level_09_PlatformMap        ; Platform layer binary pointer (0 if none)
    dc.l    Level_09_LadderMap          ; Ladder layer binary pointer (0 if none)
    dc.l    Level_09_ForegroundMap      ; Foreground layer binary pointer (0 if none)
    dc.l    Level_09_WaterMap           ; Water layer binary pointer (0 if none)
    dc.w    4, 0                        ; Number of ordered tile layers, reserved
    dc.l    Level_09_LayerList          ; Ordered layer list pointer (TMX order)
    dc.l    Level_09_GameMap            ; 1D collision GameMap binary pointer

    ; --- Camera Bounds & Margins ---
    dc.w    0, 328                      ; MinCameraY, MaxCameraY
    dc.w    328                         ; InitialCameraY
    dc.w    16, 176                     ; CamMarginTop, CamMarginBottom

    ; --- Player Starts ---
    dc.w    2, 31, 1                    ; Player 1: Col, Row, Facing (+1=Right, -1=Left)
    dc.w    0, 0, 0                     ; Player 2: Col, Row, Facing (0=None/Solo)

    ; --- Entity & Object Lists ---
    dc.l    Level_09_EnemyList          ; Enemy spawn table
    dc.l    Level_09_FriendList         ; Animal friends spawn table
    dc.l    Level_09_BlockList          ; Pushable blocks table
    dc.l    Level_09_LadderList         ; Ladder zones table
    dc.l    Level_09_SolidList          ; Solid platform zones table
    dc.l    Level_09_TriggerList        ; Triggers / switches table
    dc.l    Level_09_HazardList         ; Hazard zones table
    dc.l    Level_09_BridgeList         ; Bridge zones table
    dc.l    Level_09_OxygenList         ; Oxygen refills table

    ; --- Banner Text ---
    dc.l    Level_09_TitleStr           ; Null-terminated title string
    dc.l    Level_09_SubTitleStr        ; Null-terminated subtitle string
    even

