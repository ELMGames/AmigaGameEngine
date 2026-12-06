;==============================================================================
; DUCK RESCUE
; level_mechanics.asm  -  Triggers, Bridges, Spike Pits, Crate Squash & Popups
;==============================================================================
;
; Implements Duck Rescue's interactive puzzle-action mechanics:
;   - Per-level Copper sky lookup (LevelSkyTable)
;   - Crate-drop enemy squash (falling crates eliminate enemies)
;   - Pressure plates (TriggerID 1..7) & cane levers (TriggerID 11..17)
;   - Dynamic toggleable bridges (LevelDef_BridgeList) synced across GameMap and
;     both twin-mirror ring-buffer screens
;   - Spike pit hazard zones (LevelDef_HazardList) neutralized by crates
;   - Low-oxygen / water-surge audio cues & SPR7 floating world feedback popups
;
; Register convention: a5 = Variables base, a6 = CUSTOM chip base.
;==============================================================================

;==============================================================================
; LevelMechanicsInit  -  Reset per-level mechanics & select Copper sky table
;
; Called from GameLevelInitHook.
; Destroys: d0-d1/a0 (preserves a5/a6)
;==============================================================================

LevelMechanicsInit:
    clr.w       SwitchMask(a5)
    clr.w       BridgeActiveMask(a5)
    clr.w       LeverTimer(a5)
    move.w      #-1,ActiveLeverBit(a5)
    clr.w       ActiveLeverX(a5)
    clr.w       ActiveLeverY(a5)
    clr.w       RescueStreak(a5)
    clr.w       OxyWarnTick(a5)
    clr.w       CaneSwitchCooldown(a5)
    move.w      #-1,PrevRingTopRow(a5)
    clr.w       ActionPulling(a5)
    clr.w       PopupActive(a5)
    clr.w       PopupIcon(a5)
    clr.b       BufferedDir(a5)
    clr.b       BufferedFire(a5)
    clr.w       ScreenShakeTimer(a5)
    clr.w       WaterAlertFlag(a5)
    clr.w       FireRewindHold(a5)

    ; Select per-level Copper sky gradient table
    clr.l       CurrentSkyPtr(a5)
    tst.w       CustomLevelLoaded(a5)
    bne.s       .sky_done
    move.w      LevelId(a5),d0
    cmp.w       #LEVEL_TABLE_COUNT,d0
    bge.s       .sky_done
    lsl.w       #2,d0
    lea         LevelSkyTable,a0
    move.l      (a0,d0.w),CurrentSkyPtr(a5)
.sky_done:
    rts


;==============================================================================
; LevelMechanicsUpdate  -  Per-frame squash, trigger, bridge & spike pit logic
;
; Called from GameLogicHook.
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

LevelMechanicsUpdate:
    tst.w       CaneSwitchCooldown(a5)
    beq.s       .no_cd
    subq.w      #1,CaneSwitchCooldown(a5)
.no_cd:
    bsr         UpdateLeverTimer
    bsr         CheckCrateSquashEnemies
    bsr         UpdateTriggersAndBridges
    bsr         CheckHazardZones
    rts


;==============================================================================
; UpdateLeverTimer  -  Tick 5-second timed lever & revert handle/bridge at 0
;
; Destroys: d0-d5/a0-a3 (preserves a5/a6)
;==============================================================================

UpdateLeverTimer:
    move.w      LeverTimer(a5),d0
    ble.s       .ult_done
    subq.w      #1,d0
    move.w      d0,LeverTimer(a5)
    beq.s       .ult_expired
    ; Crisp audible countdown ping at 2s (100 ticks) and 1s (50 ticks) remaining
    cmp.w       #100,d0
    beq.s       .ult_ping
    cmp.w       #50,d0
    bne.s       .ult_done
.ult_ping:
    bsr         AudioPlayOxyWarn
    rts

