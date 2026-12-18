`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.12.2026 12:51:50
// Design Name: 
// Module Name: clock_enable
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


module clock_enable #(
parameter CLK_Freq=50_000_000,
parameter Delay= 500
    )
    (
    input wire clk,
    input wire rst,
    output reg ce);
    
    localparam  integer MAX_COUNT=(CLK_Freq/1000)*Delay;
    reg[24:0] count;
    
    always@(posedge clk or posedge rst)begin
    if(rst)begin
    count<=25'd0;
    ce<=1'b0;
    end else begin
    if(count == MAX_COUNT -1'b1)begin
    count<=25'd0;
    ce<=1'b1;
    end else begin
    count <=count + 1'b1;
    ce<= 1'b0;
    end
    end
    end
    
endmodule
