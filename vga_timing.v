
module vga_timing (
    input clk, reset,
    output reg [9:0] x, y,
    output reg pixel_clk,
    output hs, vs, active, frame_tick
);
    always @(posedge clk) begin
        if (reset) begin
            x <= 0;
            y <= 0;
            pixel_clk <= 0;
        end else begin
            pixel_clk <= ~pixel_clk;
            if (pixel_clk) begin
                if (x == 799) begin
                    x <= 0;
                    if (y == 524) y <= 0;
                    else y <= y + 1'b1;
                end else x <= x + 1'b1;
            end
        end
    end
    assign hs = !(x >= 656 && x < 752);
    assign vs = !(y >= 490 && y < 492);
    assign active = (x < 640 && y < 480);

    assign frame_tick = pixel_clk && x == 0 && y == 480 && !reset;
endmodule
