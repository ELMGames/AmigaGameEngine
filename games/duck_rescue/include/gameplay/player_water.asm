
;==============================================================================
; AMIGA GAME ENGINE
; player_water.asm  -  Oxygen, Drowning, Respawn & Rescue Pickups
;==============================================================================
;
; Part of the player module (one of player_fsm/_combat/_water.asm; all follow the
; shared register convention).
;
;   PlayerUpdateOxygen - per-frame submersion detection, lung drain / refill,
;                         drowning death trigger, and safe dry platform tracking
;   PlayerRespawn      - decrement lives, relocate to safe dry platform, center
;                         camera, and activate temporary post-respawn invulnerability
;   FindDryPlatformAboveWater - upward search of GameMap for solid dry ground
;   PlayerCheckFriends - test collision to rescue animal friends
;   PlayerCheckOxygen  - collect oxygen refills (inventory or immediate underwater use)
;
; Register convention:
;   a4 = current (active) player structure
;   a5 = Variables base
;   a6 = $dff000 (CUSTOM chip base)
;==============================================================================


;==============================================================================
; PlayerUpdateOxygen  -  Update player submersion, oxygen level, and safe ground
;
; Called every active frame from GameRun (gamestatus.asm) right after
; TilemapUpdateWater.
;
; Submersion Rule:
;   Player World Y top = (Player_Y * 16) + Player_YDec - 8
;   Player Head Y      = World Y top + PLAYER_HEAD_Y_OFFSET (10)
;   If WaterPixelY >= 0 and Head Y >= WaterPixelY:
;     Player is submerged:
;       - Set PlayerSubmerged = 1
;       - Drain PlayerOxygen (-1 per frame)
;       - If PlayerOxygen <= 0: mark PlayerDrowning = 1
;   Else:
;     Player is surfaced:
;       - Set PlayerSubmerged = 0
;       - Clear PlayerDrowning = 0
;       - Replenish PlayerOxygen (+OXYGEN_REFILL_RATE per frame up to OXYGEN_MAX)
;
; Safe Platform Rule:
;   If Player is standing idle (ACTION_IDLE), tile-aligned, not on a ladder,
;   not falling, and feet are above water (Feet Y < WaterPixelY):
;     Update PlayerSafeX, PlayerSafeY, PlayerSafePixelX, PlayerSafePixelY.
;
; Preserves:
;   a5, a6
; Destroys:
;   d0-d3, a4
;==============================================================================

PlayerUpdateOxygen:
    lea         Player(a5),a4
    tst.w       Player_Status(a4)
    beq         .exit                   ; player not active

    ; If player is already dying (ACTION_DEATH), skip oxygen updates during death animation
    cmp.w       #ACTION_DEATH,ActionStatus(a5)
    beq         .exit

    ; -------------------------------------------------------------------------
    ; 1. Submersion Detection & Scanline Calculation
    ; -------------------------------------------------------------------------
    ; Calculate the player's top scanline in World coordinates:
    ;   Top Y = (Player_Y * 16) + Player_YDec - 8
    move.w      Player_Y(a4),d0
    lsl.w       #4,d0
    add.w       Player_YDec(a4),d0
    subq.w      #8,d0                   ; d0 = World Y top of player (24px BOB)

    ; Add mouth/snorkel line offset (PLAYER_HEAD_Y_OFFSET = 10 scanlines down).
    ; Submersion occurs only when the water level reaches the player's mouth,
    ; allowing the player to safely wade in knee- or chest-deep water.
    move.w      d0,d1
    add.w       #PLAYER_HEAD_Y_OFFSET,d1 ; d1 = Player Head/Mouth World Y

    move.w      WaterPixelY(a5),d2      ; d2 = WaterPixelY (0..671, or < 0 if no water)
    bmi         .dry                    ; if no water (< 0), completely dry

    cmp.w       d2,d1                   ; Head Y >= WaterPixelY?
    blt         .dry                    ; Head Y < WaterPixelY -> Head is above water (surfaced)!

    ; -------------------------------------------------------------------------
    ; Player Head is Underwater: Submerged State
    ; -------------------------------------------------------------------------
    move.w      #1,PlayerSubmerged(a5)

    ; Check if player holds an unconsumed Oxygen Kit in inventory:
    ; Automatically consumes kit upon water entry, granting instant 100% air
    ; and activating half-speed lung depletion (extended breath capacity).
    tst.w       OxygenKitInventory(a5)
    beq.s       .no_kit_activate
    clr.w       OxygenKitInventory(a5)  ; remove from inventory (hides HUD badge sprite)
    move.w      #1,OxygenKitActive(a5)  ; activate enhanced dark-blue oxygen mode
    move.w      #OXYGEN_MAX,PlayerOxygen(a5) ; refill lungs to 100% full breath
