// Retro Pong DE1-SoC
module Pong (
    input CLOCK_50,
    input [3:0] KEY,
    input [3:0] SW,
    output VGA_CLK, VGA_HS, VGA_VS, VGA_BLANK_N, VGA_SYNC_N,
    output [7:0] VGA_R, VGA_G, VGA_B,
    output [6:0] HEX0, HEX1,
    output [3:0] LEDR
);
    // Synchronize mechanical controls to the system clock
    reg [3:0] key_meta = 4'hF, key_sync = 4'hF;
    reg [3:0] sw_meta = 4'h1, sw_sync = 4'h1;
    always @(posedge CLOCK_50) begin
        key_meta <= KEY;
        key_sync <= key_meta;
        sw_meta <= SW;
        sw_sync <= sw_meta;
    end
    wire reset = sw_sync[0];
    wire [9:0] x, y;
    wire active, frame_tick;
    wire [9:0] left_y, right_y, ball_x, ball_y;
    wire [2:0] left_score, right_score;
    wire [1:0] state;

    vga_timing video (.clk(CLOCK_50), .reset(reset), .x(x), .y(y),
        .pixel_clk(VGA_CLK), .hs(VGA_HS), .vs(VGA_VS),
        .active(active), .frame_tick(frame_tick));
    assign VGA_BLANK_N = active;
    assign VGA_SYNC_N = 1'b0;

    pong_game game (.clk(CLOCK_50), .reset(reset), .tick(frame_tick),
        .left_up(~key_sync[3]), .left_down(~key_sync[2]),
        .right_up(~key_sync[1]), .right_down(~key_sync[0]),
        .cpu_mode(sw_sync[1]), .pause(sw_sync[2]), .fast(sw_sync[3]),
        .left_y(left_y), .right_y(right_y), .ball_x(ball_x), .ball_y(ball_y),
        .left_score(left_score), .right_score(right_score), .state(state));

    pong_draw graphics (.x(x), .y(y), .active(active), .left_y(left_y),
        .right_y(right_y), .ball_x(ball_x), .ball_y(ball_y),
        .left_score(left_score), .right_score(right_score), .state(state),
        .pause(sw_sync[2]), .red(VGA_R), .green(VGA_G), .blue(VGA_B));
    seven_segment left_display (.digit(left_score), .segments(HEX1));
    seven_segment right_display (.digit(right_score), .segments(HEX0));
    assign LEDR = {state == 2'd2, sw_sync[3], sw_sync[2], sw_sync[1]};
endmodule
