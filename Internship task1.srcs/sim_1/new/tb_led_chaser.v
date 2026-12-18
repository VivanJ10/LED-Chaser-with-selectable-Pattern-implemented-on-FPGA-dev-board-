`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.12.2026 13:33:10
// Design Name: 
// Module Name: tb_led_chaser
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


`timescale 1ns / 1ps

module tb_led_chaser;

    reg         clk;
    reg         rst;
    reg  [1:0]  sw;
    wire [15:0] led;

    // Instantiate Top Module (16-bit LEDs)
    // Scaled down for fast simulation: 1000 Hz & 5 ms -> 5 clock cycles (100 ns) per LED shift
    led_chaser_top #(
        .CLK_Freq(1000),
        .Delay(5)
    ) dut (
        .clk(clk),
        .rst(rst),
        .sw(sw),
        .led(led)
    );

    // 50 MHz System Clock (20 ns period)
    initial clk = 1'b0;
    always #10 clk = ~clk;

    initial begin
        // 1. Apply Reset
        rst = 1'b1;
        sw  = 2'b00;
        #50;
        rst = 1'b0;

        // 2. Mode 00: OFF
        $display("--- Mode 00: OFF ---");
        sw = 2'b00;
        #300;

        // 3. Mode 01: Ring Pattern (18 steps @ 100 ns/step = 1800 ns to see full 16-LED wrap-around)
        $display("--- Mode 01: RING (16-bit) ---");
        sw = 2'b01;
        #1800;

        // 4. Mode 10: Ping-Pong Pattern (32 steps @ 100 ns/step = 3200 ns to see full back-and-forth)
        $display("--- Mode 10: PING-PONG (16-bit) ---");
        sw = 2'b10;
        #3200;

        // 5. Mode 11: KITT Scanner with Fading Trail (32 steps = 3200 ns)
        $display("--- Mode 11: KITT SCANNER (16-bit) ---");
        sw = 2'b11;
        #3200;

        $display("--- Simulation Finished ---");
        $finish;
    end

    // Print LED state changes to Vivado Tcl Console
    initial begin
        $monitor("Time=%0t ns | SW=%b | LED=%b", $time, sw, led);
    end

endmodule