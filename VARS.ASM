; ============================================================
; vars.asm  -  all game variables (Module 1)
; ============================================================

state           db ST_TITLE
enter_lock      db 1                ; 1 = ignore an Enter that is still held from the DOS prompt
e0flag          db 0
keys            times 128 db 0
frame           dw 0
tcnt            db 0
time_left       dw 300
score           dw 0
hiscore         dw 0
coins           db 0
lives           db 3
paused          db 0
pause_lock      db 0
check_on        db 0
seed            dw 1234

; level selection (Module 2)
cur_level       db 0
lv_pits         dw 0                ; these 7 words are copied from level_tab
lv_pipes        dw 0
lv_stairs       dw 0
lv_objs         dw 0
lv_enemies      dw 0
lv_name         dw 0
lv_sky          dw 0

; life-lost screen / level complete (Module 2 + 3)
life_timer      dw 0
life_msg        db 0                ; 0 = "GET READY!", 1 = "LIFE LOST!"
flag_bonus      dw 0
time_bonus      dw 0
heart_col       dw 0

mario_px        dw 32
mario_fr        db 0
mario_vx        dw 0
mario_y         dw 160*256
mario_vy        dw 0
mario_h         dw 16
on_ground       db 0
face_left       db 0
invuln          db 0
mario_dead      db 0
dead_timer      dw 0
jump_held       db 0
jump_prev       db 0
anim            db 0
mario_hidden    db 0
clear_timer     dw 0
win_timer       dw 0

cam_px          dw 0
head_y          dw 0
hit_col         dw 0
hit_row         dw 0
tile_ptr        dw 0
fx_x            dw 0
fx_y            dw 0
fx_timer        db 0
bump_col        dw 0
bump_row        dw 0
bump_timer      db 0
flag_y          dw 32
coin_cur        dw 0

sfx_freq        dw 0
sfx_step        dw 0
sfx_time        dw 0

bufseg          dw 0
font_off        dw 0
font_seg        dw 0
t_x             dw 0
t_y             dw 0
t_col           db 1
sp_x            dw 0
sp_y            dw 0
sp_cs           dw 0
sp_cnt          dw 0
sp_rows         dw 0
sp_ptr          dw 0
sp_flip         db 0
d_col           dw 0
d_sx            dw 0
d_n             dw 0
d_px            dw 0
d_py            dw 0
m_i             dw 0
m_hw            dw 0
bst_x           dw 0
bst_y           dw 0
bst_c           db 0
sc_kind         dw 0
sc_x            dw 0
sc_y            dw 0
font_tmp        times 8 db 0
num_buf         times 8 db 0
old_kbd_off     dw 0
old_kbd_seg     dw 0
sample_offs     db 0,15,31
hi_file         db 'MARIO.HI',0

entities        times MAX_ENT*ENT_SIZE db 0
particles       times MAX_PT*PT_SIZE db 0
