; ============================================================
; enemy.asm  -  Goomba, Koopa, Koopa shell, mushroom (Module 3)
;
; Shell rules:
;   stationary : harmless. Touch from the side or stomp -> kicked,
;                slides away from Mario at 3 px/frame, +400.
;   sliding    : bounces off walls, removes every Goomba/Koopa/shell
;                it touches (+500 each), hurts Mario on side contact.
;                Stomping it stops it (+100).
;   After every kick/stop the shell ignores Mario for 8 frames.
; ============================================================

UpdateEntities:
    mov  bx, entities
    mov  cx, MAX_ENT
.loop:
    push bx
    push cx
    cmp  byte [bx + ENT_TYPE], 0
    je   .next
    call UpdateOneEntity
.next:
    pop  cx
    pop  bx
    add  bx, ENT_SIZE
    loop .loop
    ret

EntMoveX:                       ; BX = entity, AX = signed 8.8 delta
    push cx
    push dx
    mov  dx, ax
    mov  cl, 8
    sar  ax, cl
    add  [bx + ENT_XF], dl
    adc  [bx + ENT_XP], ax
    pop  dx
    pop  cx
    ret

UpdateOneEntity:
    mov  ax, [bx + ENT_XP]
    sub  ax, [cam_px]
    cmp  ax, 350
    jle  .near
    ret                         ; asleep until the camera gets close
.near:
    cmp  ax, -48
    jge  .inrange
    mov  byte [bx + ENT_TYPE], 0
    ret
.inrange:
    cmp  byte [bx + ENT_ST], 1  ; squashed goomba: wait, then vanish
    jne  .active
    dec  byte [bx + ENT_TM]
    jnz  .ret1
    mov  byte [bx + ENT_TYPE], 0
.ret1:
    ret
.active:
    cmp  byte [bx + ENT_TYPE], ET_SHELL
    jne  .move
    cmp  byte [bx + ENT_TM], 0  ; kick grace counts down
    je   .nogr
    dec  byte [bx + ENT_TM]
.nogr:
    cmp  word [bx + ENT_VX], 0
    je   .move
    cmp  ax, 330                ; sliding shell left the screen on the right
    jle  .move
    mov  byte [bx + ENT_TYPE], 0
    ret
.move:
    mov  ax, [bx + ENT_VX]
    call EntMoveX
    mov  ax, [bx + ENT_VX]
    test ax, ax
    js   .left
    mov  ax, [bx + ENT_XP]
    add  ax, 15
    jmp  .probe
.left:
    mov  ax, [bx + ENT_XP]
.probe:
    mov  dx, [bx + ENT_Y]
    mov  dl, dh
    xor  dh, dh
    sub  dx, 2
    call SolidAt
    jnc  .xok
    mov  ax, [bx + ENT_VX]      ; hit a wall: turn around and step back
    neg  ax
    mov  [bx + ENT_VX], ax
    call EntMoveX
.xok:
    ; ---- ledge check (walking goombas and koopas only) ----
    mov  al, [bx + ENT_TYPE]
    cmp  al, ET_GOOMBA
    je   .ledge
    cmp  al, ET_KOOPA
    JNEL  .noledge
.ledge:
    cmp  word [bx + ENT_VY], 0
    JNEL  .noledge               ; in the air -> nothing to check
    mov  ax, [bx + ENT_XP]
    cmp  word [bx + ENT_VX], 0
    jl   .lead_left
    add  ax, 11                 ; walking right: leading foot
    jmp  .lead_do
.lead_left:
    add  ax, 4                  ; walking left: leading foot
.lead_do:
    mov  dx, [bx + ENT_Y]
    mov  dl, dh
    xor  dh, dh                 ; dx = feet row in pixels
    call SolidAt
    jc   .noledge               ; ground under the leading foot, keep going
    mov  ax, [bx + ENT_VX]      ; no ground ahead: turn around
    neg  ax
    mov  [bx + ENT_VX], ax
    call EntMoveX
.noledge:
    mov  ax, [bx + ENT_VY]
    add  ax, 51
    cmp  ax, 1152
    jle  .vyok
    mov  ax, 1152
.vyok:
    mov  [bx + ENT_VY], ax
    add  [bx + ENT_Y], ax
    test ax, ax
    JSL   .nolanding
    mov  dx, [bx + ENT_Y]
    mov  dl, dh
    xor  dh, dh
    mov  ax, [bx + ENT_XP]
    add  ax, 4
    call SolidAt
    jc   .land
    mov  ax, [bx + ENT_XP]
    add  ax, 11
    call SolidAt
    jnc  .nolanding
.land:
    mov  ax, [bx + ENT_Y]
    and  ax, 0F000h
    mov  [bx + ENT_Y], ax
    mov  word [bx + ENT_VY], 0
.nolanding:
    cmp  byte [bx + ENT_Y + 1], 214
    jb   .alive
    mov  byte [bx + ENT_TYPE], 0
    ret
.alive:
    cmp  byte [bx + ENT_TYPE], ET_SHELL
    jne  .col
    cmp  word [bx + ENT_VX], 0
    je   .col
    call ShellHits
    cmp  byte [bx + ENT_TYPE], 0
    je   .done
.col:
    call EntMarioCollide
.done:
    ret

; ShellHits: BX = sliding shell. Removes every enemy it overlaps.
ShellHits:
    push cx
    push si
    mov  si, entities
    mov  cx, MAX_ENT
.l:
    cmp  si, bx
    JEL   .n
    mov  al, [si + ENT_TYPE]
    cmp  al, ET_GOOMBA
    je   .chk
    cmp  al, ET_KOOPA
    je   .chk
    cmp  al, ET_SHELL
    je   .chk
    jmp  .n
