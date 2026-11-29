; ============================================================
; player.asm  -  player physics, blocks, health, death, flagpole,
;               timer and camera (Module 2)
; ============================================================

AddScore:                       ; AX = points (saturates at 65535)
    add  [score], ax
    jnc  .ok
    mov  word [score], 0FFFFh
.ok:
    ret

GiveCoin:
    push ax
    inc  byte [coins]
    mov  ax, 200
    call AddScore
    SFX  700, 0-30, 8
    cmp  byte [coins], 100
    jb   .ret
    mov  byte [coins], 0
    inc  byte [lives]
    SFX  1900, 0-40, 20
.ret:
    pop  ax
    ret

UpdateMario:
    cmp  byte [mario_dead], 0
    je   .alive
    jmp  UpdateDead
.alive:
    cmp  byte [invuln], 0
    je   .n
    dec  byte [invuln]
.n:
    call MarioInput
    call MarioJump
    call MarioMoveX
    call MarioMoveY
    call MarioCollect
    cmp  byte [state], ST_PLAYING
    jne  .ret
    cmp  word [mario_px], POLE_COL*16 - 4
    jl   .nofb
    call TouchPole              ; jumped clean over the pole: still counts
    ret
.nofb:
    cmp  byte [on_ground], 1
    jne  .ret
    cmp  word [mario_vx], 0
    je   .ret
    inc  byte [anim]
.ret:
    ret

MarioInput:
    mov  ax, [mario_vx]
    mov  bx, 384
    cmp  byte [keys + 1Dh], 1
    je   .run
    cmp  byte [keys + 2Ah], 1
    je   .run
    cmp  byte [keys + 2Ch], 1
    jne  .gotmax
.run:
    mov  bx, 640
.gotmax:
    cmp  byte [keys + 4Bh], 1
    jne  .notleft
    cmp  byte [keys + 4Dh], 1
    JEL   .friction
    sub  ax, ACCEL
    mov  dx, bx
    neg  dx
    cmp  ax, dx
    jge  .setfl
    mov  ax, dx
.setfl:
    mov  byte [face_left], 1
    jmp  .storevx
.notleft:
    cmp  byte [keys + 4Dh], 1
    jne  .friction
    add  ax, ACCEL
    cmp  ax, bx
    jle  .setfr
    mov  ax, bx
.setfr:
    mov  byte [face_left], 0
    jmp  .storevx
.friction:
    test ax, ax
    jz   .storevx
    js   .fneg
    sub  ax, FRIC
    jns  .storevx
    xor  ax, ax
    jmp  .storevx
.fneg:
    add  ax, FRIC
    js   .storevx
    xor  ax, ax
.storevx:
    mov  [mario_vx], ax
    ret

MarioJump:
    xor  al, al
    cmp  byte [keys + 39h], 1
    je   .jk
    cmp  byte [keys + 48h], 1
    je   .jk
    cmp  byte [keys + 2Dh], 1
    jne  .jkdone
.jk:
    mov  al, 1
.jkdone:
    mov  [jump_held], al
    test al, al
    JEL   .nojump
    cmp  byte [jump_prev], 0
    JNEL  .nojump
    cmp  byte [on_ground], 1
    jne  .nojump
    mov  ax, 0-JUMP_SMALL       ; small Mario jump speed
    cmp  word [mario_h], 32
    jne  .setvy
    mov  ax, 0-JUMP_BIG         ; Super Mario jumps a little higher
.setvy:
    mov  [mario_vy], ax
    mov  byte [on_ground], 0
    SFX  3977, 0-227, 10
.nojump:
    mov  al, [jump_held]
    mov  [jump_prev], al
    mov  ax, [mario_vy]
    test ax, ax
    jns  .fall
    cmp  byte [jump_held], 1
    je   .hold
    add  ax, 128                ; released early -> short hop
    jmp  .gdone
.hold:
    add  ax, 48
    jmp  .gdone
.fall:
    add  ax, 96
.gdone:
    cmp  ax, 1152
    jle  .vyok
    mov  ax, 1152
.vyok:
    mov  [mario_vy], ax
    ret