.ult_expired:
    ; Timer hit 0: revert lever handle to OFF and clear its SwitchMask bit
    move.w      ActiveLeverBit(a5),d0
    bmi.s       .ult_done
    move.w      SwitchMask(a5),d1
    bclr        d0,d1
    move.w      d1,SwitchMask(a5)
    move.w      #-1,ActiveLeverBit(a5)

    ; Visually flip lever handle back to LEVER_TILE_OFF (51)
    move.w      ActiveLeverX(a5),d0
    lsr.w       #4,d0                    ; Col
    move.w      ActiveLeverY(a5),d1
    lsr.w       #4,d1                    ; Row
    moveq       #LEVER_TILE_OFF,d2
    bsr         BlitCellTileBothBuffers
.ult_done:
    rts


;==============================================================================
; CheckCrateSquashEnemies  -  Falling crates eliminate enemies they hit
;
; Iterates FallenActors(a5) and tests each falling crate's 16x16 box against
; every live enemy in ActiveEnemies(a5).
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

CheckCrateSquashEnemies:
    move.w      FallenActorsCount(a5),d6
    beq         .ccse_done
    move.w      ActiveEnemyCount(a5),d0
    beq         .ccse_done
    subq.w      #1,d6
    lea         FallenActors(a5),a2

.ccse_crate_loop:
    move.l      (a2)+,a3
    tst.w       Actor_HasFalled(a3)
    beq         .ccse_next_crate

    ; Crate pixel box: Left = Actor_X*16, Top = Actor_PrevY*16 + Actor_YDec
    move.w      Actor_X(a3),d2
    lsl.w       #4,d2                    ; d2 = Crate Left
    move.w      d2,d3
    add.w       #16,d3                   ; d3 = Crate Right
    move.w      Actor_PrevY(a3),d4
    lsl.w       #4,d4
    add.w       Actor_YDec(a3),d4        ; d4 = Crate Top
    move.w      d4,d5
    add.w       #16,d5                   ; d5 = Crate Bottom

    move.w      ActiveEnemyCount(a5),d7
    subq.w      #1,d7
    lea         ActiveEnemies(a5),a4

.ccse_enm_loop:
    tst.w       Enemy_Type(a4)
    beq.s       .ccse_next_enm

    ; AABB test against [Enemy_X .. Enemy_X+16, Enemy_Y .. Enemy_Y+16]
    move.w      Enemy_Y(a4),d0
    move.w      d0,d1
    add.w       #16,d1
    cmp.w       d1,d4
    bge.s       .ccse_next_enm
    cmp.w       d0,d5
    ble.s       .ccse_next_enm

    move.w      Enemy_X(a4),d0
    move.w      d0,d1
    add.w       #16,d1
    cmp.w       d1,d2
    bge.s       .ccse_next_enm
    cmp.w       d0,d3
    ble.s       .ccse_next_enm

    ; --- SQUASHED! Erase enemy & deactivate permanently ---
    movem.l     d2-d7/a2-a4,-(sp)
    tst.w       Enemy_Drawn(a4)
    beq.s       .ccse_no_erase
    bsr         TilemapEraseEnemy
.ccse_no_erase:
    move.w      Enemy_X(a4),d0
    move.w      Enemy_Y(a4),d1
    moveq       #POPUP_ICON_SQUASH,d2
    bsr         SpawnWorldPopup
    clr.w       Enemy_Type(a4)
    clr.w       Enemy_Drawn(a4)
    clr.w       Enemy_StunTimer(a4)
    move.w      #6,ScreenShakeTimer(a5)
    moveq       #0,d0                    ; deep squash pitch
    bsr         AudioPlayEnemyStunType
    movem.l     (sp)+,d2-d7/a2-a4

.ccse_next_enm:
    lea         Enemy_Sizeof(a4),a4
    dbra        d7,.ccse_enm_loop

.ccse_next_crate:
    dbra        d6,.ccse_crate_loop

.ccse_done:
    rts


