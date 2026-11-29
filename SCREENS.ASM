; ============================================================
; screens.asm  -  title, life-lost, pause, game over and
;                 level-complete screens (Module 3)
; ============================================================

GoTitle:                        ; back to the title, with World 1-1 sky colours
    mov  byte [state], ST_TITLE
    mov  byte [cur_level], 0
    call LoadLevelPtrs
    call SetSkyPal
    call ClearParts
    ret

StartLife:                      ; AL = 0 "GET READY!", 1 "LIFE LOST!"
    mov  [life_msg], al
    mov  word [life_timer], 0
    mov  byte [state], ST_LIFE
    ret

DrawTitleFrame:
    call DrawSky
    mov  word [sc_y], 112       ; distant mountains
    mov  word [sc_x], -30
    call DrawMountain
    mov  word [sc_x], 130
    call DrawMountain
    mov  word [sc_x], 270
    call DrawMountain

    mov  ax, [frame]            ; drifting clouds
    shr  ax, 1
    xor  dx, dx
    mov  bx, 400
    div  bx
    mov  ax, 330
    sub  ax, dx
    mov  [sc_x], ax
    mov  word [sc_y], 4
    call DrawCloud
    mov  ax, [frame]
    mov  cl, 2
    shr  ax, cl
    add  ax, 170
    xor  dx, dx
    mov  bx, 400
    div  bx
    mov  ax, 330
    sub  ax, dx
    mov  [sc_x], ax
    mov  word [sc_y], 14
    call DrawCloud

    mov  word [sc_x], 236
    mov  word [sc_y], 120
    call DrawHill
    mov  word [sc_y], 152
    mov  word [sc_x], 10
    call DrawBush
    mov  word [sc_x], 150
    call DrawBush

    xor  ax, ax                 ; ground
    mov  cx, 20
.g:
    mov  bx, 168
    mov  si, spr_ground
    xor  dl, dl
    call DrawSprite
    mov  bx, 184
    call DrawSprite
    add  ax, 16
    loop .g

    mov  ax, 48                 ; Mario shuffles his feet
    mov  bx, 152
    mov  si, spr_mstand
    test byte [frame], 32
    jz   .ms
    mov  si, spr_mwalk
.ms:
    xor  dl, dl
    call DrawSprite

    mov  ax, [frame]            ; goomba patrols back and forth
    and  ax, 63
    cmp  ax, 32
    jb   .gp
    mov  bx, 63
    sub  bx, ax
    mov  ax, bx
.gp:
    shl  ax, 1
    add  ax, 192
    mov  bx, 152
    mov  si, spr_goomba
    xor  dl, dl
    test byte [frame], 8
    jz   .gf
    mov  dl, 1
.gf:
    call DrawSprite

    mov  ax, 270                ; a koopa stands guard
    mov  bx, 152
    mov  si, spr_koopa
    test byte [frame], 16
    jz   .kf
    mov  si, spr_koopa2
.kf:
    xor  dl, dl
    call DrawSprite

    mov  ax, 112                ; block row
    mov  bx, 128
    mov  si, spr_question
    xor  dl, dl
    call DrawSprite
    mov  ax, 128
    mov  si, spr_brick
    call DrawSprite
    mov  ax, 144
    mov  si, spr_question
    call DrawSprite

    TEXT2S 72, 32, C_RED, s_title
    TEXTS 76, 54, C_YELLOW, s_sub
    TEXTS 100, 66, C_WHITE, s_hi
    mov  ax, [hiscore]
    NUMTS 172, 66, 6
    test byte [frame], 32       ; blinking prompt
    JNEL  .nb
    TEXTS 80, 84, C_WHITE, s_press
.nb:
    TEXTS 68, 102, C_WHITE, s_ctl1
    TEXTS 52, 112, C_WHITE, s_ctl2
    ret