.chk:
    cmp  byte [si + ENT_ST], 0  ; already squashed
    JNEL  .n
    mov  ax, [si + ENT_XP]
    sub  ax, [bx + ENT_XP]
    jns  .ax
    neg  ax
.ax:
    cmp  ax, 14
    JGEL  .n
    mov  al, [si + ENT_Y + 1]
    xor  ah, ah
    mov  dl, [bx + ENT_Y + 1]
    xor  dh, dh
    sub  ax, dx
    jns  .ay
    neg  ax
.ay:
    cmp  ax, 14
    JGEL  .n
    mov  byte [si + ENT_TYPE], 0    ; hit! enemy is removed
    mov  ax, 500
    call AddScore
    SFX  2500, 150, 8
    push bx
    push cx
    push si
    mov  ax, [si + ENT_XP]
    mov  bl, [si + ENT_Y + 1]
    xor  bh, bh
    sub  bx, 16
    mov  dx, 500
    call SpawnPopup
    pop  si
    pop  cx
    pop  bx
.n:
    add  si, ENT_SIZE
    LOOPL .l
    pop  si
    pop  cx
    ret

EntMarioCollide:                ; BX = entity
    cmp  byte [mario_dead], 0
    JNEL .ret
    cmp  byte [state], ST_PLAYING
    JNEL .ret
    mov  ax, [mario_px]
    add  ax, 2
    mov  cx, [bx + ENT_XP]
    add  cx, 14
    cmp  ax, cx
    JGL  .ret
    mov  ax, [mario_px]
    add  ax, 13
    mov  cx, [bx + ENT_XP]
    inc  cx
    cmp  ax, cx
    JLL  .ret
    mov  ax, [mario_y]
    mov  al, ah
    xor  ah, ah
    mov  dx, ax                 ; mario feet
    sub  ax, [mario_h]          ; mario top
    mov  cx, [bx + ENT_Y]
    mov  cl, ch
    xor  ch, ch                 ; entity feet
    cmp  ax, cx
    JGEL .ret
    sub  cx, 16                 ; entity top
    cmp  dx, cx
    JLEL .ret
    mov  al, [bx + ENT_TYPE]
    cmp  al, ET_MUSH
    JEL  .mushroom
    cmp  al, ET_SHELL
    JEL  .shell
    cmp  byte [bx + ENT_ST], 0
    JNEL .ret
    cmp  word [mario_vy], 0     ; goomba / koopa
    JLEL  .hurt
    mov  ax, dx
    sub  ax, cx                 ; feet - enemy top
    cmp  ax, 12
    JGL   .hurt
    mov  word [mario_vy], 0-900 ; stomped!
    mov  ax, 100
    call AddScore
    SFX  1500, 100, 6
    cmp  byte [bx + ENT_TYPE], ET_KOOPA
    jne  .goomba
    mov  byte [bx + ENT_TYPE], ET_SHELL ; koopa hides in its shell
    mov  word [bx + ENT_VX], 0
    mov  byte [bx + ENT_XF], 0
    mov  byte [bx + ENT_TM], SHELL_GRACE
    jmp  .pop100
.goomba:
    mov  byte [bx + ENT_ST], 1
    mov  byte [bx + ENT_TM], 25
    mov  word [bx + ENT_VX], 0
.pop100:
    mov  dx, 100
.popup:                         ; DX = value, CX = entity top
    push bx
    mov  ax, [bx + ENT_XP]
    mov  bx, cx
    call SpawnPopup
    pop  bx
    ret
.hurt:
    call HurtMario
    ret

.shell:
    cmp  byte [bx + ENT_TM], 0  ; grace frames: ignore Mario
    JNEL .ret
    mov  si, dx
    sub  si, cx                 ; si = feet - shell top (small = stomp)
    cmp  word [bx + ENT_VX], 0
    JNEL  .moving
    ; stationary shell: kick it away from Mario
    mov  ax, [mario_px]
    add  ax, 8
    mov  di, [bx + ENT_XP]
    add  di, 8
    mov  word [bx + ENT_VX], SHELL_SPEED
    cmp  ax, di
    jl   .kdir                  ; Mario is left of it -> slides right
    mov  word [bx + ENT_VX], 0-SHELL_SPEED
.kdir:
    mov  byte [bx + ENT_TM], SHELL_GRACE
    cmp  word [mario_vy], 0
    jle  .nob
    cmp  si, 12
    jg   .nob
    mov  word [mario_vy], 0-700 ; kicked by stomping: small bounce
.nob:
    mov  ax, 400
    call AddScore
    SFX  2000, 0-80, 6
    mov  dx, 400
    jmp  .popup
.moving:
    cmp  word [mario_vy], 0     ; sliding shell: stomp stops it,
    JLEL  .hurt                  ; side contact hurts
    cmp  si, 12
    JGL   .hurt
    mov  word [bx + ENT_VX], 0
    mov  byte [bx + ENT_XF], 0
    mov  byte [bx + ENT_TM], SHELL_GRACE
    mov  word [mario_vy], 0-900
    mov  ax, 100
    call AddScore
    SFX  1500, 100, 6
    mov  dx, 100
    jmp  .popup

.mushroom:
    mov  byte [bx + ENT_TYPE], 0
    mov  ax, 1000
    call AddScore
    mov  word [mario_h], 32
    SFX  3000, 0-90, 18
    mov  ax, [mario_px]
    mov  bx, [mario_y]
    mov  bl, bh
    xor  bh, bh
    sub  bx, 44
    jns  .py
    xor  bx, bx
.py:
    mov  dx, 1000
    call SpawnPopup
.ret:
    ret