.no_kit_activate:

    ; Deplete lung capacity: -1 per frame normally (8.0s at 50Hz).
    ; If OxygenKitActive, depletion runs at half-speed (skipping odd frames).
    move.w      PlayerOxygen(a5),d3
    ble.s       .drown_trigger          ; breath depleted (<= 0) -> drown!

    tst.w       OxygenKitActive(a5)
    beq.s       .drain_normal

    ; Half-speed depletion: decrement only on even frames (TickCounter bit 0 == 0)
    move.w      TickCounter(a5),d0
    btst        #0,d0
    bne.s       .check_safe_ground      ; odd frame: skip decrement (doubles survival time)
.drain_normal:
    subq.w      #1,d3
    move.w      d3,PlayerOxygen(a5)
    bgt.s       .check_safe_ground      ; breath remains: continue checking safe ground

.drown_trigger:
    clr.w       PlayerOxygen(a5)        ; clamp gauge at 0
    ; -------------------------------------------------------------------------
    ; Out of Air! Trigger Player Drowning Sequence
    ; -------------------------------------------------------------------------
    ; Switches FSM to ACTION_DEATH, resets input/ladder flags, and clears
    ; oxygen kit states so the death sequence plays before respawning.
    move.w      #ACTION_DEATH,ActionStatus(a5)
    move.w      #PLAYER_DEATH_DURATION,PlayerDeathTimer(a5)
    move.w      #8,ScreenShakeTimer(a5)
    bsr         AudioPlayPlayerDie
    clr.w       Player_DirectionX(a4)
    clr.w       Player_DirectionY(a4)
    clr.w       Player_ActionCount(a4)
    clr.w       Player_OnLadder(a4)
    clr.w       Player_Fallen(a4)
    clr.w       PlayerDrowning(a5)
    clr.w       PlayerDrownTimer(a5)
    clr.w       OxygenKitInventory(a5)
    clr.w       OxygenKitActive(a5)
    move.w      #PLAYER_DEATH_OFFSET,d0
    bsr         ShowPlayer
    bra.s       .exit

.dry:
    ; -------------------------------------------------------------------------
    ; Player Head is Above Water: Surfaced State
    ; -------------------------------------------------------------------------
    clr.w       PlayerSubmerged(a5)
    clr.w       PlayerDrowning(a5)
    clr.w       OxygenKitActive(a5)     ; reset oxygen kit enhancement once resurfaced

    ; Rapidly replenish oxygen (+OXYGEN_REFILL_RATE = 4 units per frame)
    ; Breath recovers fully in ~2.0 seconds at 50Hz.
    move.w      PlayerOxygen(a5),d3
    cmp.w       #OXYGEN_MAX,d3
    bge.s       .oxy_full
    addq.w      #OXYGEN_REFILL_RATE,d3
    cmp.w       #OXYGEN_MAX,d3
    ble.s       .save_oxy
    move.w      #OXYGEN_MAX,d3          ; clamp to max
.save_oxy:
    move.w      d3,PlayerOxygen(a5)
.oxy_full:

    ; -------------------------------------------------------------------------
    ; 2. Track Safe Dry Platform Coordinates
    ; -------------------------------------------------------------------------
    ; Only record a safe respawn platform when the player is fully stationary:
    ;   - In ACTION_IDLE state
    ;   - Not climbing a ladder
    ;   - Not mid-fall
    ;   - Aligned to tile grid (in-tile offsets XDec == 0, YDec == 0)
    ;   - Valid permanent dry platform with left/right mobility (no holes/pits)
