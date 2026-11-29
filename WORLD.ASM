; ============================================================
; world.asm  -  game/level setup and tile access (Module 2)
; ============================================================

NewGame:
    mov  byte [lives], 3
    mov  word [score], 0
    mov  byte [coins], 0
    mov  byte [check_on], 0
    mov  byte [paused], 0
    mov  byte [cur_level], 0
    call ResetLevel
    ret

; LoadLevelPtrs: copy the 7 pointers of level [cur_level] from
; level_tab into lv_pits .. lv_sky
LoadLevelPtrs:
    push ax
    push cx
    push si
    push di
    push es
    mov  al, [cur_level]
    mov  cl, 14                 ; 7 words per level
    mul  cl
    mov  si, level_tab
    add  si, ax
    push ds
    pop  es
    mov  di, lv_pits
    mov  cx, 7
    cld
    rep  movsw
    pop  es
    pop  di
    pop  si
    pop  cx
    pop  ax
    ret

NextLevel:                      ; level complete -> next world, keep score/lives/size
    push word [mario_h]
    inc  byte [cur_level]
    mov  byte [check_on], 0
    call ResetLevel
    pop  word [mario_h]
    xor  al, al                 ; "GET READY!"
    call StartLife
    ret

ResetLevel:
    call LoadLevelPtrs
    call SetSkyPal
    push ds
    pop  es                     ; es = cs (== ds)
    cld
    ; fill: sky above, ground below
    mov  di, level_working
    xor  ax, ax
    mov  cx, LEVEL_COLS*10/2
    rep  stosw
    mov  ax, 0101h
    mov  cx, LEVEL_COLS*2/2
    rep  stosw

    ; pits: col, width
    mov  si, [lv_pits]
.pit:
    lodsb
    cmp  al, 0FFh
    je   .pits_done
    xor  ah, ah
    mov  di, level_working + LEVEL_COLS*10
    add  di, ax
    lodsb
    xor  ah, ah
    mov  cx, ax
.pc:
    mov  byte [di], 0
    mov  byte [di + LEVEL_COLS], 0
    inc  di
    loop .pc
    jmp  .pit
.pits_done:

    ; pipes: col, height
    mov  si, [lv_pipes]
.pipe:
    lodsb
    cmp  al, 0FFh
    JEL   .pipes_done
    xor  ah, ah
    mov  bx, ax
    lodsb
    xor  ah, ah
    mov  cx, ax
    mov  ax, 10
    sub  ax, cx
    mov  dx, LEVEL_COLS
    mul  dx
    add  ax, bx
    add  ax, level_working
    mov  di, ax
    mov  byte [di], T_PIPETL
    mov  byte [di+1], T_PIPETR
    dec  cx
    JEL   .pipe
.pb:
    add  di, LEVEL_COLS
    mov  byte [di], T_PIPEL
    mov  byte [di+1], T_PIPER
    loop .pb
    jmp  .pipe
.pipes_done:

    ; stairs: col, height
    mov  si, [lv_stairs]
.stair:
    lodsb
    cmp  al, 0FFh
    je   .stairs_done
    xor  ah, ah
    mov  di, level_working + LEVEL_COLS*9
    add  di, ax
    lodsb
    xor  ah, ah
    mov  cx, ax
.sb:
    mov  byte [di], T_STAIR
    sub  di, LEVEL_COLS
    loop .sb
    jmp  .stair
.stairs_done:

    ; objects: col, row, tile
    mov  si, [lv_objs]
.obj:
    lodsb
    cmp  al, 0FFh
    je   .objs_done
    xor  ah, ah
    mov  bx, ax
    lodsb
    xor  ah, ah
    mov  dx, LEVEL_COLS
    mul  dx
    add  ax, bx
    add  ax, level_working
    mov  di, ax
    lodsb
    mov  [di], al
    jmp  .obj
.objs_done:

    cmp  byte [check_on], 0     ; checkpoint already reached: show it raised
    je   .nochk
    mov  byte [level_working + LEVEL_COLS*9 + CHECK_COL], T_CHECKON
.nochk:

    ; flagpole (the flag itself is a sprite that slides down, see DrawFlag)
    mov  di, level_working + LEVEL_COLS + POLE_COL
    mov  byte [di], T_POLETOP
    mov  cx, 8
.pole:
    add  di, LEVEL_COLS
    mov  byte [di], T_POLE
    loop .pole

    ; entities: enemy list = col, type
    mov  di, entities
    xor  al, al
    mov  cx, MAX_ENT*ENT_SIZE
    rep  stosb
    mov  si, [lv_enemies]
    mov  di, entities
.gm:
    lodsb
    cmp  al, 0FFh
    je   .gm_done
    xor  ah, ah
    mov  cl, 4
    shl  ax, cl
    mov  [di + ENT_XP], ax
    lodsb
    mov  [di + ENT_TYPE], al
    mov  word [di + ENT_Y], 160*256
    mov  word [di + ENT_VX], 0-128
    add  di, ENT_SIZE
    jmp  .gm
.gm_done:

    ; mario
    mov  word [mario_px], 32
    mov  byte [mario_fr], 0
    mov  word [mario_y], 160*256
    mov  word [mario_vx], 0
    mov  word [mario_vy], 0
    mov  word [mario_h], 16
    mov  byte [on_ground], 0
    mov  byte [face_left], 0
    mov  byte [invuln], 0
    mov  byte [mario_dead], 0
    mov  word [dead_timer], 0
    mov  byte [mario_hidden], 0
    mov  byte [jump_prev], 1
    mov  word [cam_px], 0
    mov  word [time_left], 300
    mov  byte [tcnt], 0
    mov  byte [fx_timer], 0
    mov  byte [bump_timer], 0
    mov  word [flag_y], 32
    cmp  byte [check_on], 0     ; respawn at the checkpoint
    je   .spawned
    mov  word [mario_px], CHECK_COL*16
    mov  word [cam_px], CHECK_COL*16 - 100
    mov  bx, entities           ; enemies behind the checkpoint are gone
    mov  cx, MAX_ENT
.ec:
    mov  ax, [bx + ENT_XP]
    cmp  ax, [mario_px]
    jge  .ec2
    mov  byte [bx + ENT_TYPE], 0
.ec2:
    add  bx, ENT_SIZE
    loop .ec
.spawned:
    call ClearParts
    ret

; ============================================================
; TILE ACCESS
; ============================================================
; TileAt: AX=x px, DX=y px -> AL=tile, [tile_ptr]=address (0 if none)
; Off the bottom/top = sky, off the sides = wall. Preserves all but AX.
TileAt:
    push bx
    push cx
    push dx
    mov  word [tile_ptr], 0
    cmp  dx, 192
    jae  .sky
    cmp  ax, LEVEL_W_PX
    jae  .wall
    mov  cl, 4
    shr  ax, cl                 ; col
    mov  bx, dx
    shr  bx, cl                 ; row
    push ax
    mov  ax, bx
    mov  cx, LEVEL_COLS
    mul  cx
    pop  bx
    add  ax, bx
    add  ax, level_working
    mov  bx, ax
    mov  [tile_ptr], bx
    mov  al, [bx]
    jmp  .out
.sky:
    xor  al, al
    jmp  .out
.wall:
    mov  al, T_STAIR
.out:
    pop  dx
    pop  cx
    pop  bx
    ret

SolidAt:                        ; AX=x, DX=y -> carry if solid
    call TileAt
    cmp  al, T_GROUND
    jb   .no
    cmp  al, T_PIPER
    ja   .no
    stc
    ret
.no:
    clc
    ret