DrawLifeScreen:                 ; black screen: WORLD 1-x, Mario x lives
    mov  al, C_BLACK
    call ClearBuf
    TEXT2S 88, 56, C_WHITE, s_world
    TEXT2S 184, 56, C_WHITE, [lv_name]
    mov  ax, 124
    mov  bx, 92
    mov  si, spr_mstand
    xor  dl, dl
    call DrawSprite
    TEXT 148, 98, C_WHITE, s_x
    mov  al, [lives]
    xor  ah, ah
    NUMT 164, 98, 1
    TEXT 104, 124, C_WHITE, s_score
    mov  ax, [score]
    NUMT 160, 124, 6
    cmp  byte [life_msg], 0
    je   .ready
    TEXT 120, 150, C_RED, s_lifelost
    ret
.ready:
    TEXT 120, 150, C_YELLOW, s_ready
    ret

DrawPause:
    PUSHI 112
    PUSHI 76
    PUSHI 96
    PUSHI 30
    PUSHI C_WHITE
    call FillRect
    add  sp, 10
    PUSHI 114
    PUSHI 78
    PUSHI 92
    PUSHI 26
    PUSHI C_BLACK
    call FillRect
    add  sp, 10
    TEXT 136, 83, C_YELLOW, s_paused
    TEXT 116, 94, C_WHITE, s_resume
    ret

ShowGameOver:
    call SfxOff
    call UpdateHi
    mov  al, C_BLACK
    call ClearBuf
    TEXT2S 88, 76, C_RED, s_gameover
    TEXT 104, 104, C_WHITE, s_score
    mov  ax, [score]
    NUMT 160, 104, 6
    TEXT 116, 130, C_WHITE, s_pressent
    call WaitVSync
    call Present
    ret

InitWin:                        ; called when Mario has entered the castle
    mov  byte [state], ST_WIN
    call SfxOff
    call UpdateHi
    call ClearParts
    mov  word [win_timer], 0
    mov  word [cam_px], 0
    ret

DrawWinFrame:                   ; level complete screen with bonuses
    mov  al, C_BLACK
    call ClearBuf
    call DrawParticles
    mov  ax, [win_timer]        ; title cycles through the firework colours
    mov  cl, 3
    shr  ax, cl
    and  ax, 7
    mov  si, ax
    mov  al, [fw_cols + si]
    mov  word [t_x], 58
    mov  word [t_y], 26
    mov  byte [t_col], C_DKGRAY
    mov  si, s_clear
    call DrawText2
    mov  word [t_x], 56
    mov  word [t_y], 24
    mov  byte [t_col], al
    mov  si, s_clear
    call DrawText2
    TEXT 120, 52, C_WHITE, s_world
    TEXT 168, 52, C_WHITE, [lv_name]
    TEXT 80, 72, C_WHITE, s_flagb
    mov  ax, [flag_bonus]
    NUMT 192, 72, 5
    TEXT 80, 84, C_WHITE, s_timeb
    mov  ax, [time_bonus]
    NUMT 192, 84, 5
    TEXT 80, 100, C_WHITE, s_score
    mov  ax, [score]
    NUMT 184, 100, 6
    TEXT 80, 112, C_YELLOW, s_hi
    mov  ax, [hiscore]
    NUMT 184, 112, 6
    cmp  byte [cur_level], NUM_LEVELS-1
    jb   .np
    TEXT 96, 132, C_YELLOW, s_thanks
.np:
    test word [win_timer], 32
    jnz  .nb
    TEXT 116, 152, C_WHITE, s_pressent
.nb:
    ret

WinFireworks:                   ; a new burst every 32 frames
    mov  ax, [win_timer]
    and  ax, 31
    JNEL  .r
    call Rand
    mov  al, ah
    xor  ah, ah
    add  ax, 32
    mov  [bst_x], ax
    call Rand
    mov  al, ah
    xor  ah, ah
    and  ax, 63
    add  ax, 50
    mov  [bst_y], ax
    call Rand
    mov  al, ah
    and  al, 7
    xor  ah, ah
    mov  si, ax
    mov  al, [fw_cols + si]
    mov  [bst_c], al
    call SpawnBurst
    SFX  5000, 0-300, 5
.r:
    ret