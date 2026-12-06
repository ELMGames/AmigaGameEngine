;==============================================================================
; DUCK RESCUE - GAME-SPECIFIC MUSIC & SFX WRAPPERS
; game_audio.asm
;==============================================================================
;
; Convenience wrappers over engine/audio/audio.asm's generic AudioPlayMod and
; ptplayer.asm's _mt_playfx, naming Duck Rescue's own MOD/SFX data (LevelMod,
; SfxCane, etc. — defined in main.asm's data_chip section and
; games/duck_rescue/include/game_sfx.asm). Split out from audio.asm because that file is
; required by every game's build (the engine lifecycle calls AudioInit/
; AudioStopMod/AudioRemove directly) and must assemble even for a game with
; no music or SFX of its own — see that file's header comment.
;
; A new game should write its own equivalent of this file naming its own
; MOD/SFX data, rather than adding to this one or to audio.asm.
;
; All routines expect:
;   a6 = $dff000  (CUSTOM chip base — global register convention)
;   a5 = Variables base pointer
;==============================================================================

;------------------------------------------------------------------------------
; END_AUDIO_STAGE - where the end-screen audio is staged in NonDisplayScreen.
; The game-complete screen keeps its duckling at NonDisplayScreen+0, so the
; audio goes clear of it. Both end screens stop audio before they leave.
;------------------------------------------------------------------------------
END_AUDIO_STAGE = 8192

;==============================================================================
; AudioPlayLevelMusic  -  Start the in-game ProTracker MOD (LevelMod in Chip RAM)
;
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
;==============================================================================
AudioPlayLevelMusic:
    lea         LevelMod,a0
    bsr         AudioPlayMod
    rts


; Game complete screen music (GameCompleteMod)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayGameCompleteMusic:
    lea         GameCompleteMod,a0
    lea         NonDisplayScreen+END_AUDIO_STAGE,a1
    move.w      #(GameCompleteModEnd-GameCompleteMod)/2-1,d0
.copy:
    move.w      (a0)+,(a1)+             ; stage the module into Chip RAM
    dbra        d0,.copy
    lea         NonDisplayScreen+END_AUDIO_STAGE,a0
    bsr         AudioPlayMod
    rts


;==============================================================================
; AudioPlayTitleMusic  -  Start the title screen music
;
; Plays TitleScreenMusicMod (heatwave_cruise.mod), which is dynamically staged into
; NonDisplayScreen+10000 (Chip RAM) by TitleSetup. PTPlayer loops the module endlessly
; until AudioStopMod is called when leaving the title screen.
;
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
;==============================================================================
AudioPlayTitleMusic:
    lea         NonDisplayScreen+10000,a0
    bsr         AudioPlayMod
    rts


;==============================================================================
; In-Game Sound Effect Playback Routines (PTPlayer _mt_playfx)
;
; All routines preserve ALL caller registers (d0-d7 / a0-a6) via the PLAYSFX
; macro (engine/core/macros.asm), which saves/restores d0-d1/a0 around the
; _mt_playfx call. PTPlayer inserts the sound effect into the least active
; audio channel without interrupting the music on the other channels — see
; _mt_playfx's channel-stealing/lookahead logic in ptplayer.asm for how the
; channel is actually chosen and how priority (sfx_pri in game_sfx.asm) breaks
; contention.
;==============================================================================

; Cane attack whoosh / swing
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayCane:
    PLAYSFX     SfxCane
    rts

; Crate landing impact / heavy floor thud
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayCrateImpact:
    PLAYSFX     SfxCrateImpact
    rts

; Cane hit on enemy / dizzy stars stun (default pitch)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayEnemyStun:
    move.w      #SFX_DEFAULT_PERIOD,SfxEnemyStun+6
    PLAYSFX     SfxEnemyStun
    rts

; Typed pitch enemy stun / crate squash (d0.w = 0:squash, 1:mush, 2:hornet, 3:hedgehog)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayEnemyStunType:
    andi.w      #3,d0
    add.w       d0,d0
    lea         .stun_periods(pc),a0
    move.w      (a0,d0.w),SfxEnemyStun+6
    PLAYSFX     SfxEnemyStun
    rts
.stun_periods:
    dc.w        410, 355, 255, 305      ; squash (deep), mushroom, hornet (high), hedgehog

; Duckling / animal friend rescue chime (ascending musical pitch scale!)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayDuckRescue:
    move.w      RescueStreak(a5),d0
    bgt.s       .adr_pos
    moveq       #0,d0
    bra.s       .adr_idx_ok
.adr_pos:
    subq.w      #1,d0
    cmp.w       #7,d0
    ble.s       .adr_idx_ok
    moveq       #7,d0
.adr_idx_ok:
    add.w       d0,d0
    lea         .rescue_scale(pc),a0
    move.w      (a0,d0.w),SfxDuckRescue+6
    PLAYSFX     SfxDuckRescue
    rts
.rescue_scale:
    dc.w        322, 287, 256, 241, 215, 192, 171, 161

; Oxygen canister pickup bubble chime
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayOxygen:
    move.w      #SFX_DEFAULT_PERIOD,SfxOxygen+6
    PLAYSFX     SfxOxygen
    rts

; Switch / Lever / Flood Valve click-chime (reuses SfxOxygen at bright high pitch)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlaySwitch:
    move.w      #225,SfxOxygen+6
    PLAYSFX     SfxOxygen
    rts

; Crate push / floor friction scraping
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayCratePush:
    move.w      #SFX_DEFAULT_PERIOD,SfxCratePush+6
    PLAYSFX     SfxCratePush
    rts

; Rising water row-milestone surge rumble (reuses SfxCratePush at deep pitch)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayWaterSurge:
    move.w      #440,SfxCratePush+6
    PLAYSFX     SfxCratePush
    rts

; Player death / fatal hit or drowning collapse
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayPlayerDie:
    PLAYSFX     SfxPlayerDie
    rts

; Underwater air bubble spawn bloop
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayAirBubble:
    move.w      #SFX_DEFAULT_PERIOD,SfxAirBubble+6
    PLAYSFX     SfxAirBubble
    rts

; Critical low-oxygen warning sonar ping (reuses SfxAirBubble at urgent high pitch)
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayOxyWarn:
    move.w      #180,SfxAirBubble+6
    PLAYSFX     SfxAirBubble
    rts

; Triumphant level complete fanfare
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayLevelComplete:
    PLAYSFX     SfxLevelComplete
    rts

; Klaxon game over sound effect
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayGameOver:
    lea         SfxGameOver_Raw,a0
    lea         NonDisplayScreen+END_AUDIO_STAGE,a1
    move.w      #(SfxGameOver_RawEnd-SfxGameOver_Raw)/2-1,d0
.copy:
    move.w      (a0)+,(a1)+             ; stage the sample into Chip RAM
    dbra        d0,.copy
    move.l      #NonDisplayScreen+END_AUDIO_STAGE,SfxGameOver
    PLAYSFX     SfxGameOver
    rts

; Level intro banner fanfare
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayIntroFanfare:
    PLAYSFX     SfxIntroFanfare
    rts

; VHS tape rewind / move unwind sound effect
; Destroys: d0-d1/a0-a1 (preserves everything else, including a5/a6)
AudioPlayRewind:
    PLAYSFX     SfxRewind
    rts