;==============================================================================
; UpdateTriggersAndBridges  -  Evaluate pressure plates & sync dynamic bridges
;
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

UpdateTriggersAndBridges:
    move.l      CurrentLevelDef(a5),d0
    beq         .utab_done
    movea.l     d0,a0
    move.l      LevelDef_TriggerList(a0),d0
    beq         .utab_done
    movea.l     d0,a2                    ; a2 -> TriggerList records

    ; DesiredBridgeMask starts with cane-lever toggle bits (bits 0..6 of SwitchMask)
    move.w      SwitchMask(a5),d6
    andi.w      #$007f,d6                ; d6 = DesiredBridgeMask

    lea         Player(a5),a4
    move.w      Player_WorldX(a4),d4
    addq.w      #8,d4                    ; d4 = Player center X
    move.w      Player_WorldY(a4),d5
    add.w       #16,d5                   ; d5 = Player lower-body Y

.utab_trig_loop:
    move.w      (a2)+,d0                 ; TriggerID (or $ffff)
    cmp.w       #$ffff,d0
    beq         .utab_triggers_done
    move.w      (a2)+,d1                 ; Left
    move.w      (a2)+,d2                 ; Top
    move.w      (a2)+,d3                 ; Right
    move.w      (a2)+,d7                 ; Bottom

    ; --- Pressure Plates (1..7) ---
    cmp.w       #TRIGGER_PLATE_MIN,d0
    blt.s       .utab_trig_loop
    cmp.w       #TRIGGER_PLATE_MAX,d0
    bgt.s       .utab_trig_loop

    ; Check if Player stands on plate
    cmp.w       d1,d4
    blt.s       .utab_plate_crates
    cmp.w       d3,d4
    bge.s       .utab_plate_crates
    cmp.w       d2,d5
    blt.s       .utab_plate_crates
    cmp.w       d7,d5
    bge.s       .utab_plate_crates
    subq.w      #1,d0
    bset        d0,d6                    ; player holds plate down -> bridge ON
    bra.s       .utab_trig_loop

.utab_plate_crates:
    ; Check if any settled crate sits inside plate box
    movem.l     d4-d5/a0-a1,-(sp)
    move.w      ActorCount(a5),d4
    beq.s       .utab_plate_no_crate
    subq.w      #1,d4
    lea         ActorList(a5),a0
.utab_crate_scan:
    move.l      (a0)+,a1
    tst.w       Actor_Status(a1)
    beq.s       .utab_crate_next
    tst.w       Actor_HasFalled(a1)
    bne.s       .utab_crate_next
    move.w      Actor_PixelX(a1),d5
    addq.w      #8,d5                    ; crate center X
    cmp.w       d1,d5
    blt.s       .utab_crate_next
    cmp.w       d3,d5
    bge.s       .utab_crate_next
    move.w      Actor_PixelY(a1),d5
    addq.w      #8,d5                    ; crate center Y
    cmp.w       d2,d5
    blt.s       .utab_crate_next
    cmp.w       d7,d5
    bge.s       .utab_crate_next
    subq.w      #1,d0
    bset        d0,d6                    ; crate holds plate down -> bridge ON!
    bra.s       .utab_plate_no_crate
.utab_crate_next:
    dbra        d4,.utab_crate_scan
.utab_plate_no_crate:
    movem.l     (sp)+,d4-d5/a0-a1
    bra         .utab_trig_loop

.utab_triggers_done:
    ; Sync bridges if DesiredBridgeMask != BridgeActiveMask
    cmp.w       BridgeActiveMask(a5),d6
    beq.s       .utab_done
    move.w      d6,d0
    bsr         SyncBridgesToMask
    bsr         AudioPlaySwitch

.utab_done:
    rts


;==============================================================================
; CheckCaneTriggers  -  Test Mia's cane strike hitbox against levers (11..17)
;
; In: d2=Left, d3=Right, d4=Top, d5=Bottom (same registers as PlayerCheckAttackHit)
; Preserves: all registers
;==============================================================================