.check_safe_ground:
    cmp.w       #ACTION_IDLE,ActionStatus(a5)
    bne.s       .exit
    tst.w       Player_OnLadder(a4)
    bne.s       .exit
    tst.w       Player_Fallen(a4)
    bne.s       .exit
    tst.w       Player_XDec(a4)
    bne.s       .exit
    tst.w       Player_YDec(a4)
    bne.s       .exit

    move.w      Player_X(a4),d0
    move.w      Player_Y(a4),d1
    bsr         IsSafeRespawnCell
    tst.w       d2                      ; 0 = wet, hazard, bridge, or trapped in hole/gap
    beq.s       .exit

.save_safe:
    ; Update last known safe dry platform coordinates
    move.w      Player_X(a4),PlayerSafeX(a5)
    move.w      Player_Y(a4),PlayerSafeY(a5)
    move.w      Player_PixelX(a4),PlayerSafePixelX(a5)
    move.w      Player_PixelY(a4),PlayerSafePixelY(a5)

.exit:
    rts


;==============================================================================
; PlayerRespawn  -  Handle loss of life and reposition to safe dry platform
;
; In:  a4 = Player struct pointer
;      a5 = Variables base
;
; Destroys: d0-d4/d7/a0-a1 (preserves everything else, including a5/a6)
;==============================================================================

PlayerRespawn:
    ; -------------------------------------------------------------------------
    ; 1. Deduct Life & Check Game Over
    ; -------------------------------------------------------------------------
    subq.w      #1,PlayerLives(a5)
    bgt.s       .has_lives

    ; Out of lives: trigger GAME OVER sequence (flashing placard -> title menu)
    clr.w       PlayerLives(a5)
    move.w      #GAME_OVER_SETUP,GameStatus(a5)
    rts

.has_lives:
    ; -------------------------------------------------------------------------
    ; 2. Erase Player Presence from GameMap at Old Coordinates
    ; -------------------------------------------------------------------------
    ; If player died while falling or sliding between cells, BOTH the current
    ; cell and the destination cell (Player_NextX/Y) might be marked in GameMap.
    ; Calling RestoreVacatedTile cleans both cells, preventing phantom solid blocks.
    lea         GameMap(a5),a0

    ; Clear old source cell (Player_X, Player_Y)
    move.w      Player_Y(a4),d0
    mulu        #MAP_WIDTH,d0
    add.w       Player_X(a4),d0
    bsr         RestoreVacatedTile

    ; Clear old destination cell (Player_NextX, Player_NextY)
    move.w      Player_NextY(a4),d0
    mulu        #MAP_WIDTH,d0
    add.w       Player_NextX(a4),d0
    bsr         RestoreVacatedTile

.check_safe_dry:
    ; -------------------------------------------------------------------------
    ; 3. Verify Stored Safe Platform Is Still Dry, Solid, Non-Hazard & Movable
    ; -------------------------------------------------------------------------
    ; Water may have risen over the saved spot, a crate may now occupy it,
    ; or the spawn point itself may be underwater (e.g. Level 10). Validate
    ; with IsSafeRespawnCell; if unsafe, search upward for an open platform.
    move.w      PlayerSafeX(a5),d0
    move.w      PlayerSafeY(a5),d1
    bsr         IsSafeRespawnCell
    tst.w       d2
    bne.s       .safe_ok                ; still dry, permanent, non-hazard, left/right movable

    ; Stored safe platform is invalid: search for nearest safe dry platform above water
    bsr         FindDryPlatformAboveWater