MarioMoveX:
    mov  ax, [mario_vx]
    mov  dx, ax
    mov  cl, 8
    sar  ax, cl
    add  [mario_fr], dl
    adc  [mario_px], ax
    mov  ax, [mario_vx]
    test ax, ax
    JEL   .camclamp
    JSL   .hleft
    mov  ax, [mario_px]
    add  ax, 13
    call MarioColSolid
    JAEL  .camclamp
    mov  ax, [mario_px]
    add  ax, 13
    mov  cl, 4
    shr  ax, cl
    shl  ax, cl
    sub  ax, 14
    mov  [mario_px], ax
    mov  byte [mario_fr], 0
    mov  word [mario_vx], 0
    jmp  .camclamp
.hleft:
    mov  ax, [mario_px]
    add  ax, 2
    call MarioColSolid
    jnc  .camclamp
    mov  ax, [mario_px]
    add  ax, 2
    mov  cl, 4
    shr  ax, cl
    inc  ax
    shl  ax, cl
    sub  ax, 2
    mov  [mario_px], ax
    mov  byte [mario_fr], 0
    mov  word [mario_vx], 0
.camclamp:
    mov  ax, [cam_px]
    sub  ax, 2
    cmp  [mario_px], ax
    jge  .ret
    mov  [mario_px], ax
    mov  byte [mario_fr], 0
    cmp  word [mario_vx], 0
    jge  .ret
    mov  word [mario_vx], 0
.ret:
    ret

MarioMoveY:
    mov  ax, [mario_vy]
    add  [mario_y], ax
    jc   .yok                   ; carry on a negative step = no underflow
    test ax, ax
    jns  .yok
    mov  word [mario_y], 0      ; hit the top of the screen: clamp
    mov  word [mario_vy], 0
.yok:
    mov  ax, [mario_y]
    mov  al, ah
    xor  ah, ah
    mov  si, ax                 ; si = feet in pixels
    cmp  word [mario_vy], 0
    JLL  .rising
    mov  dx, si
    call MarioRowSolid
    jnc  .air
    and  si, 0FFF0h             ; land on top of the tile
    mov  ax, si
    mov  cl, 8
    shl  ax, cl
    mov  [mario_y], ax
    mov  word [mario_vy], 0
    mov  byte [on_ground], 1
    ret
.air:
    mov  byte [on_ground], 0
    cmp  si, 214
    jb   .ret
    call PitDeath
.ret:
    ret
.rising:
    mov  byte [on_ground], 0
    mov  dx, si
    sub  dx, [mario_h]
    mov  [head_y], dx
    call MarioRowSolid
    jc   .bump
    ret
.bump:
    mov  dx, [head_y]
    mov  bx, [mario_px]
    add  bx, 8
    mov  ax, bx
    call SolidAt
    jc   .gotc
    mov  bx, [mario_px]
    add  bx, 2
    mov  ax, bx
    call SolidAt
    jc   .gotc
    mov  bx, [mario_px]
    add  bx, 13
.gotc:
    mov  cl, 4
    shr  bx, cl
    mov  [hit_col], bx
    mov  ax, [head_y]
    shr  ax, cl
    mov  [hit_row], ax
    mov  ax, [head_y]
    and  ax, 0FFF0h
    add  ax, 16
    add  ax, [mario_h]
    mov  cl, 8
    shl  ax, cl
    mov  [mario_y], ax
    mov  word [mario_vy], 0
    call HitBlock
    ret

MarioRowSolid:                  ; DX = pixel row -> carry if solid under either foot corner
    push ax
    mov  ax, [mario_px]
    add  ax, 2
    call SolidAt
    jc   .out
    mov  ax, [mario_px]
    add  ax, 13
    call SolidAt
.out:
    pop  ax
    ret

MarioColSolid:                  ; AX = x -> carry if solid at any body sample height
    push bx
    push cx
    push dx
    push si
    push di
    mov  di, ax
    mov  si, sample_offs
    mov  cx, 2
    cmp  word [mario_h], 32
    jne  .go
    mov  cx, 3
.go:
    mov  bx, [mario_y]
    mov  bl, bh
    xor  bh, bh
    dec  bx
.l:
    lodsb
    xor  ah, ah
    mov  dx, bx
    sub  dx, ax
    mov  ax, di
    call SolidAt
    jc   .hit
    loop .l
    clc
    jmp  .out
.hit:
    stc
.out:
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    ret

MarioCollect:                   ; coins, checkpoint and flagpole
    push ax
    push bx
    push cx
    push dx
    push si
    mov  si, sample_offs
    mov  cx, 2
    cmp  word [mario_h], 32
    jne  .go
    mov  cx, 3
