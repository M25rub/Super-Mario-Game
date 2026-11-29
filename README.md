# Super Mario Engine – 8086 Assembly (NASM, DOS .COM)

EL2003 Computer Organization & Assembly Language – Semester Project
Group #__ · Section CS-3A

## Team

| Member | Roll No. | Modules built |
|---|---|---|
| Merub | 25F-0534 | **Module 1 – Engine & I/O** (`MAIN.ASM`, `INPUT.ASM`, `SOUND.ASM`, `VIDEO.ASM`, `HISCORE.ASM`, `DATA.ASM`, `VARS.ASM`, `CONSTS.INC`, `MACROS.INC`): main loop and game states, keyboard handler (INT 09h), PC-speaker sound, mode 13h graphics (back buffer, sprites, text), saved high score |
| Kiran | 25F-0601 | **Module 2 – Player & world** (`PLAYER.ASM`, `WORLD.ASM`, `LEVELS.ASM`): Mario movement and jump, block hits, health and death, flagpole scoring, timer, camera, World 1-1 and 1-2 layouts |
| Sawaira | 25F-0792 | **Module 3 – Enemies & display** (`ENEMY.ASM`, `EFFECTS.ASM`, `HUD_DRAW.ASM`, `SCREENS.ASM`, `SPRITE.ASM`): Goomba, Koopa and shell, score pop-ups, brick debris, fireworks, HUD with hearts and hurry blink, title / life-lost / pause / game over / level complete screens |

## Build and run (inside DOSBox)

Put all the `.ASM` and `.INC` files and `NASM.EXE` in the same folder (for example `D:\Assembly`), then type:

```
mount c D:\Assembly
c:
nasm MAIN.ASM -o MARIO.COM
MARIO.COM
```

Only `MAIN.ASM` is assembled; it pulls in the other files with `%include`.

| File | Contents |
|---|---|
| MAIN.ASM | Entry point, main loop, game states, exit to DOS |
| MACROS.INC / CONSTS.INC / VARS.ASM | Macros, constants, all variables |
| INPUT.ASM | Keyboard interrupt (INT 09h), Enter key check |
| SOUND.ASM | PC-speaker sound effects, random numbers |
| VIDEO.ASM | Mode 13h, palette, back buffer, sprite and text drawing |
| HISCORE.ASM | Load/save high score in MARIO.HI |
| WORLD.ASM | Building a level, tile lookup |
| LEVELS.ASM | World 1-1 and 1-2 layouts, scenery, flagpole zones |
| PLAYER.ASM | Mario: movement, jump, blocks, health, death, flagpole, timer, camera |
| ENEMY.ASM | Goomba, Koopa, shell, mushroom |
| EFFECTS.ASM | Brick pieces, score pop-ups, fireworks |
| HUD_DRAW.ASM | Drawing the world, Mario, enemies, HUD, hearts, hurry blink |
| SCREENS.ASM | Title, life-lost, pause, game over, level complete |
| DATA.ASM | Palettes, tables, text strings |
| SPRITE.ASM | All 16x16 sprites |

## Controls

| Key | Action |
|---|---|
| Left / Right arrows | Walk |
| Ctrl, Shift or Z (hold) | Run |
| Space, Up arrow or X | Jump (hold for a higher jump) |
| P | Pause / resume |
| Enter | Start, continue, skip the life screen |
| Esc | Quit to DOS |

## Memory choices

* The program is a `.COM` file (`ORG 100h`), so code, data and stack share one 64 KB segment.
* **Frame buffer:** everything is drawn into a back buffer in segment **CS + 1000h**, the 64 KB right after our program. One frame is 320 × 200 = 64 000 bytes, so it fits in one segment.
* **How it is reserved:** DOS gives a `.COM` program all free conventional memory when it loads, so that segment already belongs to our program.
* After each vertical retrace (port 3DAh), the back buffer is copied to video memory at **A000:0000** with `rep movsw`. This stops flicker.

## Game states

| State | Description |
|---|---|
| Title | Animated title screen with the high score. Enter starts the game. |
| Life screen | "WORLD 1-x, Mario × lives". It shows GET READY! at the start of a level and LIFE LOST! after a death. It lasts about 2 seconds. |
| Playing | Normal gameplay. P pauses the game. |
| Course clear | Mario slides down the flagpole and walks into the castle. |
| Level complete | Fireworks, flag bonus, time bonus and score. Enter goes to World 1-2, or back to the title after the last level. |
| Game over | Shown after the last life is lost. Enter returns to the title. |

