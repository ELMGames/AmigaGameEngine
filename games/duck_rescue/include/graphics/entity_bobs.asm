;==============================================================================
; DUCK RESCUE
; entity_bobs.asm  -  Entity Horizontal Mirroring & Stunned-Enemy Visuals
;==============================================================================
;
; The enemy, friend and pickup pools are drawn by the engine
; (engine/gameplay/entities.asm). Duck Rescue supplies:
;
;   EntityInitFlippedSprites - boot-time horizontal mirror of Hedgehog (Type 3)
;                              and Duckling (Type 3) rows into Chip RAM BSS
;   EnemyStunFlashSheet      - GameEnemySheetHook: flip left-moving Hedgehogs
;                              and strobe white silhouette during recovery
;   FriendSelectSheet        - GameFriendSheetHook: flip Ducklings placed right
;                              of screen center (X >= 160) to look inward
;   EnemyDrawStunStars       - GameEnemyOverlayHook: spinning stars over head
;
; Register convention: a4 = current entity, a5 = Variables base,
;                      a6 = CUSTOM chip base
;==============================================================================

;==============================================================================
; EntityInitFlippedSprites  -  Pre-generate left-facing Hedgehog & Duckling rows
;
; Mirrors row 2 (Type 3) of the 64x48 interleaved 4-plane enemy and animal
; sheets into Chip RAM BSS using a temporary 256-byte bit-reversal table on
; the stack (zero permanent table overhead).
;
; Destroys: none (preserves all registers)
;==============================================================================

EntityInitFlippedSprites:
    PUSHM       d0-d7/a0-a3

    ; Allocate temporary 256-byte bit-reversal lookup table on stack
    lea         -256(sp),sp
    movea.l     sp,a2                   ; a2 -> BitReverseTable[0..255]

    clr.w       d0
.eifs_table_gen:
    clr.b       d1
    move.b      d0,d2
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    lsr.b       #1,d2
    roxl.b      #1,d1
    move.b      d1,(a2,d0.w)
    addq.b      #1,d0
    bne.s       .eifs_table_gen

    ; Flip Hedgehog (Enemy Type 3 = Row 2) Raw, Mask, and White Silhouette
    lea         EnemySpritesRaw+(2*ENEMY_ROW_STRIDE),a0
    lea         HedgehogLeftRaw,a1
    bsr.s       .eifs_flip_row

    lea         EnemySpritesMsk+(2*ENEMY_ROW_STRIDE),a0
    lea         HedgehogLeftMsk,a1
    bsr.s       .eifs_flip_row

    lea         EnemySpritesWhiteRaw+(2*ENEMY_ROW_STRIDE),a0
    lea         HedgehogLeftWhiteRaw,a1
    bsr.s       .eifs_flip_row

    ; Flip Duckling (Friend Type 3 = Row 2) Raw and Mask
    lea         AnimalSpritesRaw+(2*FRIEND_ROW_STRIDE),a0
    lea         DuckLeftRaw,a1
    bsr.s       .eifs_flip_row

    lea         AnimalSpritesMsk+(2*FRIEND_ROW_STRIDE),a0
    lea         DuckLeftMsk,a1
    bsr.s       .eifs_flip_row

    lea         256(sp),sp
    POPM        d0-d7/a0-a3
    rts

; Flip one 64x16 4-plane interleaved row (4 frames of 16px = 2 bytes each):
;   64 plane scanlines * 4 frames = 256 words = 512 bytes.
;   For each 16px frame (Old Byte 0 = px 0..7, Old Byte 1 = px 8..15):
;     New Byte 0 = rev(Old Byte 1)
;     New Byte 1 = rev(Old Byte 0)
.eifs_flip_row:
    move.w      #(16*TILEMAP_TILE_PLANES*4)-1,d7 ; 256 frame words
.eifs_word_loop:
    moveq       #0,d0
    moveq       #0,d1
    move.b      (a0)+,d0                ; Old Byte 0 (pixels 0..7)
    move.b      (a0)+,d1                ; Old Byte 1 (pixels 8..15)
    move.b      (a2,d1.w),(a1)+         ; New Byte 0 = reverse(Old Byte 1)
    move.b      (a2,d0.w),(a1)+         ; New Byte 1 = reverse(Old Byte 0)
    dbra        d7,.eifs_word_loop
    rts