.go:
    mov  bx, [mario_y]
    mov  bl, bh
    xor  bh, bh
    dec  bx
.l:
    lodsb
    xor  ah, ah
    mov  dx, bx
    sub  dx, ax
    mov  ax, [mario_px]
    add  ax, 4
    call CollectAt
    mov  ax, [mario_px]
    add  ax, 11
    call CollectAt
    loop .l
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

CollectAt:                      ; AX=x, DX=y. Preserves registers.
    push ax
    push bx
    call TileAt
    cmp  al, T_COIN
    je   .coin
    cmp  al, T_CHECK
    je   .check
    cmp  al, T_POLE
    JBL   .out
    cmp  al, T_FLAG
    JAL   .out
    call TouchPole
    jmp  .out
.coin:
    mov  bx, [tile_ptr]
    mov  byte [bx], T_SKY
    call GiveCoin
    jmp  .out
.check:
    mov  bx, [tile_ptr]
    mov  byte [bx], T_CHECKON
    mov  byte [check_on], 1
    SFX  1500, 0-50, 12
.out:
    pop  bx
    pop  ax
    ret

StartBump:                      ; make the block at [hit_col],[hit_row] hop
    mov  ax, [hit_col]
    mov  [bump_col], ax
    mov  ax, [hit_row]
    mov  [bump_row], ax
    mov  byte [bump_timer], 8
    ret

HitBlock:                       ; [hit_col], [hit_row]
    mov  ax, [hit_row]
    mov  cx, LEVEL_COLS
    mul  cx
    add  ax, [hit_col]
    add  ax, level_working
    mov  bx, ax
    mov  al, [bx]
    cmp  al, T_QUESTION
    je   .coin
    cmp  al, T_QMUSH
    JEL   .mush
    cmp  al, T_BRICK
    JEL   .brick
    SFX  4800, 0, 3             ; thud on any other solid
    ret
.coin:
    mov  byte [bx], T_USED
    call StartBump
    call GiveCoin
    mov  cl, 4
    mov  ax, [hit_col]
    shl  ax, cl
    mov  [fx_x], ax
    mov  ax, [hit_row]
    shl  ax, cl
    sub  ax, 16
    mov  [fx_y], ax
    mov  byte [fx_timer], 24
    ret
.mush:
    mov  byte [bx], T_USED
    call StartBump
    call SpawnMushroom
    SFX  2400, 0-60, 10
    ret
.brick:
    cmp  word [mario_h], 32     ; only Super Mario can break bricks
    jne  .small
    mov  byte [bx], T_SKY
    call BreakBrick
    mov  ax, 50
    call AddScore
    SFX  3000, 400, 6
    ret
.small:
    call StartBump
    SFX  4800, 0, 3
    ret

SpawnMushroom:
    mov  di, entities
    mov  cx, MAX_ENT
.f:
    cmp  byte [di + ENT_TYPE], 0
    je   .got
    add  di, ENT_SIZE
    loop .f
    ret
.got:
    mov  byte [di + ENT_TYPE], ET_MUSH
    mov  byte [di + ENT_ST], 0
    mov  byte [di + ENT_TM], 0
    mov  byte [di + ENT_XF], 0
    mov  cl, 4
    mov  ax, [hit_col]
    shl  ax, cl
    mov  [di + ENT_XP], ax
    mov  cl, 12
    mov  ax, [hit_row]
    shl  ax, cl                 ; row*16 px, as 8.8
    mov  [di + ENT_Y], ax
    mov  word [di + ENT_VX], 200
    mov  word [di + ENT_VY], 0
    ret

HurtMario:                      ; health: 2 hearts = Super, 1 heart = small
    cmp  byte [invuln], 0
    JNEL  .ret
    cmp  word [mario_h], 32
    jne  .die
    mov  word [mario_h], 16     ; Super -> small, blink for 90 frames
    mov  byte [invuln], 90
    SFX  1500, 120, 10
    ret
.die:
    call KillMario
.ret:
    ret

KillMario:
    mov  byte [mario_dead], 1
    mov  word [mario_vy], 0-1200
    mov  word [mario_vx], 0
    mov  word [dead_timer], 0
    SFX  1800, 60, 30
    ret

