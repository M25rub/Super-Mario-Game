; ============================================================
; consts.inc  -  constants shared by every module (Module 1)
; ============================================================

SCREEN_W        equ 320
SCREEN_H        equ 200
VIDEO_SEG       equ 0A000h
LEVEL_COLS      equ 160
LEVEL_ROWS      equ 12
LEVEL_W_PX      equ LEVEL_COLS * 16        ; 2560
CAM_MAX         equ LEVEL_W_PX - SCREEN_W  ; 2240
DRAW_Y          equ 8                      ; level is drawn 8px down (12*16=192)
POLE_COL        equ 148
CHECK_COL       equ 76                     ; mid-level checkpoint column
MAX_ENT         equ 20
NUM_LEVELS      equ 2

; entity record
ENT_XP          equ 0       ; word  x pixel
ENT_XF          equ 2       ; byte  x fraction
ENT_TYPE        equ 3       ; byte  see ET_*
ENT_Y           equ 4       ; word  8.8 feet
ENT_VX          equ 6       ; word  8.8
ENT_VY          equ 8       ; word  8.8
ENT_ST          equ 10      ; byte  goomba: 0 walk, 1 squashed
ENT_TM          equ 11      ; byte  squash timer / shell kick-grace timer
ENT_SIZE        equ 12

; entity types
ET_NONE         equ 0
ET_GOOMBA       equ 1
ET_MUSH         equ 2
ET_KOOPA        equ 3
ET_SHELL        equ 4

SHELL_SPEED     equ 768     ; 3 px per frame (8.8 fixed point)
SHELL_GRACE     equ 8       ; frames a freshly kicked/stopped shell ignores Mario

; particles: 1 = brick piece, 2 = score popup, 3 = firework spark
MAX_PT          equ 28
PT_TYPE         equ 0       ; byte
PT_LIFE         equ 1       ; byte
PT_X            equ 2       ; word  world pixel
PT_Y            equ 4       ; word  8.8 (high byte = pixel)
PT_VX           equ 6       ; word  signed 8.8
PT_VY           equ 8       ; word  signed 8.8
PT_VAL          equ 10      ; word  score value / colour
PT_XF           equ 12      ; byte  x fraction
PT_SIZE         equ 14

ACCEL           equ 22
FRIC            equ 16
JUMP_SMALL      equ 1160    ; jump speed: about 3 tiles high, just enough for the tallest pipe
JUMP_BIG        equ 1200    ; Super Mario jumps very slightly higher

; tiles (1..10 are solid)
T_SKY           equ 0
T_GROUND        equ 1
T_BRICK         equ 2
T_QUESTION      equ 3
T_QMUSH         equ 4
T_USED          equ 5
T_STAIR         equ 6
T_PIPETL        equ 7
T_PIPETR        equ 8
T_PIPEL         equ 9
T_PIPER         equ 10
T_COIN          equ 11
T_POLE          equ 12
T_POLETOP       equ 13
T_FLAG          equ 14
T_CHECK         equ 15
T_CHECKON       equ 16

; palette indices = letter - 'A'
C_BLACK         equ 0
C_WHITE         equ 1
C_RED           equ 2
C_BROWN         equ 4
C_YELLOW        equ 6
C_ORANGE        equ 7
C_DKBROWN       equ 9
C_GREEN         equ 10
C_DKGREEN       equ 11
C_LTGREEN       equ 12
C_SKY           equ 13
C_GRAY          equ 14
C_LTGRAY        equ 16
C_CLOUDSH       equ 19
C_MTN           equ 20
C_MTNHI         equ 21
C_DKGRAY        equ 22

; game states
ST_TITLE        equ 0
ST_PLAYING      equ 1
ST_GAMEOVER     equ 2
ST_CLEAR        equ 3
ST_WIN          equ 4       ; level-complete / final screen
ST_LIFE         equ 5       ; "WORLD 1-x  Mario x N" / life-lost screen

LIFE_FRAMES     equ 150     ; how long the life screen stays up
