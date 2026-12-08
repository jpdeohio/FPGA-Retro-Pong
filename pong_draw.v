// combinational pixel rendere no framebuffer or external memory
module pong_draw (
    input [9:0] x, y,
    input active,
    input [9:0] left_y, right_y, ball_x, ball_y,
    input [2:0] left_score, right_score,
    input [1:0] state,
    input pause,
    output reg [7:0] red, green, blue
);
    // Change to 1 for classic gray on black or 0 for green on black
    localparam CLASSIC_GRAY = 0;
    localparam [23:0] FOREGROUND = CLASSIC_GRAY ? 24'hDEDEDE : 24'h75F875;
    localparam [23:0] COURT = CLASSIC_GRAY ? 24'h535353 : 24'h285A28;
    wire [6:0] left_segments, right_segments;
    seven_segment ld(.digit(left_score), .segments(left_segments));
    seven_segment rd(.digit(right_score), .segments(right_segments));

    function digit_pixel;
        input [9:0] px, py, origin_x;
        input [6:0] seg;
        integer dx, dy;
        begin
            dx = px; dx = dx - origin_x;
            dy = py; dy = dy - 20;
            digit_pixel = 0;
            if (dx >= 0 && dx < 28 && dy >= 0 && dy < 48) begin
                digit_pixel =
                    (!seg[0] && dx >= 4 && dx < 24 && dy < 4) ||
                    (!seg[1] && dx >= 24 && dy >= 4 && dy < 22) ||
                    (!seg[2] && dx >= 24 && dy >= 26 && dy < 44) ||
                    (!seg[3] && dx >= 4 && dx < 24 && dy >= 44) ||
                    (!seg[4] && dx < 4 && dy >= 26 && dy < 44) ||
                    (!seg[5] && dx < 4 && dy >= 4 && dy < 22) ||
                    (!seg[6] && dx >= 4 && dx < 24 && dy >= 22 && dy < 26);
            end
        end
    endfunction

    always @* begin
        {red,green,blue} = 24'h000000;
        if (active) begin
            if (y < 4 || y >= 476 || x < 3 || x >= 637)
                {red,green,blue} = COURT;
            if (x >= 319 && x < 321 && !y[4])
                {red,green,blue} = COURT;
            if (digit_pixel(x,y,10'd254,left_segments))
                {red,green,blue} = FOREGROUND;
            if (digit_pixel(x,y,10'd358,right_segments))
                {red,green,blue} = FOREGROUND;
            if (x >= 20 && x < 32 && y >= left_y && y < left_y + 80)
                {red,green,blue} = FOREGROUND;
            if (x >= 608 && x < 620 && y >= right_y && y < right_y + 80)
                {red,green,blue} = FOREGROUND;
            if (state != 2'd2 && x >= ball_x && x < ball_x + 10 &&
                y >= ball_y && y < ball_y + 10)
                {red,green,blue} = FOREGROUND;

            // Underline the winning score, Two bars mean pause one means serve
            if (state == 2'd2) begin
                if (y >= 72 && y < 76 &&
                    ((left_score == 5 && x >= 254 && x < 282) ||
                     (right_score == 5 && x >= 358 && x < 386)))
                    {red,green,blue} = FOREGROUND;
            end else if (pause) begin
                if (y >= 440 && y < 456 &&
                    ((x >= 308 && x < 316) || (x >= 324 && x < 332)))
                    {red,green,blue} = FOREGROUND;
            end else if (state == 2'd0) begin
                if (y >= 456 && y < 462 && x >= 270 && x < 370)
                    {red,green,blue} = FOREGROUND;
            end
        end
    end
endmodule