.safe_ok:
    ; -------------------------------------------------------------------------
    ; 4. Relocate Player to Safe Platform & Reset Dynamics
    ; -------------------------------------------------------------------------
    move.w      PlayerSafeX(a5),Player_X(a4)
    move.w      PlayerSafeY(a5),Player_Y(a4)
    move.w      PlayerSafeX(a5),Player_NextX(a4)
    move.w      PlayerSafeY(a5),Player_NextY(a4)
    move.w      PlayerSafePixelX(a5),Player_PixelX(a4)
    move.w      PlayerSafePixelY(a5),Player_PixelY(a4)
    clr.w       Player_XDec(a4)         ; tile-aligned
    clr.w       Player_YDec(a4)
    clr.w       Player_OnLadder(a4)     ; not on ladder
    clr.w       Player_Fallen(a4)       ; stationary on ground
    clr.w       Player_ActionCount(a4)
    clr.w       Player_DirectionX(a4)
    clr.w       Player_DirectionY(a4)
    move.w      #ACTION_IDLE,ActionStatus(a5) ; return FSM to idle
    move.w      Player_BobOffset(a4),PlayerFrame(a5)
    clr.w       Player_AnimFrame(a4)

    ; Mark player presence at new tile position in GameMap
    lea         GameMap(a5),a0
    move.w      Player_Y(a4),d0
    mulu        #MAP_WIDTH,d0
    add.w       Player_X(a4),d0
    move.b      Player_BlockId(a4),(a0,d0.w)

    ; -------------------------------------------------------------------------
    ; 5. Reset Survival & Invulnerability State
    ; -------------------------------------------------------------------------
    move.w      #OXYGEN_MAX,PlayerOxygen(a5) ; 100% full breath
    clr.w       PlayerSubmerged(a5)
    clr.w       PlayerDrowning(a5)
    clr.w       PlayerDrownTimer(a5)
    clr.w       OxygenKitInventory(a5)  ; lose unconsumed kit on death
    clr.w       OxygenKitActive(a5)
    move.w      #PLAYER_INVINCIBLE_DURATION,PlayerInvincibleTimer(a5) ; 2.0s immunity

    ; -------------------------------------------------------------------------
    ; 6. Recentre the Camera on the Respawned Player and Redraw the View
    ; -------------------------------------------------------------------------
    ; The safe platform can be far from where the player died, so the view
    ; may jump many rows. TilemapCentreCamera rebuilds every visible row and
    ; the water; crates and pickups are then drawn back on top. Enemies and
    ; friends redraw themselves on the next frame.
    movem.l     d5-d6/a2-a4,-(sp)
    bsr         TilemapCentreCamera

    ; The rebuild drew tiles only. Settled crates are redrawn only when marked
    ; dirty, and pickups only when not yet drawn, so flag them all first.
    move.w      ActorCount(a5),d7
    beq.s       .no_crates
    subq.w      #1,d7
    lea         ActorList(a5),a0
.dirty_crates:
    move.l      (a0)+,a1
    move.w      #1,Actor_Dirty(a1)
    dbra        d7,.dirty_crates
.no_crates:
    move.w      ActivePickupCount(a5),d7
    beq.s       .no_pickups
    subq.w      #1,d7
    lea         ActivePickups(a5),a0
.undrawn_pickups:
    clr.w       Pickup_Drawn(a0)
    lea         Pickup_Sizeof(a0),a0
    dbra        d7,.undrawn_pickups
.no_pickups:
    bsr         TilemapDrawPushBlocks
    bsr         TilemapDrawPickups
    move.w      #-1,PrevRingTopRow(a5)  ; force bridge/lever graphic restamp after camera jump
    movem.l     (sp)+,d5-d6/a2-a4
    clr.w       Player_PrevDrawn(a4)    ; the old footprint belongs to the previous view
    clr.w       VBlankOverrunCount(a5)  ; the multi-frame redraw is not a gameplay overrun
    rts


;==============================================================================
; IsCellHazard  -  Test whether tile (Col, Row) overlaps any HazardList zone
;
; In:  d0.w = Col, d1.w = Row, a5 = Variables base
; Out: d2.w = 1 if hazard (spike pit), 0 otherwise
; Preserves: d0-d1, d3-d7, a0-a6
;==============================================================================

IsCellHazard:
    PUSHM       d3-d5/a0-a1
    moveq       #0,d2
    move.l      CurrentLevelDef(a5),d3
    beq.s       .ich_done
    movea.l     d3,a0
    move.l      LevelDef_HazardList(a0),d3
    beq.s       .ich_done
    movea.l     d3,a0

    move.w      d0,d3
    lsl.w       #4,d3
    addq.w      #8,d3                   ; d3 = tile center X
    move.w      d1,d4
    lsl.w       #4,d4
    addq.w      #8,d4                   ; d4 = tile center Y

