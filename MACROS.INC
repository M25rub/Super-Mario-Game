; ============================================================
; macros.inc  -  helper macros (Module 1: Engine core)
; ============================================================

%macro PUSHI 1                  ; 8086 has no "push immediate"
    mov  ax, %1
    push ax
%endmacro

; 8086 conditional jumps are short only -> long versions
%macro JEL 1
    jne  %%s
    jmp  %1
%%s:
%endmacro
%macro JNEL 1
    je   %%s
    jmp  %1
%%s:
%endmacro
%macro JLL 1
    jge  %%s
    jmp  %1
%%s:
%endmacro
%macro JGEL 1
    jl   %%s
    jmp  %1
%%s:
%endmacro
%macro JGL 1
    jle  %%s
    jmp  %1
%%s:
%endmacro
%macro JLEL 1
    jg   %%s
    jmp  %1
%%s:
%endmacro
%macro JBL 1
    jae  %%s
    jmp  %1
%%s:
%endmacro
%macro JAEL 1
    jb   %%s
    jmp  %1
%%s:
%endmacro

%macro JAL 1
    jbe  %%s
    jmp  %1
%%s:
%endmacro
%macro JBEL 1
    ja   %%s
    jmp  %1
%%s:
%endmacro
%macro JSL 1
    jns  %%s
    jmp  %1
%%s:
%endmacro
%macro JNSL 1
    js   %%s
    jmp  %1
%%s:
%endmacro
%macro LOOPL 1
    dec  cx
    jz   %%s
    jmp  %1
%%s:
%endmacro

%macro TEXT 4                   ; x, y, color, label
    mov  word [t_x], %1
    mov  word [t_y], %2
    mov  byte [t_col], %3
    mov  si, %4
    call DrawText
%endmacro

%macro TEXTS 4                  ; same, with a black drop shadow
    TEXT (%1)+1, (%2)+1, C_BLACK, %4
    TEXT %1, %2, %3, %4
%endmacro

%macro TEXT2 4                  ; double-size text
    mov  word [t_x], %1
    mov  word [t_y], %2
    mov  byte [t_col], %3
    mov  si, %4
    call DrawText2
%endmacro

%macro TEXT2S 4                 ; double-size text with shadow
    TEXT2 (%1)+2, (%2)+2, C_BLACK, %4
    TEXT2 %1, %2, %3, %4
%endmacro

%macro NUMT 3                   ; x, y, digits  (value already in AX)
    mov  cx, %3
    call NumToStr
    mov  word [t_x], %1
    mov  word [t_y], %2
    mov  byte [t_col], C_WHITE
    call DrawText
%endmacro

%macro NUMTS 3                  ; same, with shadow
    mov  cx, %3
    call NumToStr
    mov  word [t_x], (%1)+1
    mov  word [t_y], (%2)+1
    mov  byte [t_col], C_BLACK
    call DrawText
    mov  word [t_x], %1
    mov  word [t_y], %2
    mov  byte [t_col], C_WHITE
    call DrawText
%endmacro

%macro RECT 5                   ; offx, offy, w, h, color  (relative to sc_x/sc_y)
    mov  ax, [sc_x]
    add  ax, %1
    push ax
    mov  ax, [sc_y]
    add  ax, %2
    push ax
    PUSHI %3
    PUSHI %4
    PUSHI %5
    call FillRect
    add  sp, 10
%endmacro

%macro SFX 3                    ; start divisor, step per frame, frames
    push ax
    push bx
    push cx
    mov  ax, %1
    mov  bx, %2
    mov  cx, %3
    call PlaySfx
    pop  cx
    pop  bx
    pop  ax
%endmacro
