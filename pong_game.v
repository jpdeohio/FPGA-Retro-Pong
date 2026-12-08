// Game states, movement, collisions and score counters
module pong_game #(
    parameter SERVE_FRAMES = 60
)(
    input clk, reset, tick,
    input left_up, left_down, right_up, right_down,
    input cpu_mode, pause, fast,
    output reg [9:0] left_y, right_y, ball_x, ball_y,
    output reg [2:0] left_score, right_score,
    output reg [1:0] state
);
    localparam SERVE = 2'd0, PLAY = 2'd1, GAME_OVER = 2'd2;
    localparam PADDLE_H = 80, BALL = 10;
    localparam TOP = 4, PADDLE_MAX = 396, BALL_MAX = 466;
    localparam LEFT_FACE = 32, RIGHT_FACE = 608;

    // Speeds are adjusted for both human and computer, all for the fair game
    localparam HUMAN_NORMAL = 8, HUMAN_FAST = 11;
    localparam CPU_NORMAL = 5, CPU_FAST = 7;
    localparam BALL_X_NORMAL = 5, BALL_X_FAST = 7;
    localparam BALL_Y_NORMAL = 3, BALL_Y_FAST = 4;
    localparam CPU_START_X = 350, CPU_ERROR = 12, CPU_MARGIN = 8;

    reg [6:0] serve_count;
    reg go_right, go_down;
    reg [2:0] cpu_reaction;
    reg [9:0] cpu_target;
    integer target_y, cpu_center;
    integer nx, ny, lp, rp;
    integer human_step, cpu_step, speed_x, speed_y;
    reg next_down, hit_left, hit_right;

    // The CPU waits until the ball is on its side of the screen
    // Alternate its aim a little between points so it can make mistakes and can actually be beat
    always @* begin
        target_y = 240;
        if (state == PLAY && go_right && ball_x >= CPU_START_X) begin
            target_y = ball_y;
            target_y = target_y + BALL/2;
            if (left_score[0] ^ right_score[0])
                target_y = target_y - CPU_ERROR;
            else
                target_y = target_y + CPU_ERROR;
        end
        if (target_y < TOP + PADDLE_H/2)
            target_y = TOP + PADDLE_H/2;
        if (target_y > PADDLE_MAX + PADDLE_H/2)
            target_y = PADDLE_MAX + PADDLE_H/2;
    end

    // Three bit counter: update the CPU target once every eight frames
    always @(posedge clk) begin
        if (reset) begin
            cpu_reaction <= 0;
            cpu_target <= 240;
        end else if (tick && !pause) begin
            if (!cpu_mode || state != PLAY) begin
                cpu_reaction <= 0;
                cpu_target <= 240;
            end else begin
                if (cpu_reaction == 0)
                    cpu_target <= target_y;
                cpu_reaction <= cpu_reaction + 1'b1;
            end
        end
    end

    // Calculate next positions and detect collisions
    always @* begin
        human_step = fast ? HUMAN_FAST : HUMAN_NORMAL;
        cpu_step = fast ? CPU_FAST : CPU_NORMAL;
        speed_x = fast ? BALL_X_FAST : BALL_X_NORMAL;
        speed_y = fast ? BALL_Y_FAST : BALL_Y_NORMAL;

        lp = left_y;
        rp = right_y;
        cpu_center = rp + PADDLE_H/2;
        if (left_up && !left_down) lp = lp - human_step;
        else if (left_down && !left_up) lp = lp + human_step;

        if (cpu_mode) begin
            if (cpu_target + CPU_MARGIN < cpu_center) rp = rp - cpu_step;
            else if (cpu_target > cpu_center + CPU_MARGIN) rp = rp + cpu_step;
        end else begin
            if (right_up && !right_down) rp = rp - human_step;
            else if (right_down && !right_up) rp = rp + human_step;
        end

        if (lp < TOP) lp = TOP;
        if (lp > PADDLE_MAX) lp = PADDLE_MAX;
        if (rp < TOP) rp = TOP;
        if (rp > PADDLE_MAX) rp = PADDLE_MAX;

        nx = ball_x;
        ny = ball_y;
        if (go_right) nx = nx + speed_x;
        else nx = nx - speed_x;
        if (go_down) ny = ny + speed_y;
        else ny = ny - speed_y;

        next_down = go_down;
        if (ny <= TOP) begin
            ny = TOP;
            next_down = 1'b1;
        end else if (ny >= BALL_MAX) begin
            ny = BALL_MAX;
            next_down = 1'b0;
        end

        hit_left = !go_right && ball_x >= LEFT_FACE && nx <= LEFT_FACE &&
                   ny + BALL > lp && ny < lp + PADDLE_H;
        hit_right = go_right && ball_x <= RIGHT_FACE - BALL &&
                    nx >= RIGHT_FACE - BALL && ny + BALL > rp &&
                    ny < rp + PADDLE_H;

        // Hit near the top to send the ball up, or the bottom to send it down
        // the middle keeps the current direction. Both paddles use this rule
        // at the top/bottom wall, the wall bounce takes priority
        if (ny > TOP && ny < BALL_MAX) begin
            if (hit_left) begin
                if (ny + BALL/2 < lp + 24) next_down = 1'b0;
                else if (ny + BALL/2 > lp + 56) next_down = 1'b1;
            end else if (hit_right) begin
                if (ny + BALL/2 < rp + 24) next_down = 1'b0;
                else if (ny + BALL/2 > rp + 56) next_down = 1'b1;
            end
        end
    end

    // The frame tick keeps all on-screen movement at the same refresh rate
    always @(posedge clk) begin
        if (reset) begin
            left_y <= 200;
            right_y <= 200;
            ball_x <= 315;
            ball_y <= 235;
            left_score <= 0;
            right_score <= 0;
            go_right <= 1;
            go_down <= 1;
            serve_count <= 0;
            state <= SERVE;
        end else if (tick && !pause) begin
            case (state)
                SERVE: begin
                    left_y <= lp;
                    right_y <= rp;
                    if (serve_count == SERVE_FRAMES - 1) begin
                        serve_count <= 0;
                        state <= PLAY;
                    end else serve_count <= serve_count + 1'b1;
                end
                PLAY: begin
                    left_y <= lp;
                    right_y <= rp;
                    ball_y <= ny;
                    go_down <= next_down;
                    if (hit_left) begin
                        ball_x <= LEFT_FACE;
                        go_right <= 1;
                    end else if (hit_right) begin
                        ball_x <= RIGHT_FACE - BALL;
                        go_right <= 0;
                    end else if (nx < 0 || nx > 640 - BALL) begin
                        ball_x <= 315;
                        ball_y <= 235;
                        serve_count <= 0;
                        go_down <= ~go_down;
                        if (nx < 0) begin
                            right_score <= right_score + 1'b1;
                            go_right <= 0;
                            if (right_score == 4) state <= GAME_OVER;
                            else state <= SERVE;
                        end else begin
                            left_score <= left_score + 1'b1;
                            go_right <= 1;
                            if (left_score == 4) state <= GAME_OVER;
                            else state <= SERVE;
                        end
                    end else ball_x <= nx;
                end
                GAME_OVER: begin
                    state <= GAME_OVER;
                end
                default: state <= SERVE;
            endcase
        end
    end
endmodule