PitDeath:
    mov  byte [mario_dead], 1
    mov  word [mario_vy], 0
    mov  word [mario_vx], 0
    mov  word [dead_timer], 0
    SFX  1800, 60, 30
    ret

UpdateDead:
    inc  word [dead_timer]
    cmp  word [dead_timer], 20
    JBL   .ret
    mov  ax, [mario_vy]
    add  ax, 64
    mov  [mario_vy], ax
    add  [mario_y], ax
    cmp  word [mario_y], 0F000h
    jb   .chk
    test ax, ax
    js   .chk
    mov  word [mario_y], 0F000h
.chk:
    cmp  word [dead_timer], 130
    jb   .ret
    call LoseLife
.ret:
    ret

LoseLife:
    dec  byte [lives]
    jnz  .again
    mov  byte [state], ST_GAMEOVER
    call ShowGameOver
    ret
.again:
    call ResetLevel
    mov  al, 1                  ; "LIFE LOST!" screen
    call StartLife
    ret

TouchPole:                      ; flagpole scoring zones + time bonus
    cmp  byte [state], ST_PLAYING
    JNEL .ret0
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov  byte [state], ST_CLEAR
    mov  byte [invuln], 0
    mov  bl, [mario_y + 1]      ; feet y in pixels
    xor  bh, bh
    mov  si, pole_zones
.z:
    lodsw                       ; threshold
    mov  cx, ax
    lodsw                       ; points for this zone
    cmp  bx, cx
    jae  .z
    mov  [flag_bonus], ax
    call AddScore
    mov  dx, ax                 ; popup showing the zone points
    mov  ax, POLE_COL*16 + 10
    sub  bx, 24
    jns  .py
    xor  bx, bx
.py:
    call SpawnPopup
    mov  ax, [time_left]        ; time bonus: 10 points per second left
    mov  cx, 10
    mul  cx
    mov  [time_bonus], ax
    call AddScore
    mov  word [mario_px], POLE_COL*16 - 10
    mov  byte [mario_fr], 0
    mov  word [mario_vx], 0
    mov  word [mario_vy], 0
    mov  word [clear_timer], 0
    mov  word [win_timer], 0
    mov  byte [mario_hidden], 0
    mov  word [flag_y], 32
    SFX  4000, 0-100, 30
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
.ret0:
    ret

UpdateClear:
    inc  word [clear_timer]
    cmp  word [flag_y], 128     ; the flag slides down the pole with Mario
    jae  .fl
    add  word [flag_y], 2
.fl:
    mov  ax, [mario_y]
    mov  al, ah
    xor  ah, ah
    cmp  ax, 160
    jae  .walk
    mov  byte [on_ground], 0
    add  word [mario_y], 512     ; slide down the pole
    cmp  word [mario_y], 0A000h
    JBL   .ret
    mov  word [mario_y], 0A000h
    ret
.walk:
    mov  word [mario_y], 0A000h
    mov  byte [on_ground], 1
    mov  byte [face_left], 0
    mov  word [mario_vx], 1
    inc  byte [anim]
    cmp  word [mario_px], 2456
    jge  .hide
    add  word [mario_px], 2
    ret
.hide:
    mov  byte [mario_hidden], 1
    inc  word [win_timer]
    cmp  word [win_timer], 90
    jb   .ret
    call InitWin
.ret:
    ret

UpdateTimer:
    inc  word [frame]
    cmp  byte [mario_dead], 0
    JNEL  .ret
    inc  byte [tcnt]
    cmp  byte [tcnt], 24
    JBL   .ret
    mov  byte [tcnt], 0
    cmp  word [time_left], 0
    je   .ret
    dec  word [time_left]
    jz   .timeup
    cmp  word [time_left], 99   ; just dropped below 100: hurry warning
    jne  .ret
    SFX  900, 0-15, 40
    ret
.timeup:
    call KillMario
.ret:
    ret

UpdateEffects:
    cmp  byte [fx_timer], 0
    je   .a
    dec  byte [fx_timer]
.a:
    cmp  byte [bump_timer], 0
    je   .b
    dec  byte [bump_timer]
.b:
    call UpdateParticles
    ret

UpdateCamera:
    mov  ax, [mario_px]
    sub  ax, 144
    cmp  ax, [cam_px]
    jle  .done
    cmp  ax, CAM_MAX
    jle  .set
    mov  ax, CAM_MAX
.set:
    mov  [cam_px], ax
.done:
    ret
