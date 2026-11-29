; ============================================================
; effects.asm  -  brick debris, score pop-ups, fireworks (Module 3)
; ============================================================

ClearParts:
    push ax
    push cx
    push di
    push es
    push ds
    pop  es
    mov  di, particles
    mov  cx, MAX_PT*PT_SIZE
    xor  al, al
    cld
    rep  stosb
    pop  es
    pop  di
    pop  cx
    pop  ax
    ret

FindPart:                       ; -> DI = free slot, carry set if none
    mov  di, particles
    mov  cx, MAX_PT
.f:
    cmp  byte [di + PT_TYPE], 0
    je   .got
    add  di, PT_SIZE
    loop .f
    stc
    ret
.got:
    clc
    ret

SpawnPopup:                     ; AX = world x, BX = y px, DX = value
    call FindPart
    jc   .r
    mov  byte [di + PT_TYPE], 2
    mov  byte [di + PT_LIFE], 45
    mov  byte [di + PT_XF], 0
    mov  [di + PT_X], ax
    mov  ah, bl
    xor  al, al
    mov  [di + PT_Y], ax
    mov  word [di + PT_VX], 0
    mov  word [di + PT_VY], 0-70
    mov  [di + PT_VAL], dx
.r:
    ret

BreakBrick:                     ; [hit_col],[hit_row]: four flying pieces
    mov  si, brick_tab
    mov  dx, 4
.l:
    call FindPart
    JBL   .done
    mov  byte [di + PT_TYPE], 1
    mov  byte [di + PT_LIFE], 70
    mov  byte [di + PT_XF], 0
    mov  cl, 4
    mov  ax, [hit_col]
    shl  ax, cl
    add  ax, [si]
    mov  [di + PT_X], ax
    mov  ax, [hit_row]
    shl  ax, cl
    add  ax, [si + 2]
    mov  ah, al
    xor  al, al
    mov  [di + PT_Y], ax
    mov  ax, [si + 4]
    mov  [di + PT_VX], ax
    mov  ax, [si + 6]
    mov  [di + PT_VY], ax
    add  si, 8
    dec  dx
    JNEL  .l
.done:
    ret

SpawnBurst:                     ; firework at [bst_x],[bst_y], colour [bst_c]
    mov  si, burst_tab
    mov  dx, 16
.l:
    call FindPart
    JBL   .r
    mov  byte [di + PT_TYPE], 3
    mov  byte [di + PT_LIFE], 34
    mov  byte [di + PT_XF], 0
    mov  ax, [bst_x]
    mov  [di + PT_X], ax
    mov  ax, [bst_y]
    mov  ah, al
    xor  al, al
    mov  [di + PT_Y], ax
    lodsw
    mov  [di + PT_VX], ax
    lodsw
    mov  [di + PT_VY], ax
    mov  al, [bst_c]
    xor  ah, ah
    mov  [di + PT_VAL], ax
    dec  dx
    JNEL  .l
.r:
    ret

UpdateParticles:
    mov  bx, particles
    mov  cx, MAX_PT
.l:
    cmp  byte [bx + PT_TYPE], 0
    JEL   .n
    dec  byte [bx + PT_LIFE]
    jnz  .a
    mov  byte [bx + PT_TYPE], 0
    jmp  .n
.a:
    mov  ax, [bx + PT_VX]
    mov  dx, ax
    mov  al, ah
    cbw
    add  [bx + PT_XF], dl
    adc  [bx + PT_X], ax
    mov  ax, [bx + PT_VY]
    mov  dl, [bx + PT_TYPE]
    cmp  dl, 2
    je   .nog
    mov  si, 40                 ; gravity for brick pieces
    cmp  dl, 3
    jne  .g
    mov  si, 18                 ; lighter for sparks
.g:
    add  ax, si
    mov  [bx + PT_VY], ax
.nog:
    add  [bx + PT_Y], ax
    cmp  byte [bx + PT_Y + 1], 200
    jb   .n
    mov  byte [bx + PT_TYPE], 0
.n:
    add  bx, PT_SIZE
    LOOPL .l
    ret

DrawParticles:
    mov  bx, particles
    mov  cx, MAX_PT
.l:
    cmp  byte [bx + PT_TYPE], 0
    je   .n
    push bx
    push cx
    call DrawOnePart
    pop  cx
    pop  bx
.n:
    add  bx, PT_SIZE
    loop .l
    ret

DrawOnePart:                    ; BX = particle
    mov  ax, [bx + PT_X]
    sub  ax, [cam_px]
    mov  [d_px], ax
    mov  ax, [bx + PT_Y]
    mov  al, ah
    xor  ah, ah
    add  ax, DRAW_Y
    mov  [d_py], ax
    mov  al, [bx + PT_TYPE]
    cmp  al, 2
    JEL   .popup
    cmp  al, 3
    JEL   .spark
    push word [d_px]            ; brick piece: dark outline + orange fill
    push word [d_py]
    PUSHI 8
    PUSHI 8
    PUSHI C_DKBROWN
    call FillRect
    add  sp, 10
    mov  ax, [d_px]
    inc  ax
    push ax
    mov  ax, [d_py]
    inc  ax
    push ax
    PUSHI 6
    PUSHI 6
    PUSHI C_ORANGE
    call FillRect
    add  sp, 10
    ret
.spark:
    push word [d_px]
    push word [d_py]
    PUSHI 2
    PUSHI 2
    mov  ax, [bx + PT_VAL]
    push ax
    call FillRect
    add  sp, 10
    ret
.popup:
    cmp  word [d_px], 0
    JLL   .pr
    cmp  word [d_px], 288
    JGEL  .pr
    mov  ax, [d_px]
    inc  ax
    mov  [t_x], ax
    mov  ax, [d_py]
    inc  ax
    mov  [t_y], ax
    mov  byte [t_col], C_BLACK
    mov  ax, [bx + PT_VAL]
    mov  cx, 3
    cmp  ax, 1000
    jb   .p3
    mov  cx, 4
.p3:
    call NumToStr
    call DrawText
    mov  ax, [d_px]
    mov  [t_x], ax
    mov  ax, [d_py]
    mov  [t_y], ax
    mov  byte [t_col], C_WHITE
    call DrawText
.pr:
    ret
