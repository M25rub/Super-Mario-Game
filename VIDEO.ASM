; ============================================================
; video.asm  -  mode 13h graphics primitives (Module 1)
; All drawing goes to a back buffer at segment [bufseg]
; (CS + 1000h, i.e. the 64 KB right after the program) and is
; copied to A000h once per frame by Present.
; ============================================================

SetPalette:                     ; 26 game colours at DAC 0..25
    mov  dx, 3C8h
    xor  al, al
    out  dx, al
    inc  dx
    mov  si, palette
    mov  cx, 26*3
.l:
    lodsb
    out  dx, al
    loop .l
    ret

SetSkyPal:                      ; sky gradient of the current level -> DAC 200..209
    push ax
    push cx
    push dx
    push si
    mov  dx, 3C8h
    mov  al, 200
    out  dx, al
    inc  dx
    mov  si, [lv_sky]
    mov  cx, 10*3
.s:
    lodsb
    out  dx, al
    loop .s
    pop  si
    pop  dx
    pop  cx
    pop  ax
    ret

AnimPalette:                    ; cycle the question-block colour (DAC index 18)
    push ax
    push bx
    push cx
    push dx
    push si
    mov  al, [frame]
    mov  cl, 3
    shr  al, cl
    and  al, 7
    mov  bl, al
    shl  al, 1
    add  al, bl                 ; *3
    xor  ah, ah
    mov  si, q_pal
    add  si, ax
    mov  dx, 3C8h
    mov  al, 18
    out  dx, al
    inc  dx
    lodsb
    out  dx, al
    lodsb
    out  dx, al
    lodsb
    out  dx, al
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

WaitVSync:
    mov  dx, 3DAh
.w1:
    in   al, dx
    test al, 8
    jnz  .w1
.w2:
    in   al, dx
    test al, 8
    jz   .w2
    ret

Present:                        ; copy back buffer to the screen
    push ax
    push cx
    push si
    push di
    push ds
    push es
    mov  ax, [bufseg]
    mov  ds, ax
    mov  ax, VIDEO_SEG
    mov  es, ax
    xor  si, si
    xor  di, di
    mov  cx, 32000
    cld
    rep  movsw
    pop  es
    pop  ds
    pop  di
    pop  si
    pop  cx
    pop  ax
    ret

ClearBuf:                       ; AL = color
    push ax
    push cx
    push di
    push es
    mov  ah, al
    mov  es, [bufseg]
    xor  di, di
    mov  cx, 32000
    cld
    rep  stosw
    pop  es
    pop  di
    pop  cx
    pop  ax
    ret

DrawSky:                        ; 10 vertical gradient bands (DAC 200..209)
    push ax
    push cx
    push di
    push es
    mov  es, [bufseg]
    xor  di, di
    mov  al, 200
    mov  cx, 10
    cld
.b:
    push cx
    mov  ah, al
    mov  cx, 3200               ; 20 rows * 320 / 2
    rep  stosw
    pop  cx
    inc  al
    loop .b
    pop  es
    pop  di
    pop  cx
    pop  ax
    ret

; FillRect(x, y, w, h, color): push in that order. Clips to screen.
FillRect:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    mov  si, [bp+12]
    mov  bx, [bp+10]
    mov  dx, [bp+8]
    mov  cx, [bp+6]
    test si, si
    jns  .x_ok
    add  dx, si
    xor  si, si
.x_ok:
    mov  ax, si
    add  ax, dx
    cmp  ax, SCREEN_W
    jle  .w_ok
    mov  dx, SCREEN_W
    sub  dx, si
.w_ok:
    cmp  dx, 0
    JLEL  .exit
    cmp  cx, 0
    jle  .exit
    mov  es, [bufseg]
    cld
.row:
    cmp  bx, SCREEN_H
    jae  .next_row
    mov  ax, bx
    push dx
    mov  dx, SCREEN_W
    mul  dx
    pop  dx
    add  ax, si
    mov  di, ax
    push cx
    mov  cx, dx
    mov  al, [bp+4]
    rep  stosb
    pop  cx
.next_row:
    inc  bx
    dec  cx
    jnz  .row
.exit:
    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret

; DrawSprite: AX=x, BX=y (signed screen px), SI=16x16 char sprite, DL=1 flip
; '.' = transparent, 'A'.. = palette index. Preserves all registers.
DrawSprite:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    mov  [sp_x], ax
    mov  [sp_y], bx
    mov  [sp_flip], dl
    mov  [sp_ptr], si
    xor  cx, cx
    test ax, ax
    jns  .cs_ok
    neg  ax
    mov  cx, ax
    cmp  cx, 16
    JGEL .out