CheckCaneTriggers:
    tst.w       CaneSwitchCooldown(a5)
    bne         .cct_exit
    PUSHM       d0-d7/a0-a2
    move.l      CurrentLevelDef(a5),d0
    beq         .cct_done
    movea.l     d0,a0
    move.l      LevelDef_TriggerList(a0),d0
    beq         .cct_done
    movea.l     d0,a2

.cct_loop:
    move.w      (a2)+,d0                 ; TriggerID
    cmp.w       #$ffff,d0
    beq         .cct_done
    move.w      (a2)+,d1                 ; Left
    move.w      (a2)+,d6                 ; Top
    move.w      (a2)+,d7                 ; Right
    move.w      (a2)+,a1                 ; Bottom (temp in a1)

    ; AABB overlap with cane hitbox [d2..d3, d4..d5]
    cmp.w       d7,d2
    bge.s       .cct_loop                ; Cane Left >= Trig Right
    cmp.w       d1,d3
    ble.s       .cct_loop                ; Cane Right <= Trig Left
    move.w      a1,d7                    ; d7 = Trig Bottom
    cmp.w       d7,d4
    bge.s       .cct_loop                ; Cane Top >= Trig Bottom
    cmp.w       d6,d5
    ble.s       .cct_loop                ; Cane Bottom <= Trig Top

    ; --- Cane Lever (11..17): flip handle ON & arm 5-second countdown timer ---
    cmp.w       #TRIGGER_LEVER_MIN,d0
    blt.s       .cct_loop
    cmp.w       #TRIGGER_LEVER_MAX,d0
    bgt.s       .cct_loop
    sub.w       #TRIGGER_LEVER_MIN,d0    ; d0 = bit 0..6

    ; If a different timed lever is currently active, revert the old one first
    move.w      ActiveLeverBit(a5),d7
    bmi.s       .cct_activate
    cmp.w       d0,d7
    beq.s       .cct_activate
    movem.l     d0-d1/d6,-(sp)
    move.w      SwitchMask(a5),d2
    bclr        d7,d2
    move.w      d2,SwitchMask(a5)
    move.w      ActiveLeverX(a5),d0
    lsr.w       #4,d0
    move.w      ActiveLeverY(a5),d1
    lsr.w       #4,d1
    moveq       #LEVER_TILE_OFF,d2
    bsr         BlitCellTileBothBuffers
    movem.l     (sp)+,d0-d1/d6

.cct_activate:
    move.w      SwitchMask(a5),d7
    bset        d0,d7                    ; ensure bridge bit is ON (re-hitting refreshes 5s!)
    move.w      d7,SwitchMask(a5)
    move.w      d0,ActiveLeverBit(a5)
    move.w      d1,ActiveLeverX(a5)      ; world X for SPR5 countdown sprite
    move.w      d6,ActiveLeverY(a5)      ; world Y for SPR5 countdown sprite
    move.w      #LEVER_TIMER_DURATION,LeverTimer(a5)
    move.w      #14,CaneSwitchCooldown(a5)

    ; Flip lever graphic to LEVER_TILE_ON (52: handle flipped left & lit)
    move.w      d1,d0
    lsr.w       #4,d0                    ; Col
    move.w      d6,d1
    lsr.w       #4,d1                    ; Row
    moveq       #LEVER_TILE_ON,d2
    bsr         BlitCellTileBothBuffers
    bsr         AudioPlaySwitch

.cct_done:
    POPM        d0-d7/a0-a2
.cct_exit:
    rts


;==============================================================================
; SyncBridgesToMask  -  Update GameMap & render bridges matching new bitmask d0.w
;
; In:  d0.w = new BridgeActiveMask (bits 0..6 = BridgeID 1..7)
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

