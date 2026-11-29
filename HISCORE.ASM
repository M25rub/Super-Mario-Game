; ============================================================
; hiscore.asm  -  saved high score in MARIO.HI (Module 1, bonus)
; Uses DOS INT 21h file functions: 3Ch create, 3Dh open,
; 3Fh read, 40h write, 3Eh close. The file holds one word.
; ============================================================

LoadHi:
    mov  ax, 3D00h              ; open for reading
    mov  dx, hi_file
    int  21h
    jc   .r                     ; no file yet: keep 0
    mov  bx, ax
    mov  ah, 3Fh
    mov  cx, 2
    mov  dx, hiscore
    int  21h
    mov  ah, 3Eh
    int  21h
.r:
    ret

SaveHi:
    push ax
    push bx
    push cx
    push dx
    mov  ah, 3Ch                ; create / truncate
    xor  cx, cx
    mov  dx, hi_file
    int  21h
    jc   .r
    mov  bx, ax
    mov  ah, 40h
    mov  cx, 2
    mov  dx, hiscore
    int  21h
    mov  ah, 3Eh
    int  21h
.r:
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret

UpdateHi:                       ; new record -> remember it and save it
    mov  ax, [score]
    cmp  ax, [hiscore]
    jbe  .r
    mov  [hiscore], ax
    call SaveHi
.r:
    ret