;==============================================================================
; EnemyStunFlashSheet  -  Pick sheet & facing for an enemy (GameEnemySheetHook)
;
; 1. If Hedgehog (Enemy_Type == 3) is moving right-to-left (Enemy_Direction < 0),
;    redirects a0/a1 to the pre-flipped left-facing row buffers and adjusts d2
;    from row 2 down to row 0 (keeping the AnimFrame*2 word offset).
; 2. When cane-struck, Enemy_StunTimer counts down from ENEMY_STUN_DURATION
;    (200 ticks = 4.0s). During the final ENEMY_RECOVERY_FLASH_TICKS (75 ticks),
;    strobes between normal colours and the matching white silhouette buffer.
;
; In:  a4 = ActiveEnemy pointer, a0 = EnemySpritesMsk, a1 = EnemySpritesRaw,
;      d2.l = (Type - 1)*ENEMY_ROW_STRIDE + AnimFrame*2
; Out: a0 = mask sheet base, a1 = colour sheet base, d2.l = adjusted offset
; Destroys: d4 (preserves everything else, including a5/a6)
;==============================================================================

EnemyStunFlashSheet:
    cmp.w       #3,Enemy_Type(a4)
    bne.s       .esfs_right
    tst.w       Enemy_Direction(a4)
    bpl.s       .esfs_right

    ; Left-facing Hedgehog: switch to pre-flipped 1-row buffers
    sub.l       #2*ENEMY_ROW_STRIDE,d2
    lea         HedgehogLeftMsk,a0
    lea         HedgehogLeftRaw,a1
    move.w      Enemy_StunTimer(a4),d4
    beq.s       .esfs_done
    cmp.w       #ENEMY_RECOVERY_FLASH_TICKS,d4
    bgt.s       .esfs_done
    btst        #2,d4                   ; alternate every 4 frames (~12.5 Hz strobe)
    beq.s       .esfs_done
    lea         HedgehogLeftWhiteRaw,a1 ; left-facing white silhouette
    rts

.esfs_right:
    move.w      Enemy_StunTimer(a4),d4
    beq.s       .esfs_done              ; not stunned -> normal graphic
    cmp.w       #ENEMY_RECOVERY_FLASH_TICKS,d4
    bgt.s       .esfs_done              ; still early in stun duration -> normal graphic
    btst        #2,d4                   ; alternate every 4 frames (~12.5 Hz strobe)
    beq.s       .esfs_done
    lea         EnemySpritesWhiteRaw,a1 ; pure white silhouette buffer
.esfs_done:
    rts


;==============================================================================
; FriendSelectSheet  -  Flip ducklings on the right half of screen inward
;
; Ducklings naturally face right. Any duckling placed right of screen center
; (Friend_X >= 160, i.e., columns 10..19) is flipped horizontally so it looks
; inward toward the middle of the screen.
;
; In:  a4 = ActiveFriend pointer, d0.w = Friend_X,
;      a0 = FriendSpritesMsk, a1 = FriendSpritesRaw,
;      d2.l = (Type - 1)*FRIEND_ROW_STRIDE + AnimFrame*2
; Out: a0 = mask sheet base, a1 = colour sheet base, d2.l = adjusted offset
; Destroys: none (preserves all other registers, including d0/d1/d3/a4/a5/a6)
;==============================================================================

FriendSelectSheet:
    cmp.w       #3,Friend_Type(a4)      ; Duckling?
    bne.s       .fss_done
    cmp.w       #160,d0                 ; Right of center of 320px screen?
    blt.s       .fss_done
    sub.l       #2*FRIEND_ROW_STRIDE,d2
    lea         DuckLeftMsk,a0
    lea         DuckLeftRaw,a1
.fss_done:
    rts


;==============================================================================
; EnemyDrawStunStars  -  Draw the dizzy stars over a stunned enemy
;
; In:  a2 = enemy box in DisplayScreen, d0 = world X, a4 = ActiveEnemy pointer
; Destroys: none (preserves all registers)
;==============================================================================

EnemyDrawStunStars:
    tst.w       Enemy_StunTimer(a4)
    bne         TilemapDrawDizzyStars
    rts