SyncBridgesToMask:
    move.w      d0,BridgeActiveMask(a5)
    move.l      CurrentLevelDef(a5),d1
    beq         .sbtm_done
    movea.l     d1,a0
    move.l      LevelDef_BridgeList(a0),d1
    beq         .sbtm_done
    movea.l     d1,a2                    ; a2 -> BridgeList (LeftX, RightX, Row, BridgeID)
    move.w      d0,d6                    ; d6 = target active mask
    moveq       #0,d5                    ; d5 = 1 if any bridge retracted (check gravity)

.sbtm_loop:
    move.w      (a2)+,d1                 ; LeftX (or $ffff)
    cmp.w       #$ffff,d1
    beq         .sbtm_after_loop
    move.w      (a2)+,d2                 ; RightX
    move.w      (a2)+,d3                 ; PlatformRow
    move.w      (a2)+,d4                 ; BridgeID (1..7, 0 defaults to 1)
    tst.w       d4
    bne.s       .sbtm_id_ok
    moveq       #1,d4
.sbtm_id_ok:
    subq.w      #1,d4                    ; bit index 0..6
    btst        d4,d6
    sne         d7                       ; d7.b = $ff if ON, 0 if OFF

    lsr.w       #4,d1                    ; LeftCol
    subq.w      #1,d2
    lsr.w       #4,d2                    ; RightCol (inclusive)

.sbtm_col_loop:
    cmp.w       d2,d1
    bgt.s       .sbtm_loop

    ; Calculate GameMap offset = Row * MAP_WIDTH + Col
    move.w      d3,d0
    mulu.w      #MAP_WIDTH,d0
    add.w       d1,d0
    lea         GameMap(a5),a0

    tst.b       d7
    beq.s       .sbtm_turn_off

    ; Turn bridge cell ON (only overwrite BLOCK_EMPTY so crates/player stay intact)
    tst.b       (a0,d0.w)
    bne.s       .sbtm_draw_on
    move.b      #BLOCK_SOLID,(a0,d0.w)
.sbtm_draw_on:
    movem.l     d1-d7/a2,-(sp)
    move.w      d1,d0                    ; Col
    move.w      d3,d1                    ; Row
    moveq       #BRIDGE_TILE_ID,d2       ; draw bridge ledge tile (15)
    bsr         BlitCellTileBothBuffers
    movem.l     (sp)+,d1-d7/a2
    bra.s       .sbtm_next_col

.sbtm_turn_off:
    ; Turn bridge cell OFF (only clear BLOCK_SOLID)
    cmp.b       #BLOCK_SOLID,(a0,d0.w)
    bne.s       .sbtm_next_col
    clr.b       (a0,d0.w)
    moveq       #1,d5                    ; flag gravity check
    movem.l     d1-d7/a2,-(sp)
    move.w      d1,d0                    ; Col
    move.w      d3,d1                    ; Row
    moveq       #0,d2                    ; 0 = erase to sky
    bsr         BlitCellTileBothBuffers
    movem.l     (sp)+,d1-d7/a2

.sbtm_next_col:
    addq.w      #1,d1
    bra.s       .sbtm_col_loop

.sbtm_after_loop:
    tst.w       d5
    beq.s       .sbtm_done
    ; A bridge retracted: drop any unsupported crates or player!
    ; Never disturb an in-progress push/pull or walk (both run ActorFallAll and
    ; PlayerFallLogic on completion, and PlayerMoved must stay intact!).
    move.w      ActionStatus(a5),d0
    cmp.w       #ACTION_PUSH,d0
    beq.s       .sbtm_done
    bsr         ActorFallAll
    move.w      ActionStatus(a5),d0      ; reload ActionStatus (ActorFallAll clobbers d0!)
    cmp.w       #ACTION_IDLE,d0
    beq.s       .sbtm_drop_player
    cmp.w       #ACTION_ATTACK,d0
    bne.s       .sbtm_done
.sbtm_drop_player:
    move.w      PlayerMoved(a5),-(sp)
    lea         Player(a5),a4
    move.w      #1,PlayerMoved(a5)
    bsr         PlayerFallLogic
    move.w      (sp)+,PlayerMoved(a5)
