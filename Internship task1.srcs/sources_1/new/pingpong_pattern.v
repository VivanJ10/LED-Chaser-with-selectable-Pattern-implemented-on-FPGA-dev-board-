`timescale 1ns / 1ps

module pingpong_pattern (
    input  wire        clk,
    input  wire        rst,
    input  wire        ce,
    input  wire        en,
    output reg  [15:0] led
);

    reg dir; // 0 = moving right (15->0), 1 = moving left (0->15)

    always @(posedge clk or posedge rst) begin
        if (rst || !en) begin
            led <= 16'b1000_0000_0000_0000;
            dir <= 1'b0;
        end else if (ce) begin
            if (dir == 1'b0) begin
                if (led == 16'b0000_0000_0000_0010) begin
                    led <= 16'b0000_0000_0000_0001;
                    dir <= 1'b1;
                end else begin
                    led <= led >> 1;
                end
            end else begin
                if (led == 16'b0100_0000_0000_0000) begin
                    led <= 16'b1000_0000_0000_0000;
                    dir <= 1'b0;
                end else begin
                    led <= led << 1;
                end
            end
        end
    end

endmodule