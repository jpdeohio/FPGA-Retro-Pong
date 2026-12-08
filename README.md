# FPGA Retro Pong

**ECE 287 – Digital Systems Design**

This project is a recreation of the original Pong game using Verilog and a DE1-SoC FPGA board. The goal was to make a simple arcade game using the digital design concepts covered in class, including finite state machines, counters, registers, combinational logic and arithmetic operations.

The game supports two players or one player against the computer. It has two speed settings, a pause option and a scoreboard on both the VGA monitor and the seven-segment displays. The first player to reach five points wins.

## How to play

Connect a VGA monitor to the DE1-SoC and use the buttons and switches on the board. Flip SW0 up and back down to start a new game.

| Control | Action |
| --- | --- |
| KEY3 / KEY2 | Move the left paddle up / down |
| KEY1 / KEY0 | Move the right paddle up / down (two-player mode) |
| SW0 | Reset (up); run (down) |
| SW1 | Computer opponent (up); two players (down) |
| SW2 | Pause (up); resume (down) |
| SW3 | Fast mode (up); normal mode (down) |
| HEX1 / HEX0 | Left / right score |

A small bar at the bottom of the screen indicates the delay before a serve. Two vertical bars indicate a pause. When a player wins, their score is underlined and the ball disappears. LEDR0–3 indicate CPU mode, pause, fast mode and game over, respectively.

Hitting the ball near the top or bottom of either paddle changes its vertical direction. The computer uses a slower paddle speed, checks the ball's position every eight frames and only follows it once it is approaching the right side. This leaves room for the computer to miss a shot.

## How it works

The project is divided into five Verilog modules:

| File | Purpose |
| --- | --- |
| `Pong.v` | Connects the modules to the board's clock, buttons, switches, VGA and displays. |
| `vga_timing.v` | Uses counters to generate the VGA timing and a frame tick. |
| `pong_game.v` | Updates the game state, positions, direction of the ball and scores. |
| `pong_draw.v` | Chooses the color of each pixel based on the objects on the screen. |
| `seven_segment.v` | Converts a score into a pattern for the seven-segment displays. |

The game has three states: `SERVE`, `PLAY` and `GAME_OVER`. After reset or a point, the ball waits at the center before moving again. The game enters `GAME_OVER` when either score reaches five.

The board runs at 50 MHz. The VGA module divides that clock by two for an approximately 25 MHz pixel clock and generates a 640 × 480 image at about 59.5 frames per second. The game updates its positions once per frame so the ball and paddles move together. The graphics module uses coordinate comparisons to draw everything; no images or external memory are needed.

The default colors are green on black. To switch to gray on black, set `CLASSIC_GRAY` to `1` in `pong_draw.v` and recompile.

## Running the project

Hardware: Terasic DE1-SoC (Cyclone V 5CSEMA5F31C6), VGA monitor and USB-Blaster connection. Software: Quartus Prime with Cyclone V device support.

1. Open `Pong.qpf` in Quartus Prime. The top-level entity is `Pong`.
2. Select **Processing > Start Compilation**.
3. Connect and turn on the board and monitor.
4. Open **Tools > Programmer** and select the DE-SoC / USB-Blaster hardware in JTAG mode.
5. Use **Auto Detect** if necessary. Assign `output_files/Pong.sof` to the FPGA device (not the HPS), check **Program/Configure**, and click **Start**.
6. Once programming is successful, reset the game using SW0.

## Testing

The previous version was compiled and played on the DE1-SoC. The updated colors, speed settings and CPU behavior still need to be checked on the board. The testbench in `tests/tb_pong.v` covers movement, collisions, scoring, the CPU, pause, reset, and VGA timing. It is separate from the FPGA design.

If Icarus Verilog is available, the testbench can be run from the project folder:

```sh
iverilog -g2012 -s tb_pong -o pong_test tests/tb_pong.v pong_game.v vga_timing.v
vvp pong_test
```

Board reference: [Terasic DE1-SoC User Manual](https://www.mouser.com/datasheet/2/598/Terasic_DE1-SoC_User_manual_0C0D-531691.pdf).