.sbtm_done:
    rts


;==============================================================================
; BlitCellTileBothBuffers  -  Draw or clear one 16x16 compact tile in ring buffer
;
; In: d0.w = Col (0..19), d1.w = Row (0..CurrentMapHeight-1),
;     d2.w = compact TileID (e.g. BRIDGE_TILE_ID, LEVER_TILE_OFF/ON) or 0 to clear
; Destroys: d0-d5/a0-a3 (preserves a5/a6)
;==============================================================================

BlitCellTileBothBuffers:
    cmp.w       RingBufferTopRow(a5),d1
    blt         .bbcb_done
    cmp.w       RingBufferBotRow(a5),d1
    bgt         .bbcb_done

    move.w      d0,d4                    ; d4 = Col
    move.w      d1,d5                    ; d5 = World Row

    ; Compute byte offset within primary 16-row half = (Row & 15)*2560 + Col*2
    move.w      d1,d3
    andi.w      #RING_BUFFER_ROW_MASK,d3
    lsl.w       #2,d3
    lea         TileRowStrideTable,a0
    move.l      (a0,d3.w),d3
    move.w      d0,d1
    add.w       d1,d1                    ; Col * 2
    ext.l       d1
    add.l       d1,d3                    ; d3 = byte offset in primary buffer half

    tst.w       d2
    beq.s       .bbcb_clear

    ; Source address of compact TileID d2 in GameTilesRaw
    move.w      d2,d0
    add.w       d0,d0
    lea         TileSheetOffsetTable,a0
    move.w      (a0,d0.w),d0
    ext.l       d0
    lea         GameTilesRaw,a2
    adda.l      d0,a2                    ; a2 = source tile in Chip RAM

    ; Blit to 4 buffer copies (NonDisplay prim/mir, Display prim/mir)
    lea         NonDisplayScreen,a1
    adda.l      d3,a1
    bsr.s       .bbcb_copy_one
    adda.l      #16*TILEMAP_ROW_STRIDE,a1
    bsr.s       .bbcb_copy_one
    lea         DisplayScreen,a1
    adda.l      d3,a1
    bsr.s       .bbcb_copy_one
    adda.l      #16*TILEMAP_ROW_STRIDE,a1
    bsr.s       .bbcb_copy_one
    bra.s       .bbcb_submerge

.bbcb_clear:
    lea         NonDisplayScreen,a1
    adda.l      d3,a1
    bsr.s       .bbcb_clear_one
    adda.l      #16*TILEMAP_ROW_STRIDE,a1
    bsr.s       .bbcb_clear_one
    lea         DisplayScreen,a1
    adda.l      d3,a1
    bsr.s       .bbcb_clear_one
    adda.l      #16*TILEMAP_ROW_STRIDE,a1
    bsr.s       .bbcb_clear_one

.bbcb_submerge:
    ; Re-apply water tint if submerged
    move.w      d4,d0                    ; Col
    move.w      d5,d1                    ; World Row
    bsr         TilemapSubmergeTile
.bbcb_done:
    rts

.bbcb_copy_one:
    WAITBLIT
    move.w      #MINTERM_COPY,BLTCON0(a6)
    move.w      #$0000,BLTCON1(a6)
    move.l      #$ffffffff,BLTAFWM(a6)
    move.w      #TILEMAP_SHEET_BYTES-2,BLTAMOD(a6)
    move.w      #SCREEN_WIDTH_BYTE-2,BLTDMOD(a6)
    move.l      a2,BLTAPT(a6)
    move.l      a1,BLTDPT(a6)
    move.w      #(TILEMAP_TILE_HEIGHT*TILEMAP_TILE_PLANES<<6)|1,BLTSIZE(a6)
    rts