.ich_loop:
    move.w      (a0)+,d5                ; Damage (or $ffff end marker)
    cmp.w       #$ffff,d5
    beq.s       .ich_done
    cmp.w       (a0)+,d3                ; centerX < Left?
    blt.s       .ich_skip_3
    cmp.w       (a0)+,d4                ; centerY < Top?
    blt.s       .ich_skip_2
    cmp.w       (a0)+,d3                ; centerX >= Right?
    bge.s       .ich_skip_1
    cmp.w       (a0)+,d4                ; centerY >= Bottom?
    bge.s       .ich_loop
    moveq       #1,d2                   ; inside hazard zone!
    bra.s       .ich_done
.ich_skip_3:
    addq.l      #6,a0
    bra.s       .ich_loop
.ich_skip_2:
    addq.l      #4,a0
    bra.s       .ich_loop
.ich_skip_1:
    addq.l      #2,a0
    bra.s       .ich_loop

.ich_done:
    POPM        d3-d5/a0-a1
    rts


;==============================================================================
; IsCellMovable  -  Can the player walk horizontally into (Col, Row) safely?
;
; True iff (Col, Row) is in bounds, passable (empty/ladder/playerstart), not a
; hazard, and has solid/crate/ladder footing directly beneath (not an open drop).
;
; In:  d0.w = Col, d1.w = Row, a5 = Variables base
; Out: d2.w = 1 if movable with footing, 0 if blocked/gap/hazard
; Preserves: d0-d1, d3-d7, a0-a6
;==============================================================================

IsCellMovable:
    PUSHM       d3-d4/a0
    moveq       #0,d2
    tst.w       d0
    bmi.s       .icm_done
    cmp.w       #MAP_WIDTH,d0
    bge.s       .icm_done
    tst.w       d1
    bmi.s       .icm_done
    move.w      CurrentMapHeight(a5),d3
    subq.w      #1,d3
    cmp.w       d3,d1
    bge.s       .icm_done

    move.w      d1,d3
    mulu.w      #MAP_WIDTH,d3
    add.w       d0,d3
    lea         GameMap(a5),a0

    ; Target cell must be passable (empty, ladder, or player marker)
    move.b      (a0,d3.w),d4
    beq.s       .icm_chk_floor
    cmp.b       #BLOCK_LADDER,d4
    beq.s       .icm_chk_floor
    cmp.b       #BLOCK_PLAYERSTART,d4
    beq.s       .icm_chk_floor
    cmp.b       #BLOCK_PLAYERLADDER,d4
    bne.s       .icm_done

.icm_chk_floor:
    ; Cell directly below must have footing (solid, crate, or ladder — not empty gap)
    move.b      MAP_WIDTH(a0,d3.w),d4
    cmp.b       #BLOCK_SOLID,d4
    beq.s       .icm_chk_hazard
    cmp.b       #BLOCK_PUSH,d4
    beq.s       .icm_chk_hazard
    cmp.b       #BLOCK_LADDER,d4
    beq.s       .icm_chk_hazard
    cmp.b       #BLOCK_PLAYERLADDER,d4
    bne.s       .icm_done

.icm_chk_hazard:
    bsr         IsCellHazard
    tst.w       d2
    bne.s       .icm_unsafe
    moveq       #1,d2
    bra.s       .icm_done
.icm_unsafe:
    moveq       #0,d2
.icm_done:
    POPM        d3-d4/a0
    rts


;==============================================================================
; IsSafeRespawnCell  -  Validate (Col, Row) as a safe platform respawn spot
;
; Requires:
;   1. In bounds and strictly above WaterPixelY (if water is active)
;   2. Standing cell is BLOCK_EMPTY or BLOCK_PLAYERSTART (not wall/crate/ladder)
;   3. Floor directly below is permanent BLOCK_SOLID (non-zero in PlatformMap,
;      so never a temporary disappearing bridge)
;   4. Standing cell is not inside any HazardList spike pit
;   5. At least one horizontal neighbour (left or right) is safely movable on
;      platform footing (never a 1-tile hole/gap/isolated pillar)
;
; In:  d0.w = Col, d1.w = Row, a5 = Variables base
; Out: d2.w = mobility mask:
;        0 = UNSAFE
;        1 = safe (can move left)
;        2 = safe (can move right)
;        3 = safe (can move BOTH left and right — preferred!)
; Preserves: d0-d1, d3-d7, a0-a6
;==============================================================================

