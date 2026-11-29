; ============================================================
; data.asm  -  palettes, tables and strings (Module 1)
; ============================================================

palette:                        ; letter A.. = index 0..
    db  0, 0, 0         ; A black
    db 63,63,63         ; B white
    db 58,12, 6         ; C red
    db 63,46,30         ; D skin
    db 40,20, 6         ; E brown
    db  8,20,60         ; F blue
    db 63,60,12         ; G yellow
    db 62,38, 8         ; H orange
    db 58,42,22         ; I tan
    db 20, 8, 2         ; J dark brown
    db  6,44,10         ; K green
    db  3,24, 6         ; L dark green
    db 34,60,26         ; M light green
    db 24,36,63         ; N sky
    db 34,34,38         ; O gray
    db 63,20,20         ; P pink
    db 48,48,50         ; Q light gray
    db 40, 6, 4         ; R dark red
    db 63,46,10         ; S question block (animated)
    db 50,56,63         ; T cloud shade
    db 24,36,54         ; U mountain shade
    db 38,50,62         ; V mountain light
    db 14,14,18         ; W dark gray
    db 63,52,28         ; X spare
    db 46,30,12         ; Y spare
    db 63,63,40         ; Z spare

sky_pal:                        ; World 1-1 day sky, DAC 200..209, top -> horizon
    db 12,24,58
    db 16,28,60
    db 20,32,62
    db 24,36,63
    db 28,40,63
    db 32,44,63
    db 36,48,63
    db 40,50,63
    db 44,52,63
    db 48,54,63

sky_pal2:                       ; World 1-2 sunset sky
    db 18, 8,30
    db 26,10,32
    db 34,12,32
    db 42,15,30
    db 49,19,28
    db 55,24,24
    db 59,30,20
    db 62,36,18
    db 63,43,20
    db 63,50,26

q_pal:                          ; question block shimmer, 8 steps
    db 63,46,10
    db 63,40, 8
    db 60,34, 6
    db 54,28, 4
    db 48,22, 4
    db 54,28, 4
    db 60,34, 6
    db 63,40, 8

fw_cols:    db C_YELLOW, C_WHITE, C_RED, C_ORANGE, C_LTGREEN, 15, C_YELLOW, C_WHITE
bump_tab:   db 1,3,5,6,6,5,3,1
brick_tab:  dw 0,0,0-384,0-900,  8,0,384,0-900,  0,8,0-192,0-600,  8,8,192,0-600
burst_tab:  dw 410,0,  290,290,  0,410,  0-290,290,  0-410,0,  0-290,0-290,  0,0-410,  290,0-290
            dw 205,0,  145,145,  0,205,  0-145,145,  0-205,0,  0-145,0-145,  0,0-205,  145,0-145

; ---------- strings ----------
s_title     db 'SUPER MARIO',0
s_sub       db '8086 ASSEMBLY EDITION',0
s_hi        db 'HI-SCORE',0
s_press     db 'PRESS ENTER TO START',0
s_ctl1      db 'ARROWS:MOVE  SPACE:JUMP',0
s_ctl2      db 'CTRL:RUN  P:PAUSE  ESC:QUIT',0
s_gameover  db 'GAME OVER',0
s_pressent  db 'PRESS ENTER',0
s_clear     db 'COURSE CLEAR!',0
s_score     db 'SCORE',0
s_mario     db 'MARIO',0
s_coins     db 'COINS',0
s_world     db 'WORLD',0
s_time      db 'TIME',0
s_lives     db 'LIVES',0
s_x         db 'x',0
s_w11       db '1-1',0
s_w12       db '1-2',0
s_paused    db 'PAUSED',0
s_resume    db 'P TO RESUME',0
s_lifelost  db 'LIFE LOST!',0
s_ready     db 'GET READY!',0
s_flagb     db 'FLAG BONUS',0
s_timeb     db 'TIME BONUS',0
s_thanks    db 'THANK YOU MARIO!',0
s_hurry     db 'HURRY UP!',0

tile_spr:
    dw 0, spr_ground, spr_brick, spr_question, spr_question, spr_used, spr_stair
    dw spr_pipetl, spr_pipetr, spr_pipel, spr_piper, spr_coin
    dw spr_pole, spr_poletop, spr_flag, spr_check, spr_checkon

coin_anim:
    dw spr_coin, spr_coin2, spr_coin3, spr_coin2
