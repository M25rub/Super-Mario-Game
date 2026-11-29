; ============================================================
; hud_draw.asm  -  world rendering and HUD (Module 3)
; ============================================================

DrawFrame:
    call DrawSky
    call DrawScenery
    call DrawTiles
    call DrawBump
    call DrawFlag
    call DrawEntities
    call DrawFx
    call DrawMario
    call DrawParticles
    call DrawHUD
    ret

DrawScenery:
    mov  si, scenery
.next:
    lodsw
    cmp  ax, 0FFFFh
    jne  .go
    ret
.go:
    mov  [sc_kind], ax
    mov  bx, [cam_px]           ; parallax: clouds 1/2 speed, mountains 1/4
    cmp  ax, 0
    jne  .p1
    shr  bx, 1
    jmp  .px
.p1:
    cmp  ax, 4
    jne  .px
    shr  bx, 1
    shr  bx, 1
.px:
    lodsw
    sub  ax, bx
    mov  [sc_x], ax
    lodsw
    mov  [sc_y], ax
    mov  ax, [sc_x]
    cmp  ax, -120
    JLL   .next
    cmp  ax, SCREEN_W
    JGEL  .next
    mov  ax, [sc_kind]
    cmp  ax, 0
    jne  .k1
    call DrawCloud
    jmp  .next
.k1:
    cmp  ax, 1
    jne  .k2
    call DrawBush
    jmp  .next
.k2:
    cmp  ax, 2
    jne  .k3
    call DrawHill
    jmp  .next
.k3:
    cmp  ax, 3
    jne  .k4
    call DrawCastle
    jmp  .next
.k4:
    call DrawMountain
    jmp  .next

DrawCloud:
    RECT 20, 0, 12, 2, C_WHITE
    RECT 16, 2, 20, 2, C_WHITE
    RECT 8, 4, 14, 2, C_WHITE
    RECT 14, 4, 30, 2, C_WHITE
    RECT 6, 6, 38, 2, C_WHITE
    RECT 2, 8, 46, 4, C_WHITE
    RECT 2, 12, 46, 2, C_CLOUDSH
    RECT 6, 14, 38, 2, C_CLOUDSH
    ret

DrawBush:
    RECT 14, 0, 12, 2, C_GREEN
    RECT 10, 2, 20, 2, C_GREEN
    RECT 4, 4, 12, 2, C_GREEN
    RECT 26, 4, 10, 2, C_GREEN
    RECT 2, 6, 38, 2, C_GREEN
    RECT 0, 8, 42, 8, C_GREEN
    RECT 16, 2, 4, 2, C_LTGREEN
    RECT 6, 8, 4, 2, C_LTGREEN
    RECT 28, 8, 4, 2, C_LTGREEN
    RECT 0, 14, 42, 2, C_DKGREEN
    ret

DrawHill:
    RECT 32, 0, 16, 16, C_GREEN
    RECT 16, 16, 48, 16, C_GREEN
    RECT 0, 32, 80, 16, C_GREEN
    RECT 34, 2, 4, 4, C_LTGREEN
    RECT 36, 6, 4, 4, C_DKGREEN
    RECT 22, 22, 4, 4, C_DKGREEN
    RECT 52, 22, 4, 4, C_DKGREEN
    RECT 6, 38, 4, 4, C_DKGREEN
    RECT 66, 38, 4, 4, C_DKGREEN
    ret

DrawMountain:                   ; 112 wide, 56 high; lit left slope, shaded right slope
    mov  word [m_i], 0
.l:
    mov  ax, [m_i]
    shl  ax, 1
    add  ax, 2
    mov  [m_hw], ax
    mov  bx, C_MTNHI
    cmp  word [m_i], 5
    jae  .c1
    mov  bx, C_WHITE            ; snow cap