IsSafeRespawnCell:
    PUSHM       d3-d5/a0-a1
    moveq       #0,d2

    ; 1. Bounds check
    tst.w       d0
    bmi         .isrc_done
    cmp.w       #MAP_WIDTH,d0
    bge         .isrc_done
    tst.w       d1
    bmi         .isrc_done
    move.w      CurrentMapHeight(a5),d3
    subq.w      #1,d3
    cmp.w       d3,d1
    bge         .isrc_done

    ; 2. Dry check (feet scanline = Row*16 + 15 < WaterPixelY)
    move.w      WaterPixelY(a5),d4
    bmi.s       .isrc_dry_ok            ; no water in level
    move.w      d1,d3
    lsl.w       #4,d3
    add.w       #15,d3
    cmp.w       d4,d3
    bge         .isrc_done              ; feet submerged

.isrc_dry_ok:
    ; 3. Standing cell & floor cell in GameMap
    move.w      d1,d3
    mulu.w      #MAP_WIDTH,d3
    add.w       d0,d3                   ; d3 = map offset of (Col, Row)
    lea         GameMap(a5),a0
    move.b      (a0,d3.w),d4
    beq.s       .isrc_cell_ok
    cmp.b       #BLOCK_PLAYERSTART,d4
    bne         .isrc_done
.isrc_cell_ok:
    cmp.b       #BLOCK_SOLID,MAP_WIDTH(a0,d3.w)
    bne         .isrc_done              ; floor below is not solid

    ; 4. Permanent platform check (exclude temporary bridges not in PlatformMap)
    move.l      CurrentLevelDef(a5),d4
    beq.s       .isrc_perm_ok
    movea.l     d4,a1
    move.l      LevelDef_PlatformMap(a1),d4
    beq.s       .isrc_perm_ok
    movea.l     d4,a1
    move.w      d3,d4
    add.w       #MAP_WIDTH,d4           ; floor cell offset (Row+1, Col)
    add.w       d4,d4                   ; word index
    addq.w      #8,d4                   ; skip 8-byte map header
    tst.w       (a1,d4.w)
    beq         .isrc_done              ; temporary bridge -> do not respawn here
.isrc_perm_ok:

    ; 5. Hazard check (never respawn inside a spike pit)
    bsr         IsCellHazard
    tst.w       d2
    bne         .isrc_unsafe

    ; 6. Horizontal mobility check: can Mia move left and/or right on platform?
    moveq       #0,d5
    subq.w      #1,d0
    bsr         IsCellMovable
    addq.w      #1,d0
    tst.w       d2
    beq.s       .isrc_chk_right
    bset        #0,d5                   ; bit 0 = can move left
.isrc_chk_right:
    addq.w      #1,d0
    bsr         IsCellMovable
    subq.w      #1,d0
    tst.w       d2
    beq.s       .isrc_finish
    bset        #1,d5                   ; bit 1 = can move right
.isrc_finish:
    move.w      d5,d2
    bra.s       .isrc_done
.isrc_unsafe:
    moveq       #0,d2
.isrc_done:
    POPM        d3-d5/a0-a1
    rts


;==============================================================================
; FindDryPlatformAboveWater  -  Search upwards for a safe open dry platform
;
; Scans GameMap upwards from the first dry standing row above WaterPixelY
; (or CurrentMapHeight-2 on dry levels) to row 1. On each row, searches
; outward from Player_X(a4):
;   - Pass 1: requires IsSafeRespawnCell == 3 (open left AND right on platform)
;   - Pass 2: accepts IsSafeRespawnCell != 0 (open left OR right on platform)
; Never selects a hole, recessed spike pit, 1-tile gap, or temporary bridge.
;
; In:  a4 = Player struct, a5 = Variables base
; Destroys: none (preserves all registers)
;==============================================================================

FindDryPlatformAboveWater:
    PUSHM       d0-d6/a0
    move.w      WaterPixelY(a5),d1
    bmi.s       .fdp_no_water           ; dry level: start from bottom platform row
    beq         .fdp_fail               ; water reached ceiling (scanline 0)

    ; First standing row strictly above WaterPixelY: (WaterPixelY >> 4) - 1
    lsr.w       #4,d1
    subq.w      #1,d1
    move.w      CurrentMapHeight(a5),d3
    subq.w      #2,d3
    cmp.w       d3,d1
    ble.s       .fdp_row_ready
    move.w      d3,d1
    bra.s       .fdp_row_ready

