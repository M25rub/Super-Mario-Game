; ============================================================
; input.asm  -  INT 09h handler + Enter edge detect (Module 1)
; keys[scancode] = 1 while the key is held, 0 when released.
; ============================================================

kbd_isr:
    push ax
    push bx
    push ds
    push cs
    pop  ds
    in   al, 60h
    cmp  al, 0E0h
    jne  .notE0
    mov  byte [e0flag], 1
    jmp  .ack
.notE0:
    mov  ah, [e0flag]
    mov  byte [e0flag], 0
    mov  bl, al
    and  bl, 7Fh
    test ah, ah
    jz   .store
    cmp  bl, 2Ah                ; ignore fake shifts sent with arrows
    je   .ack
    cmp  bl, 36h
    je   .ack
.store:
    xor  bh, bh
    test al, 80h
    jz   .down
    mov  byte [keys + bx], 0
    jmp  .ack
.down:
    mov  byte [keys + bx], 1
.ack:
    in   al, 61h
    mov  ah, al
    or   al, 80h
    out  61h, al
    mov  al, ah
    out  61h, al
    mov  al, 20h
    out  20h, al
    pop  ds
    pop  bx
    pop  ax
    iret

CheckEnter:                     ; AL=1 on a fresh Enter press
    cmp  byte [keys + 1Ch], 0
    jne  .down
    mov  byte [enter_lock], 0
    xor  al, al
    ret
.down:
    cmp  byte [enter_lock], 0
    jne  .no
    mov  byte [enter_lock], 1
    mov  al, 1
    ret
.no:
    xor  al, al
    ret