.bbcb_clear_one:
    WAITBLIT
    move.w      #$0100,BLTCON0(a6)       ; USED only, D = 0 (clear to sky color 0)
    move.w      #$0000,BLTCON1(a6)
    move.w      #SCREEN_WIDTH_BYTE-2,BLTDMOD(a6)
    move.l      a1,BLTDPT(a6)
    move.w      #(TILEMAP_TILE_HEIGHT*TILEMAP_TILE_PLANES<<6)|1,BLTSIZE(a6)
    rts


;==============================================================================
; LevelSyncBridgesAfterRestore  -  Re-apply bridges & lever graphics after undo/scroll
;
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

LevelSyncBridgesAfterRestore:
    move.w      BridgeActiveMask(a5),d0
    bsr         SyncBridgesToMask
    ; Also restamp every cane lever tile to match SwitchMask(a5)
    move.l      CurrentLevelDef(a5),d0
    beq.s       .lsbar_done
    movea.l     d0,a0
    move.l      LevelDef_TriggerList(a0),d0
    beq.s       .lsbar_done
    movea.l     d0,a4
    move.w      SwitchMask(a5),d6
.lsbar_loop:
    move.w      (a4)+,d0                 ; TriggerID
    cmp.w       #$ffff,d0
    beq.s       .lsbar_done
    move.w      (a4)+,d1                 ; Left
    move.w      (a4)+,d2                 ; Top
    addq.l      #4,a4                    ; skip Right, Bottom
    cmp.w       #TRIGGER_LEVER_MIN,d0
    blt.s       .lsbar_loop
    cmp.w       #TRIGGER_LEVER_MAX,d0
    bgt.s       .lsbar_loop
    sub.w       #TRIGGER_LEVER_MIN,d0    ; bit 0..6
    moveq       #LEVER_TILE_OFF,d3
    btst        d0,d6
    beq.s       .lsbar_stamp
    moveq       #LEVER_TILE_ON,d3
.lsbar_stamp:
    movem.l     d6/a4,-(sp)
    move.w      d1,d0
    lsr.w       #4,d0                    ; Col
    move.w      d2,d1
    lsr.w       #4,d1                    ; Row
    move.w      d3,d2                    ; LEVER_TILE_OFF or LEVER_TILE_ON
    bsr         BlitCellTileBothBuffers
    movem.l     (sp)+,d6/a4
    bra.s       .lsbar_loop
.lsbar_done:
    rts


;==============================================================================
; CheckHazardZones  -  Test player feet against spike pits (LevelDef_HazardList)
;
; Neutralized if a pushable crate sits inside the spike pit underneath Mia!
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

CheckHazardZones:
    cmp.w       #ACTION_DEATH,ActionStatus(a5)
    beq         .chz_done
    tst.w       PlayerInvincibleTimer(a5)
    bne         .chz_done

    move.l      CurrentLevelDef(a5),d0
    beq         .chz_done
    movea.l     d0,a0
    move.l      LevelDef_HazardList(a0),d0
    beq         .chz_done
    movea.l     d0,a2

    lea         Player(a5),a4
    tst.w       Player_Status(a4)
    beq         .chz_done

    ; Player feet hitbox: [WorldX+4..WorldX+12, WorldY+15..WorldY+23]
    move.w      Player_WorldX(a4),d2
    addq.w      #4,d2
    move.w      d2,d3
    addq.w      #8,d3
    move.w      Player_WorldY(a4),d4
    add.w       #15,d4
    move.w      d4,d5
    addq.w      #8,d5