.fdp_no_water:
    move.w      CurrentMapHeight(a5),d1
    subq.w      #2,d1

.fdp_row_ready:
    move.w      Player_X(a4),d4         ; d4 = preferred column (search outward)

.fdp_row_loop:
    tst.w       d1
    ble         .fdp_fail               ; reached top of map

    ; Pass 1: require BOTH left & right mobility (d6 = 3)
    moveq       #3,d6
    bsr.s       .fdp_scan_row
    tst.w       d2
    bne.s       .fdp_found

    ; Pass 2: fallback to at least one horizontal direction (d6 = 1)
    moveq       #1,d6
    bsr.s       .fdp_scan_row
    tst.w       d2
    bne.s       .fdp_found

    subq.w      #1,d1
    bra.s       .fdp_row_loop

.fdp_found:
    ; d0 = safe Col, d1 = safe standing Row
    move.w      d0,PlayerSafeX(a5)
    move.w      d1,PlayerSafeY(a5)
    lsl.w       #4,d0
    move.w      d0,PlayerSafePixelX(a5)
    lsl.w       #4,d1
    move.w      d1,PlayerSafePixelY(a5)

.fdp_fail:
    POPM        d0-d6/a0
    rts

; Helper: scan row d1 outward from column d4.
; In:  d1 = standing row, d4 = center col, d6 = 3 (strict both) or 1 (either side)
; Out: d2 != 0 and d0 = winning col if found; else d2 = 0
.fdp_scan_row:
    moveq       #0,d5                   ; d5 = horizontal delta 0..MAP_WIDTH-1
.fdp_delta_loop:
    cmp.w       #MAP_WIDTH,d5
    bge.s       .fdp_row_miss

    ; Check left candidate: d4 - d5
    move.w      d4,d0
    sub.w       d5,d0
    bmi.s       .fdp_try_plus
    cmp.w       #MAP_WIDTH,d0
    bge.s       .fdp_try_plus
    bsr         IsSafeRespawnCell
    cmp.w       d6,d2
    bge.s       .fdp_row_hit

.fdp_try_plus:
    tst.w       d5
    beq.s       .fdp_next_delta         ; delta 0 already tested above
    move.w      d4,d0
    add.w       d5,d0
    cmp.w       #MAP_WIDTH,d0
    bge.s       .fdp_next_delta
    bsr         IsSafeRespawnCell
    cmp.w       d6,d2
    bge.s       .fdp_row_hit

.fdp_next_delta:
    addq.w      #1,d5
    bra.s       .fdp_delta_loop

.fdp_row_miss:
    moveq       #0,d2
.fdp_row_hit:
    rts


;==============================================================================
; PlayerCheckFriends  -  Test collision between player and animal friends
;
; If the player's bounding box overlaps an unrescued friend:
;   1. Mark friend as rescued (Friend_Collected = 1)
;   2. Increment FriendsCollectedCount(a5)
;
; In:  a5 = Variables base
; Destroys: none (preserves all registers)
;==============================================================================

PlayerCheckFriends:
    movem.l     d0-d5/a1/a4,-(sp)

    move.w      ActiveFriendCount(a5),d5
    beq         .done_check_friends
    subq.w      #1,d5

    lea         Player(a5),a4
    tst.w       Player_Status(a4)
    beq         .done_check_friends

    ; Load cached Player World coordinates
    move.w      Player_WorldX(a4),d0
    move.w      Player_WorldY(a4),d1

    lea         ActiveFriends(a5),a1    ; a1 = ActiveFriend pointer

.friend_loop:
    tst.w       Friend_Type(a1)
    beq         .next_friend
    tst.w       Friend_Collected(a1)
    bne         .next_friend            ; already rescued

    ; Check Vertical Overlap first (coarse vertical early-out): abs(PlayerY - FriendY) < 18
    move.w      d1,d3
    sub.w       Friend_Y(a1),d3
    bpl.s       .y_pos
    neg.w       d3
.y_pos:
    cmp.w       #18,d3
    bge         .next_friend            ; no vertical overlap

    ; Check Horizontal Overlap: abs(PlayerX - FriendX) < 14
    move.w      d0,d2
    sub.w       Friend_X(a1),d2
    bpl.s       .x_pos
    neg.w       d2
