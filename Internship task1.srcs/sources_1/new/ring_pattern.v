`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.12.2026 13:16:22
// Design Name: 
// Module Name: ring_pattern
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module ring_pattern(
       input wire clk,
       input wire rst,
       input wire ce,
       input wire en,
       output reg [15:0] led
    );
    
    always@(posedge clk or posedge rst)begin
    if(rst || !en)begin
    led<=16'b1000_0000_0000;
    end else if(ce) begin
    led<={led[0],led[15:1]};
    end
    end
endmodule