.c1:
    mov  ax, [sc_x]
    add  ax, 56
    sub  ax, [m_hw]
    push ax
    mov  ax, [sc_y]
    add  ax, [m_i]
    add  ax, [m_i]
    push ax
    push word [m_hw]
    PUSHI 2
    push bx
    call FillRect
    add  sp, 10
    mov  bx, C_MTN
    cmp  word [m_i], 5
    jae  .c2
    mov  bx, C_CLOUDSH
.c2:
    mov  ax, [sc_x]
    add  ax, 56
    push ax
    mov  ax, [sc_y]
    add  ax, [m_i]
    add  ax, [m_i]
    push ax
    push word [m_hw]
    PUSHI 2
    push bx
    call FillRect
    add  sp, 10
    inc  word [m_i]
    cmp  word [m_i], 28
    jae  .d
    jmp  .l
.d:
    ret

DrawCastle:
    RECT 0, 16, 80, 48, C_GRAY
    RECT 0, 0, 16, 16, C_GRAY
    RECT 32, 0, 16, 16, C_GRAY
    RECT 64, 0, 16, 16, C_GRAY
    RECT 0, 24, 80, 1, C_DKGRAY
    RECT 0, 32, 80, 1, C_DKGRAY
    RECT 0, 40, 80, 1, C_DKGRAY
    RECT 0, 48, 80, 1, C_DKGRAY
    RECT 0, 56, 80, 1, C_DKGRAY
    RECT 0, 16, 80, 2, C_LTGRAY
    RECT 32, 32, 16, 32, C_BLACK
    RECT 36, 28, 8, 4, C_BLACK
    RECT 8, 24, 8, 8, C_BLACK
    RECT 64, 24, 8, 8, C_BLACK
    RECT 39, -16, 2, 16, C_WHITE
    RECT 41, -16, 10, 6, C_RED
    ret

DrawTiles:
    mov  ax, [frame]            ; spinning coin frame for this moment
    mov  cl, 3
    shr  ax, cl
    and  ax, 3
    shl  ax, 1
    mov  si, ax
    mov  ax, [coin_anim + si]
    mov  [coin_cur], ax
    mov  ax, [cam_px]
    mov  cl, 4
    shr  ax, cl
    mov  [d_col], ax
    mov  ax, [cam_px]
    and  ax, 15
    neg  ax
    mov  [d_sx], ax
    mov  word [d_n], 21
.col:
    mov  ax, [d_col]
    cmp  ax, LEVEL_COLS
    jb   .colok
    ret
.colok:
    mov  di, level_working
    add  di, ax
    mov  bx, DRAW_Y
    mov  cx, LEVEL_ROWS
.row:
    mov  al, [di]
    test al, al
    JEL   .nt
    cmp  byte [bump_timer], 0   ; the hopping block is drawn separately
    je   .draw
    mov  ax, [d_col]
    cmp  ax, [bump_col]
    jne  .reload
    mov  ax, LEVEL_ROWS
    sub  ax, cx
    cmp  ax, [bump_row]
    je   .nt
.reload:
    mov  al, [di]
.draw:
    xor  ah, ah
    cmp  al, T_COIN
    je   .coin
    shl  ax, 1
    mov  si, ax
    mov  si, [tile_spr + si]
    jmp  .go
.coin:
    mov  si, [coin_cur]
.go:
    mov  ax, [d_sx]
    xor  dl, dl
    call DrawSprite
.nt:
    add  di, LEVEL_COLS
    add  bx, 16
    LOOPL .row
    add  word [d_sx], 16
    inc  word [d_col]
    dec  word [d_n]
    jz   .fin
    jmp  .col
.fin:
    ret

DrawBump:                       ; the block that Mario just hit, hopping up
    cmp  byte [bump_timer], 0
    jne  .go
    ret
.go:
    mov  ax, [bump_row]
    mov  cx, LEVEL_COLS
    mul  cx
    add  ax, [bump_col]
    add  ax, level_working
    mov  bx, ax
    mov  al, [bx]
    test al, al
    jnz  .t
    ret