.x_pos:
    cmp.w       #14,d2
    bge         .next_friend            ; no horizontal overlap

    ; --- Rescued! ---
    move.w      #1,Friend_Collected(a1)
    addq.w      #1,FriendsCollectedCount(a5)
    addq.w      #1,RescueStreak(a5)
    bsr         AudioPlayDuckRescue
    move.w      Friend_X(a1),d0
    move.w      Friend_Y(a1),d1
    moveq       #POPUP_ICON_RESCUE,d2
    bsr         SpawnWorldPopup
    move.w      Player_WorldX(a4),d0        ; restore cached player coords for loop
    move.w      Player_WorldY(a4),d1

.next_friend:
    lea         Friend_Sizeof(a1),a1
    dbra        d5,.friend_loop

.done_check_friends:
    movem.l     (sp)+,d0-d5/a1/a4
    rts


;==============================================================================
; PlayerCheckOxygen  -  Check player overlap with uncollected oxygen pickups
;
; If the player's bounding box overlaps an uncollected oxygen refill:
;   1. Mark bottle as collected (Pickup_Collected = 1)
;   2. Refill PlayerOxygen(a5) to OXYGEN_MAX (400)
;   3. Clear PlayerDrowning(a5) and PlayerDrownTimer(a5)
;
; In:  a5 = Variables base
; Destroys: none (preserves all registers)
;==============================================================================

PlayerCheckOxygen:
    movem.l     d0-d5/a1/a4,-(sp)

    move.w      ActivePickupCount(a5),d5
    beq         .done_check_oxygen
    subq.w      #1,d5

    lea         Player(a5),a4
    tst.w       Player_Status(a4)
    beq         .done_check_oxygen

    ; Load cached Player World coordinates
    move.w      Player_WorldX(a4),d0
    move.w      Player_WorldY(a4),d1

    lea         ActivePickups(a5),a1     ; a1 = ActivePickups pointer

.ox_loop:
    tst.w       Pickup_Collected(a1)
    bne         .next_ox                ; already collected

    ; Check Vertical Overlap first (coarse vertical early-out): abs(PlayerY - Pickup_Y) < 18
    move.w      d1,d3
    sub.w       Pickup_Y(a1),d3
    bpl.s       .y_pos
    neg.w       d3
.y_pos:
    cmp.w       #18,d3
    bge         .next_ox                ; no vertical overlap

    ; Check Horizontal Overlap: abs(PlayerX - Pickup_X) < 16
    move.w      d0,d2
    sub.w       Pickup_X(a1),d2
    bpl.s       .x_pos
    neg.w       d2
.x_pos:
    cmp.w       #16,d2
    bge         .next_ox                ; no horizontal overlap

    ; --- Oxygen Refill Picked Up! ---
    move.w      #1,Pickup_Collected(a1)
    move.w      #OXYGEN_MAX,PlayerOxygen(a5)
    clr.w       PlayerDrowning(a5)
    clr.w       PlayerDrownTimer(a5)
    bsr         AudioPlayOxygen
    move.w      Pickup_X(a1),d0
    move.w      Pickup_Y(a1),d1
    moveq       #POPUP_ICON_SWITCH,d2
    bsr         SpawnWorldPopup
    move.w      Player_WorldX(a4),d0        ; restore cached player coords for loop
    move.w      Player_WorldY(a4),d1

    ; If player is currently submerged / underwater, activate immediately
    tst.w       PlayerSubmerged(a5)
    bne.s       .ox_underwater

    ; Outside water: store in inventory (shows hardware sprite)
    move.w      #1,OxygenKitInventory(a5)
    clr.w       OxygenKitActive(a5)
    bra.s       .next_ox

.ox_underwater:
    ; Underwater: activate enhanced dark-blue oxygen immediately at 100%
    clr.w       OxygenKitInventory(a5)
    move.w      #1,OxygenKitActive(a5)

.next_ox:
    lea         Pickup_Sizeof(a1),a1
    dbra        d5,.ox_loop

.done_check_oxygen:
    movem.l     (sp)+,d0-d5/a1/a4
    rts