.chz_loop:
    move.w      (a2)+,d0                 ; Damage (or $ffff)
    cmp.w       #$ffff,d0
    beq         .chz_done
    move.w      (a2)+,d1                 ; Left
    move.w      (a2)+,d6                 ; Top
    move.w      (a2)+,d7                 ; Right
    move.w      (a2)+,a1                 ; Bottom

    cmp.w       d7,d2
    bge.s       .chz_loop
    cmp.w       d1,d3
    ble.s       .chz_loop
    move.w      a1,d7
    cmp.w       d7,d4
    bge.s       .chz_loop
    cmp.w       d6,d5
    ble.s       .chz_loop

    ; Crate protection check: is there a BLOCK_PUSH crate directly under Mia?
    move.w      Player_Y(a4),d0
    addq.w      #1,d0
    cmp.w       CurrentMapHeight(a5),d0
    bge.s       .chz_kill
    mulu.w      #MAP_WIDTH,d0
    add.w       Player_X(a4),d0
    lea         GameMap(a5),a0
    cmp.b       #BLOCK_PUSH,(a0,d0.w)
    beq.s       .chz_loop                ; standing safely on a crate covering the spikes!

.chz_kill:
    move.w      #ACTION_DEATH,ActionStatus(a5)
    move.w      #PLAYER_DEATH_DURATION,PlayerDeathTimer(a5)
    move.w      #8,ScreenShakeTimer(a5)
    bsr         AudioPlayPlayerDie
    clr.w       Player_DirectionX(a4)
    clr.w       Player_DirectionY(a4)
    clr.w       Player_ActionCount(a4)
    move.w      #PLAYER_DEATH_OFFSET,d0
    bsr         ShowPlayer
.chz_done:
    rts


;==============================================================================
; LevelMechanicsPostUpdate  -  Bridge scroll restamp, audio warnings & popup tick
;
; Called from GamePostLogicHook (after camera & water updates).
; Destroys: d0-d7/a0-a4 (preserves a5/a6)
;==============================================================================

LevelMechanicsPostUpdate:
    ; 1. Re-stamp active bridges & levers if ring buffer scrolled to a new top row
    move.w      RingBufferTopRow(a5),d0
    cmp.w       PrevRingTopRow(a5),d0
    beq.s       .lmpu_no_scroll
    move.w      d0,PrevRingTopRow(a5)
    move.w      BridgeActiveMask(a5),d0
    or.w        SwitchMask(a5),d0
    beq.s       .lmpu_no_scroll
    bsr         LevelSyncBridgesAfterRestore
.lmpu_no_scroll:

    ; 2. Low-oxygen critical sonar ping (synced with red HUD flash)
    tst.w       PlayerSubmerged(a5)
    beq.s       .lmpu_oxy_ok
    cmp.w       #ACTION_DEATH,ActionStatus(a5)
    beq.s       .lmpu_oxy_ok
    cmp.w       #OXYGEN_CRITICAL,PlayerOxygen(a5)
    bgt.s       .lmpu_oxy_ok
    subq.w      #1,OxyWarnTick(a5)
    bgt.s       .lmpu_check_water_alert
    move.w      #26,OxyWarnTick(a5)
    bsr         AudioPlayOxyWarn
    bra.s       .lmpu_check_water_alert
.lmpu_oxy_ok:
    clr.w       OxyWarnTick(a5)

.lmpu_check_water_alert:
    ; 3. Subtle rumble/splash cue when rising water crosses a tile row
    tst.w       WaterAlertFlag(a5)
    beq.s       .lmpu_tick_popup
    clr.w       WaterAlertFlag(a5)
    bsr         AudioPlayWaterSurge

.lmpu_tick_popup:
    ; 4. Advance floating SPR7 world popup
    tst.w       PopupActive(a5)
    beq.s       .lmpu_done
    subq.w      #1,PopupActive(a5)
    subq.w      #1,PopupWorldY(a5)       ; drift upward 1px/frame
.lmpu_done:
    rts


;==============================================================================
; SpawnWorldPopup  -  Trigger floating feedback sprite on SPR7
;
; In: d0.w = WorldX, d1.w = WorldY, d2.w = POPUP_ICON_* (0..2)
; Preserves: all registers
;==============================================================================

SpawnWorldPopup:
    move.w      d0,PopupWorldX(a5)
    move.w      d1,PopupWorldY(a5)
    move.w      d2,PopupIcon(a5)
    move.w      #POPUP_DURATION,PopupActive(a5)
    rts