.t:
    xor  ah, ah
    shl  ax, 1
    mov  si, ax
    mov  si, [tile_spr + si]
    mov  al, [bump_timer]
    xor  ah, ah
    dec  ax
    mov  bx, ax
    mov  bl, [bump_tab + bx]
    xor  bh, bh
    mov  cl, 4
    mov  ax, [bump_row]
    shl  ax, cl
    add  ax, DRAW_Y
    sub  ax, bx
    mov  bx, ax
    mov  ax, [bump_col]
    shl  ax, cl
    sub  ax, [cam_px]
    xor  dl, dl
    call DrawSprite
    ret

DrawFlag:                       ; the pole's flag, slides down at the end
    mov  ax, POLE_COL*16
    sub  ax, [cam_px]
    cmp  ax, -16
    jle  .r
    cmp  ax, SCREEN_W
    jge  .r
    mov  bx, [flag_y]
    add  bx, DRAW_Y
    mov  si, spr_flag
    xor  dl, dl
    call DrawSprite
.r:
    ret

DrawEntities:                   ; AX = screen x must survive until DrawSprite
    mov  di, entities
    mov  cx, MAX_ENT
.e:
    cmp  byte [di + ENT_TYPE], 0
    JEL  .next
    mov  ax, [di + ENT_XP]
    sub  ax, [cam_px]
    cmp  ax, -16
    JLEL  .next
    cmp  ax, SCREEN_W
    JGEL  .next
    mov  bx, [di + ENT_Y]
    mov  bl, bh
    xor  bh, bh
    sub  bx, 8                  ; feet-16+DRAW_Y
    cmp  byte [di + ENT_TYPE], ET_MUSH
    JEL   .mush
    cmp  byte [di + ENT_TYPE], ET_KOOPA
    JEL   .koopa
    cmp  byte [di + ENT_TYPE], ET_SHELL
    JEL   .shell
    xor  dl, dl                 ; goomba: waddle by flipping
    test byte [frame], 8
    jz   .nf
    mov  dl, 1
.nf:
    mov  si, spr_goomba
    cmp  byte [di + ENT_ST], 1
    JNEL  .draw
    mov  si, spr_goomba_sq
    jmp  .draw
.mush:
    mov  si, spr_mush
    xor  dl, dl
    jmp  .draw
.koopa:                         ; two walking frames, faces where it walks
    mov  si, spr_koopa
    test byte [frame], 8
    jz   .k1
    mov  si, spr_koopa2
.k1:
    xor  dl, dl
    cmp  word [di + ENT_VX], 0
    jle  .draw
    mov  dl, 1
    jmp  .draw
.shell:                         ; a sliding shell spins
    mov  si, spr_shell
    xor  dl, dl
    cmp  word [di + ENT_VX], 0
    je   .draw
    test byte [frame], 4
    jz   .draw
    mov  dl, 1
.draw:
    call DrawSprite
.next:
    add  di, ENT_SIZE
    dec  cx                     ; (loop is short-only and this loop is long)
    jz   .done
    jmp  .e
.done:
    ret

DrawFx:                        ; popping coin
    mov  al, [fx_timer]
    test al, al
    jz   .ret
    xor  ah, ah
    mov  bx, [fx_y]
    add  bx, DRAW_Y - 24
    add  bx, ax
    mov  ax, [fx_x]
    sub  ax, [cam_px]
    mov  si, [coin_cur]
    xor  dl, dl
    call DrawSprite
.ret:
    ret

DrawMario:
    cmp  byte [mario_hidden], 0
    je   .v0
    ret
.v0:
    cmp  byte [invuln], 0
    je   .vis
    test byte [frame], 2
    jz   .vis
    ret                         ; blink while invulnerable
.vis:
    mov  ax, [mario_px]
    sub  ax, [cam_px]
    mov  bx, [mario_y]
    mov  bl, bh
    xor  bh, bh
    add  bx, DRAW_Y             ; feet on screen
    mov  dl, [face_left]
    cmp  byte [mario_dead], 0
    je   .alive
    mov  si, spr_mdead
    sub  bx, 16
    call DrawSprite
    ret
