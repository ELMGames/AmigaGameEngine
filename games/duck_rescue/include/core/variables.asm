;==============================================================================
; DUCK RESCUE - GLOBAL VARIABLES
; variables.asm  -  Game Variable Block Layout in Fast RAM (RS layout)
;==============================================================================
;
; Extends the core AmigaGameEngine variable layout (engine_variables.i) with
; game-specific entity, player, companion, and water state.
;
; Convention:
;   a5 = Variables base pointer throughout the entire program.
;   All fields are accessed as FieldName(a5).
;==============================================================================

    include    "engine_variables.i"

;------------------------------------------------------------------------------
; Player Character State (Mia)
;------------------------------------------------------------------------------
Player:               rs.b    Player_Sizeof   ; Player structure data
PlayerMoved:          rs.w    1               ; non-zero if player moved this frame
PlayerCount:          rs.w    1               ; number of player characters initialised
PlayerFrame:          rs.w    1               ; active player BOB animation frame offset (0..23)
PlayerGfxPtr:         rs.l    1               ; pointer to active player right graphic
PlayerMskPtr:         rs.l    1               ; pointer to active player right mask
PlayerWhitePtr:       rs.l    1               ; pointer to active player white silhouette

;------------------------------------------------------------------------------
; Dynamic Enemy, Companion & Pickup Pools
;------------------------------------------------------------------------------
    include    "entity_variables.i"   ; ActiveEnemies, ActiveFriends, ActivePickups pools


;------------------------------------------------------------------------------
; Player survival & oxygen subsystem state
;------------------------------------------------------------------------------
PlayerLives:          rs.w    1               ; player remaining lives
PlayerOxygen:         rs.w    1               ; oxygen breath counter (0..OXYGEN_MAX)
OxygenKitInventory:   rs.w    1               ; 1 = oxygen kit bottle in inventory
OxygenKitActive:      rs.w    1               ; 1 = enhanced oxygen active
PlayerSafeX:          rs.w    1               ; tile X of last dry ground
PlayerSafeY:          rs.w    1               ; tile Y of last dry ground
PlayerSafePixelX:     rs.w    1               ; pixel X of last dry ground
PlayerSafePixelY:     rs.w    1               ; pixel Y of last dry ground
PlayerDrowning:       rs.w    1               ; 1 if drowning sequence is active
PlayerDrownTimer:     rs.w    1               ; timer for drowning animation/respawn
PlayerAttackTimer:    rs.w    1               ; timer for cane attack swing animation/hitbox
PlayerDeathTimer:     rs.w    1               ; timer for player collapse death animation
PlayerInvincibleTimer: rs.w   1               ; post-respawn invulnerability timer
PlayerPuffTick:       rs.w    1               ; landing puff tick (0 = none, 1..IMPACT_TOTAL_TICKS)
PlayerPuffX:          rs.w    1               ; landing puff tile column
PlayerPuffY:          rs.w    1               ; landing puff tile row
                      even


;------------------------------------------------------------------------------
; Wide-footprint character erase parameters (used by TilemapRestorePlayerOverlaps)
;------------------------------------------------------------------------------
Player_ErasedX:       rs.w    1               ; world pixel X of erased player footprint
Player_ErasedY:       rs.w    1               ; world pixel Y of erased player footprint
Player_ErasedSpan:    rs.w    1               ; horizontal pixel width of erase blit
Player_ErasedFlag:    rs.w    1               ; 1 if player was erased this frame

;------------------------------------------------------------------------------
; Enhanced Duck Rescue Mechanics, Switches, Pull, Buffering & Popup HUD State
;------------------------------------------------------------------------------
SwitchMask:           rs.w    1               ; bits 0..6: active cane levers
BridgeActiveMask:     rs.w    1               ; bits 0..6: currently extended bridges
LeverTimer:           rs.w    1               ; countdown ticks (0..250 = 5.0s) for active lever
ActiveLeverBit:       rs.w    1               ; 0..6 bit of active timed lever (-1 = none)
ActiveLeverX:         rs.w    1               ; world pixel X of active timed lever
ActiveLeverY:         rs.w    1               ; world pixel Y of active timed lever
RescueStreak:         rs.w    1               ; consecutive friend rescues for ascending chime
OxyWarnTick:          rs.w    1               ; critical-oxygen sonar ping countdown
CaneSwitchCooldown:   rs.w    1               ; debounce frames for cane-triggered levers
PrevRingTopRow:       rs.w    1               ; tracks ring-buffer scroll to restamp active bridges
ActionPulling:        rs.w    1               ; 1 when ACTION_PUSH is pulling a crate with cane hook
PopupActive:          rs.w    1               ; frames left for floating SPR7 feedback popup
PopupIcon:            rs.w    1               ; 0=+1, 1=250, 2=OK!
PopupWorldX:          rs.w    1               ; world pixel X of floating popup
PopupWorldY:          rs.w    1               ; world pixel Y of floating popup
BufferedDir:          rs.b    1               ; buffered directional hold bits from late move frames
BufferedFire:         rs.b    1               ; buffered fire press from late move frames
                      even

Variables_Sizeof:     rs.w    0               ; total size of Variables block in bytes