;==============================================================================
; TilemapDrawDizzyStars  -  Blit animated dizzy stars over stunned enemy
;
; Renders a rotating halo of sparkling stars above an enemy when stunned by the
; player's cane attack.
;
; Animation:
;   - 4-frame rotating star sequence (0..3), cycling every 4 frames (12.5 Hz).
;   - Uses cookie-cutter mask (DizzyStarsMsk) over screen background.
;   - Shifts horizontally to match the enemy's exact pixel X coordinate.
;
; In: a2 = dest pointer in DisplayScreen (base of 16x16 enemy box)
;     d0 = World X (Enemy_X)
; Destroys: none (preserves all registers)
;==============================================================================

TilemapDrawDizzyStars:
    WAITBLIT                            ; ensure previous enemy blit has finished
    PUSHM       d0-d5/a0-a3

    ; Select dizzy stars frame (0..3, advances every 4 ticks)
    move.w      TickCounter(a5),d3
    lsr.w       #2,d3                   ; divide frame counter by 4
    andi.w      #3,d3                   ; cycle 0..3
    add.w       d3,d3                   ; d3 = Frame * 2 bytes offset (word column)

    lea         DizzyStarsMsk,a0
    lea         DizzyStarsRaw,a1
    adda.w      d3,a0                   ; Mask source
    adda.w      d3,a1                   ; Graphic source

    ; Check barrel shift (X & 15)
    move.w      d0,d3
    andi.w      #15,d3
    beq.s       .dizzy_aligned

    ; --- Shifted Blit (2 words wide, 32px span) ---
    BLTSHIFT12  d3                   ; d3 = Shift << 12
    move.w      d3,d4
    ori.w       #MINTERM_COOKIE_CUT,d3               ; BLTCON0

    WAITBLIT
    move.w      d3,BLTCON0(a6)
    move.w      d4,BLTCON1(a6)
    move.l      #$ffff0000,BLTAFWM(a6)  ; mask out adjacent frame bleed

    move.w      #DIZZY_STARS_SHEET_BYTES-4,BLTAMOD(a6) ; 8 - 4 = 4 bytes
    move.w      #DIZZY_STARS_SHEET_BYTES-4,BLTBMOD(a6) ; 8 - 4 = 4 bytes
    move.w      #SCREEN_WIDTH_BYTE-4,BLTCMOD(a6)       ; 40 - 4 = 36 bytes
    move.w      #SCREEN_WIDTH_BYTE-4,BLTDMOD(a6)       ; 40 - 4 = 36 bytes

    move.l      a0,BLTAPT(a6)
    move.l      a1,BLTBPT(a6)
    move.l      a2,BLTCPT(a6)
    move.l      a2,BLTDPT(a6)

    move.w      #(DIZZY_STARS_FRAME_HEIGHT*TILEMAP_TILE_PLANES<<6)|2,BLTSIZE(a6)
    bra.s       .dizzy_done

.dizzy_aligned:
    ; --- Aligned Blit (1 word wide, 16px span) ---
    WAITBLIT
    move.w      #MINTERM_COOKIE_CUT,BLTCON0(a6)
    move.w      #$0000,BLTCON1(a6)
    move.l      #$ffffffff,BLTAFWM(a6)

    move.w      #DIZZY_STARS_SHEET_BYTES-2,BLTAMOD(a6) ; 8 - 2 = 6 bytes
    move.w      #DIZZY_STARS_SHEET_BYTES-2,BLTBMOD(a6) ; 8 - 2 = 6 bytes
    move.w      #SCREEN_WIDTH_BYTE-2,BLTCMOD(a6)       ; 40 - 2 = 38 bytes
    move.w      #SCREEN_WIDTH_BYTE-2,BLTDMOD(a6)       ; 40 - 2 = 38 bytes

    move.l      a0,BLTAPT(a6)
    move.l      a1,BLTBPT(a6)
    move.l      a2,BLTCPT(a6)
    move.l      a2,BLTDPT(a6)

    move.w      #(DIZZY_STARS_FRAME_HEIGHT*TILEMAP_TILE_PLANES<<6)|1,BLTSIZE(a6)

.dizzy_done:
    POPM        d0-d5/a0-a3
    rts