.cs_ok:
    mov  [sp_cs], cx
    mov  ax, [sp_x]
    add  ax, 16
    mov  dx, 16
    cmp  ax, SCREEN_W
    jle  .ce_ok
    mov  dx, SCREEN_W
    sub  dx, [sp_x]
.ce_ok:
    sub  dx, cx
    JLEL .out
    mov  [sp_cnt], dx
    mov  es, [bufseg]
    mov  word [sp_rows], 16
.row:
    mov  ax, [sp_y]
    cmp  ax, SCREEN_H
    JAEL .nextrow
    mov  cx, SCREEN_W
    mul  cx
    add  ax, [sp_x]
    add  ax, [sp_cs]
    mov  di, ax
    mov  cx, [sp_cnt]
    mov  ax, [sp_cs]
    cmp  byte [sp_flip], 0
    jne  .flipped
    mov  si, [sp_ptr]
    add  si, ax
    mov  dx, 1
    jmp  .pix
.flipped:
    mov  si, [sp_ptr]
    add  si, 15
    sub  si, ax
    mov  dx, -1
.pix:
    mov  al, [si]
    add  si, dx
    cmp  al, 'A'
    jb   .skip
    sub  al, 'A'
    mov  [es:di], al
.skip:
    inc  di
    loop .pix
.nextrow:
    add  word [sp_ptr], 16
    inc  word [sp_y]
    dec  word [sp_rows]
    jz   .out
    jmp  .row
.out:
    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

; DrawChar: AL = char, uses t_x,t_y,t_col. Preserves registers.
DrawChar:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    xor  ah, ah
    mov  cl, 3
    shl  ax, cl
    add  ax, [font_off]
    mov  si, ax
    push ds
    mov  ds, [font_seg]
    mov  ax, cs
    mov  es, ax
    mov  di, font_tmp
    mov  cx, 8
    cld
    rep  movsb
    pop  ds
    mov  es, [bufseg]
    mov  ax, [t_y]
    mov  cx, SCREEN_W
    mul  cx
    add  ax, [t_x]
    mov  di, ax
    mov  si, font_tmp
    mov  bx, 8
.row:
    lodsb
    mov  dh, al
    mov  cx, 8
    push di
.px:
    shl  dh, 1
    jnc  .skip
    mov  al, [t_col]
    mov  [es:di], al
.skip:
    inc  di
    loop .px
    pop  di
    add  di, SCREEN_W
    dec  bx
    jnz  .row
    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

; DrawChar2: same as DrawChar but every pixel is 2x2
DrawChar2:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    xor  ah, ah
    mov  cl, 3
    shl  ax, cl
    add  ax, [font_off]
    mov  si, ax
    push ds
    mov  ds, [font_seg]
    mov  ax, cs
    mov  es, ax
    mov  di, font_tmp
    mov  cx, 8
    cld
    rep  movsb
    pop  ds
    mov  es, [bufseg]
    mov  ax, [t_y]
    mov  cx, SCREEN_W
    mul  cx
    add  ax, [t_x]
    mov  di, ax
    mov  si, font_tmp
    mov  bx, 8
.row:
    lodsb
    mov  dh, al
    mov  cx, 8
    push di
.px:
    shl  dh, 1
    jnc  .skip
    mov  al, [t_col]
    mov  [es:di], al
    mov  [es:di+1], al
    mov  [es:di+SCREEN_W], al
    mov  [es:di+SCREEN_W+1], al
.skip:
    add  di, 2
    loop .px
    pop  di
    add  di, SCREEN_W*2
    dec  bx
    JNEL  .row
    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

DrawText:                       ; SI = zero-terminated string
    push ax
    push si
.l:
    lodsb
    test al, al
    jz   .done
    call DrawChar
    add  word [t_x], 8
    jmp  .l
.done:
    pop  si
    pop  ax
    ret

DrawText2:                      ; SI = zero-terminated string, double size
    push ax
    push si
.l:
    lodsb
    test al, al
    jz   .done
    call DrawChar2
    add  word [t_x], 16
    jmp  .l
.done:
    pop  si
    pop  ax
    ret

NumToStr:                       ; AX=value, CX=digits -> SI=num_buf
    push ax
    push bx
    push cx
    push dx
    push di
    mov  di, num_buf
    add  di, cx
    mov  byte [di], 0
    mov  bx, 10
.l:
    xor  dx, dx
    div  bx
    add  dl, '0'
    dec  di
    mov  [di], dl
    loop .l
    pop  di
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    mov  si, num_buf
    ret
