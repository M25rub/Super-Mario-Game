; ============================================================
; sound.asm  -  PC speaker effects (PIT channel 2) + RNG (Module 1)
; ============================================================

; PlaySfx: AX = start divisor (1193180/Hz), BX = divisor step per frame
;          (negative = pitch rises), CX = length in frames
PlaySfx:
    mov  [sfx_freq], ax
    mov  [sfx_step], bx
    mov  [sfx_time], cx
    push ax
    mov  al, 0B6h
    out  43h, al
    pop  ax
    out  42h, al
    mov  al, ah
    out  42h, al
    in   al, 61h
    or   al, 3
    out  61h, al
    ret

UpdateSfx:
    cmp  word [sfx_time], 0
    je   .r
    dec  word [sfx_time]
    jnz  .on
    call SfxOff
    ret
.on:
    mov  ax, [sfx_freq]
    add  ax, [sfx_step]
    mov  [sfx_freq], ax
    out  42h, al
    mov  al, ah
    out  42h, al
.r:
    ret

SfxOff:
    mov  word [sfx_time], 0
    push ax
    in   al, 61h
    and  al, 0FCh
    out  61h, al
    pop  ax
    ret

Rand:                           ; AX = pseudo random 16 bit (clobbers DX)
    mov  ax, [seed]
    mov  dx, 25173
    mul  dx
    add  ax, 13849
    mov  [seed], ax
    ret
