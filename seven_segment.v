// Active-low de1soc seven-segment decoder (bit 0 is segment a)

module seven_segment(input [2:0] digit, output reg [6:0] segments);
    always @* begin
        case (digit)
            3'd0: segments = 7'b1000000;
            3'd1: segments = 7'b1111001;
            3'd2: segments = 7'b0100100;
            3'd3: segments = 7'b0110000;
            3'd4: segments = 7'b0011001;
            3'd5: segments = 7'b0010010;
            default: segments = 7'b1111111;
        endcase
    end
endmodule