.alive:
    cmp  word [mario_h], 32
    JEL   .big
    mov  si, spr_mstand
    cmp  byte [on_ground], 0
    jne  .sg
    mov  si, spr_mjump
    jmp  .sd
.sg:
    cmp  word [mario_vx], 0
    je   .sd
    test byte [anim], 4
    jz   .sd
    mov  si, spr_mwalk
.sd:
    sub  bx, 16
    call DrawSprite
    ret
.big:
    mov  si, spr_bbot_stand
    cmp  byte [on_ground], 0
    jne  .bg
    mov  si, spr_bbot_jump
    jmp  .bd
.bg:
    cmp  word [mario_vx], 0
    je   .bd
    test byte [anim], 4
    jz   .bd
    mov  si, spr_bbot_walk
.bd:
    sub  bx, 16
    call DrawSprite
    mov  si, spr_btop
    sub  bx, 16
    call DrawSprite
    ret

DrawHUD:
    TEXTS 8, 6, C_WHITE, s_mario
    TEXTS 72, 6, C_WHITE, s_coins
    TEXTS 136, 6, C_WHITE, s_world
    TEXTS 200, 6, C_WHITE, s_time
    TEXTS 256, 6, C_WHITE, s_lives
    mov  ax, [score]
    NUMTS 8, 16, 6
    mov  word [sc_x], 72        ; little coin icon
    mov  word [sc_y], 16
    RECT 1, 0, 3, 8, C_YELLOW
    RECT 0, 1, 5, 6, C_YELLOW
    RECT 2, 1, 1, 6, C_ORANGE
    TEXTS 80, 16, C_WHITE, s_x
    mov  al, [coins]
    xor  ah, ah
    NUMTS 88, 16, 2
    TEXTS 144, 16, C_WHITE, [lv_name]

    ; ---- time, with the "hurry" blink below 100 ----
    mov  ax, [time_left]
    mov  cx, 3
    call NumToStr
    mov  word [t_x], 209
    mov  word [t_y], 17
    mov  byte [t_col], C_BLACK
    call DrawText
    mov  word [t_x], 208
    mov  word [t_y], 16
    mov  byte [t_col], C_WHITE
    cmp  word [time_left], 100
    jae  .tdraw
    test byte [frame], 16
    jz   .tdraw
    mov  byte [t_col], C_RED    ; time blinks red/white
.tdraw:
    call DrawText
    cmp  word [time_left], 100
    JAEL  .nohurry
    cmp  byte [state], ST_PLAYING
    JNEL  .nohurry
    cmp  byte [mario_dead], 0
    JNEL  .nohurry
    test byte [frame], 16
    JNEL  .nohurry
    TEXTS 124, 30, C_YELLOW, s_hurry
.nohurry:

    mov  al, [lives]
    xor  ah, ah
    NUMTS 272, 16, 1
    call DrawHearts
    ret

DrawHearts:                     ; health: 2 hearts = Super Mario, 1 heart = small
    mov  word [sc_y], 17
    mov  word [sc_x], 290
    mov  word [heart_col], C_RED
    call DrawHeart
    mov  word [sc_x], 302
    mov  word [heart_col], C_DKGRAY
    cmp  word [mario_h], 32
    jne  .h
    mov  word [heart_col], C_RED
.h:
    call DrawHeart
    ret

DrawHeart:                      ; 7x6 heart at sc_x, sc_y in colour [heart_col]
    RECT 1, 0, 2, 1, [heart_col]
    RECT 4, 0, 2, 1, [heart_col]
    RECT 0, 1, 7, 2, [heart_col]
    RECT 1, 3, 5, 1, [heart_col]
    RECT 2, 4, 3, 1, [heart_col]
    RECT 3, 5, 1, 1, [heart_col]
    ret
