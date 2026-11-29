; ============================================================
; levels.asm  -  layouts of World 1-1 and World 1-2 (Module 2)
; Each level: pits, pipes, stairs, objects, enemies, name, sky.
; Every list ends with 0FFh. Pole (col 148), checkpoint (col 76)
; and castle are the same in both levels.
; ============================================================

level_tab:
    dw pit_1,  pipe_1,  stair_1,  obj_1,  ene_1,  s_w11, sky_pal
    dw pit_2,  pipe_2,  stair_2,  obj_2,  ene_2,  s_w12, sky_pal2

; flagpole scoring zones: feet y below threshold -> points
; (feet y = 16 at the top of the pole, 160 at the ground)
pole_zones:
    dw 48, 5000
    dw 80, 2000
    dw 112, 800
    dw 136, 400
    dw 0FFFFh, 100

; ---------------- WORLD 1-1 ----------------
pit_1:   db 69,2, 86,3, 118,2, 0FFh
pipe_1:  db 28,2, 38,3, 46,3, 57,3, 108,2, 123,3, 0FFh
stair_1: db 92,1, 93,2, 94,3, 95,4, 98,4, 99,3, 100,2, 101,1
         db 134,1, 135,2, 136,3, 137,4, 138,5, 139,6, 140,7, 141,8, 0FFh
obj_1:
    db 16,6,T_QUESTION
    db 20,6,T_BRICK, 21,6,T_QMUSH, 22,6,T_BRICK, 23,6,T_QUESTION, 24,6,T_BRICK
    db 22,2,T_QUESTION
    db 40,5,T_COIN, 41,5,T_COIN, 42,5,T_COIN
    db 60,6,T_BRICK, 61,6,T_QUESTION, 62,6,T_BRICK
    db 63,5,T_COIN, 64,5,T_COIN, 65,5,T_COIN
    db 69,7,T_COIN, 70,7,T_COIN
    db 76,9,T_CHECK
    db 77,6,T_BRICK, 78,6,T_QMUSH, 79,6,T_BRICK
    db 80,2,T_BRICK, 81,2,T_QUESTION, 82,2,T_BRICK
    db 86,7,T_COIN, 87,7,T_COIN, 88,7,T_COIN
    db 91,6,T_QUESTION
    db 104,6,T_QUESTION, 105,6,T_BRICK, 106,6,T_QUESTION
    db 118,7,T_COIN, 119,7,T_COIN
    db 126,6,T_COIN, 127,6,T_COIN, 128,6,T_COIN
    db 0FFh
ene_1:   ; col, type
    db 22,ET_GOOMBA, 40,ET_KOOPA,  51,ET_GOOMBA, 53,ET_GOOMBA
    db 72,ET_KOOPA,  80,ET_GOOMBA, 82,ET_GOOMBA, 105,ET_GOOMBA
    db 107,ET_GOOMBA,112,ET_KOOPA, 125,ET_GOOMBA,127,ET_KOOPA
    db 0FFh

; ---------------- WORLD 1-2 ----------------
pit_2:   db 30,2, 52,3, 67,2, 99,3, 116,2, 0FFh
pipe_2:  db 20,2, 44,3, 60,2, 84,3, 110,3, 0FFh
stair_2: db 90,1, 91,2, 92,3, 93,3, 94,2, 95,1
         db 134,1, 135,2, 136,3, 137,4, 138,5, 139,6, 140,7, 141,8, 0FFh
obj_2:
    db 10,6,T_QUESTION, 11,6,T_BRICK, 12,6,T_QMUSH, 13,6,T_BRICK
    db 12,2,T_QUESTION
    db 30,7,T_COIN, 31,7,T_COIN
    db 36,6,T_BRICK, 37,6,T_QUESTION, 38,6,T_BRICK, 39,6,T_QUESTION, 40,6,T_BRICK
    db 48,5,T_COIN, 49,5,T_COIN, 50,5,T_COIN
    db 56,6,T_QUESTION, 57,6,T_BRICK, 58,6,T_QMUSH
    db 70,6,T_BRICK, 71,6,T_BRICK, 72,6,T_QUESTION, 73,6,T_BRICK, 74,6,T_BRICK
    db 71,2,T_COIN, 72,2,T_COIN, 73,2,T_COIN
    db 76,9,T_CHECK
    db 80,7,T_COIN, 81,7,T_COIN
    db 88,6,T_QUESTION
    db 92,5,T_COIN, 93,5,T_COIN
    db 104,6,T_BRICK, 105,6,T_QUESTION, 106,6,T_BRICK
    db 115,6,T_COIN, 116,6,T_COIN, 117,6,T_COIN, 118,6,T_COIN
    db 128,6,T_QUESTION, 129,6,T_BRICK
    db 0FFh
ene_2:
    db 16,ET_GOOMBA, 26,ET_KOOPA,  34,ET_GOOMBA, 36,ET_GOOMBA
    db 48,ET_KOOPA,  56,ET_GOOMBA, 64,ET_GOOMBA, 72,ET_KOOPA
    db 80,ET_GOOMBA, 82,ET_GOOMBA, 88,ET_KOOPA,  104,ET_GOOMBA
    db 106,ET_GOOMBA,113,ET_KOOPA, 122,ET_GOOMBA,126,ET_GOOMBA
    db 128,ET_KOOPA
    db 0FFh

; scenery: kind (0 cloud,1 bush,2 hill,3 castle,4 mountain), world x, screen y
; (mountains scroll at 1/4 speed and clouds at 1/2 speed; drawing order = back to front)
scenery:
    dw 4,30,112,  4,210,112,  4,390,112,  4,570,112,  4,750,112,  4,930,112
    dw 0,40,24,   0,170,52,   0,300,18,   0,430,44,   0,560,28,   0,700,56
    dw 0,830,20,  0,960,48,   0,1090,26,  0,1220,54,  0,1350,22,  0,1480,46
    dw 2,0,120,   2,400,120,  2,780,120,  2,1170,120, 2,1550,120, 2,1930,120
    dw 1,100,152, 1,330,152,  1,620,152,  1,900,152,  1,1180,152, 1,1460,152
    dw 1,1700,152,1,2000,152
    dw 3,2432,104
    dw 0FFFFh
