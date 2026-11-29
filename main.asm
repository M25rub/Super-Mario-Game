; ============================================================
; SUPER MARIO BROS  -  DELUXE EDITION   (NASM 8086, .COM)
;   build:  nasm MAIN.ASM -o MARIO.COM
;
; Controls: Left/Right = move    Space/Up/X = jump (hold = higher)
;           Ctrl/Shift/Z = run   P = pause   Enter = start   Esc = quit
;
; main.asm  -  entry point, main loop, game states, exit (Module 1)
; All other files are pulled in with %include, so keep every
; .ASM/.INC file in the same folder and build only this one.
; ============================================================

BITS 16
ORG 100h
CPU 8086

    jmp  start

%include "MACROS.INC"
%include "CONSTS.INC"
%include "VARS.ASM"

; ============================================================
; ENTRY
; ============================================================
start:
    mov  ax, cs
    add  ax, 1000h              ; back buffer lives right after our 64K segment
    mov  [bufseg], ax

    xor  ah, ah                 ; seed the random generator from the BIOS clock
    int  1Ah
    mov  [seed], dx

    call LoadHi                 ; saved high score (MARIO.HI), if any

    mov  ax, 3509h              ; install our keyboard handler
    int  21h
    mov  [old_kbd_off], bx
    mov  [old_kbd_seg], es
    mov  ax, 2509h
    mov  dx, kbd_isr
    int  21h

    mov  ax, 0013h              ; 320x200x256
    int  10h

    mov  ax, 1130h              ; get ROM 8x8 font pointer
    mov  bh, 3
    int  10h
    mov  [font_off], bp
    mov  [font_seg], es

    call SetPalette
    call NewGame
    mov  byte [state], ST_TITLE

; ============================================================
; MAIN LOOP  (one pass = one frame)
; ============================================================
main_loop:
    cmp  byte [keys + 01h], 1
    jne  .noquit
    jmp  exit_game
.noquit:
    mov  al, [state]
    cmp  al, ST_PLAYING
    JEL  do_playing
    cmp  al, ST_CLEAR
    JEL  do_clear
    cmp  al, ST_TITLE
    JEL  do_title
    cmp  al, ST_LIFE
    JEL  do_life
    cmp  al, ST_WIN
    JEL  do_win
    cmp  al, ST_GAMEOVER
    JEL  do_wait_enter
    jmp  main_loop

do_title:                       ; animated title screen
    inc  word [frame]
    call DrawTitleFrame
    call WaitVSync
    call AnimPalette
    call Present
    call CheckEnter
    test al, al
    jz   .no
    call NewGame
    xor  al, al                 ; "GET READY!"
    call StartLife
.no:
    jmp  main_loop

do_life:                        ; WORLD 1-x / life-lost screen
    inc  word [life_timer]
    call DrawLifeScreen
    call WaitVSync
    call Present
    call UpdateSfx
    cmp  word [life_timer], LIFE_FRAMES
    jae  .go
    call CheckEnter
    test al, al
    jz   .no
.go:
    call SfxOff
    mov  byte [state], ST_PLAYING
.no:
    jmp  main_loop

do_wait_enter:                  ; game over screen
    call WaitVSync
    call CheckEnter
    test al, al
    jz   .no
    call GoTitle
.no:
    jmp  main_loop

do_playing:
    cmp  byte [keys + 19h], 0   ; P = pause
    jne  .pk
    mov  byte [pause_lock], 0
    jmp  .pdone
.pk:
    cmp  byte [pause_lock], 0
    jne  .pdone
    mov  byte [pause_lock], 1
    xor  byte [paused], 1
    call SfxOff
.pdone:
    cmp  byte [paused], 0
    je   .run
    call DrawFrame
    call DrawPause
    call WaitVSync
    call Present
    jmp  main_loop
.run:
    call UpdateMario
    cmp  byte [state], ST_PLAYING
    JNEL main_loop              ; game over / life lost / course clear took over
    cmp  byte [mario_dead], 0
    jne  .noent
    call UpdateEntities
.noent:
    call UpdateEffects
    call UpdateTimer
    call UpdateSfx
    call UpdateCamera
    call DrawFrame
    call WaitVSync
    call AnimPalette
    call Present
    jmp  main_loop

do_clear:
    inc  word [frame]
    call UpdateClear
    cmp  byte [state], ST_CLEAR
    JNEL main_loop              ; UpdateClear switched to the win screen: don't draw over it
    call UpdateEffects
    call UpdateSfx
    call UpdateCamera
    call DrawFrame
    call WaitVSync
    call AnimPalette
    call Present
    jmp  main_loop

do_win:                         ; level complete: fireworks + bonuses
    inc  word [win_timer]
    call WinFireworks
    call UpdateParticles
    call UpdateSfx
    call DrawWinFrame
    call WaitVSync
    call Present
    call CheckEnter
    test al, al
    jz   .no
    call SfxOff
    cmp  byte [cur_level], NUM_LEVELS-1
    jae  .final
    call NextLevel              ; 1-1 done -> 1-2
    jmp  main_loop
.final:
    call GoTitle                ; last level done -> back to the title
.no:
    jmp  main_loop

exit_game:
    call SfxOff
    cli
    push ds
    mov  dx, [old_kbd_off]
    mov  ds, [old_kbd_seg]
    mov  ax, 2509h
    int  21h
    pop  ds
    sti
    mov  ax, 0003h
    int  10h
    mov  ax, 4C00h
    int  21h

; ============================================================
; MODULES (everything below)
; ============================================================
%include "INPUT.ASM"
%include "SOUND.ASM"
%include "VIDEO.ASM"
%include "HISCORE.ASM"
%include "WORLD.ASM"
%include "PLAYER.ASM"
%include "ENEMY.ASM"
%include "EFFECTS.ASM"
%include "HUD_DRAW.ASM"
%include "SCREENS.ASM"
%include "DATA.ASM"
%include "LEVELS.ASM"
%include "SPRITE.ASM"

level_working:  times LEVEL_COLS*LEVEL_ROWS db 0