**Debug keys:** none.

## Scoring

| Event | Points |
|---|---|
| Coin | 200 |
| Brick broken (Super Mario) | 50 |
| Mushroom | 1000 |
| Goomba / Koopa stomp | 100 |
| Kick a stationary shell | 400 |
| Enemy killed by a sliding shell | 500 each |
| Flagpole (higher = more) | 5000 / 2000 / 800 / 400 / 100 |
| Time bonus | 10 × seconds left |

## Koopa shell

* **Stationary shell:** it does not hurt Mario. Touching it or stomping it kicks it away from Mario (+400). For 8 frames after a kick it ignores Mario.
* **Sliding shell:** it moves at 3 px/frame and bounces off walls. It removes every enemy it touches (+500 each) and hurts Mario from the side. Stomping it stops it.

## Bonus features

Second level (World 1-2) · saved high score (`MARIO.HI`) · "hurry" blink under 100 seconds · score pop-ups · sound effects · walking animation

## Deviations from the manual

* Health is shown as hearts next to LIVES: 2 = Super Mario, 1 = small Mario.
* There is a mid-level checkpoint flag.

## Screenshots

**Figure 1: Title screen**

![Title screen](screenshots/01_title.png)

**Figure 2: Gameplay with the full HUD (small Mario, 1 heart)**

![Gameplay with the full HUD (small Mario, 1 heart)](screenshots/02_gameplay_hud_small.png)

**Figure 3: Scrolling – camera at the start of World 1-1**

![Scrolling – camera at the start of World 1-1](screenshots/03_coin_qblock_mushroom.png)

**Figure 4: Scrolling – camera further right (pipes, Koopa, Goomba)**

![Scrolling – camera further right (pipes, Koopa, Goomba)](screenshots/04_scrolling_koopa.png)

**Figure 5: Coin collected, "?" block hit, mushroom released**

![Coin collected, "?" block hit, mushroom released](screenshots/03_coin_qblock_mushroom.png)

**Figure 6: Super Mario after eating the mushroom (+1000, 2 hearts)**

![Super Mario after eating the mushroom (+1000, 2 hearts)](screenshots/05_super_mario_mushroom.png)

**Figure 7: Small Mario bumping a brick**

![Small Mario bumping a brick](screenshots/06_small_bump_brick.png)

**Figure 8: Super Mario breaking a brick**

![Super Mario breaking a brick](screenshots/07_super_break_brick.png)

**Figure 9: Brick debris and stomp points (+100)**

![Brick debris and stomp points (+100)](screenshots/08_brick_debris_stomp.png)

**Figure 10: Koopa stomped into a shell (+100)**

![Koopa stomped into a shell (+100)](screenshots/09_koopa_shell.png)

**Figure 11: Koopa shell in World 1-2**

![Koopa shell in World 1-2](screenshots/10_shell_world12.png)

**Figure 12: Mario dying by falling into a pit**

![Mario dying by falling into a pit](screenshots/11_death_pit.png)

**Figure 13: Life-lost screen**

![Life-lost screen](screenshots/12_life_lost.png)

**Figure 14: Flagpole touched (800 points)**

![Flagpole touched (800 points)](screenshots/13_flagpole.png)

**Figure 15: Flag sliding down after the flagpole**

![Flag sliding down after the flagpole](screenshots/14_flag_sliding.png)

**Figure 16: Level Complete screen with flag bonus and time bonus**

![Level Complete screen with flag bonus and time bonus](screenshots/15_course_clear.png)

**Figure 17: World 1-2 Get Ready screen**

![World 1-2 Get Ready screen](screenshots/16_world12_ready.png)

**Figure 18: World 1-2 gameplay (sunset sky)**

![World 1-2 gameplay (sunset sky)](screenshots/17_world12_gameplay.png)

**Figure 19: Hurry blink – timer turns red below 100**

![Hurry blink – timer turns red below 100](screenshots/18_hurry_red.png)

**Figure 20: Hurry blink – "HURRY UP!" message**

![Hurry blink – "HURRY UP!" message](screenshots/19_hurry_up.png)

**Figure 21: Game Over screen**

![Game Over screen](screenshots/20_game_over.png)

## Known limitations

* There is no Fire Flower.
* A stomped Koopa stays a shell forever.
* The score is 16-bit, so its maximum is 65 535.
* There is no background music.
