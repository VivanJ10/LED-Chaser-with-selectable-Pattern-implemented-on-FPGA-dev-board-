`timescale 1ns / 1ps

module led_chaser_top #(
    parameter CLK_Freq = 50_000_000, // Matches EDGE Artix-7 50 MHz oscillator
    parameter Delay   = 500
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [1:0]  sw,
    output reg  [15:0] led
);

    wire        ce;
    wire [15:0] led_ring;
    wire [15:0] led_pingpong;
    wire [15:0] led_kitt;

    clock_enable #(
        .CLK_Freq(CLK_Freq),
        .Delay(Delay)
    ) u_ce (
        .clk(clk),
        .rst(rst),
        .ce(ce)
    );

    ring_pattern u_ring (
        .clk(clk),
        .rst(rst),
        .ce(ce),
        .en(sw == 2'b01),
        .led(led_ring)
    );

    pingpong_pattern u_pingpong (
        .clk(clk),
        .rst(rst),
        .ce(ce),
        .en(sw == 2'b10),
        .led(led_pingpong)
    );

    kitt_pattern u_kitt (
        .clk(clk),
        .rst(rst),
        .ce(ce),
        .en(sw == 2'b11),
        .led(led_kitt)
    );

    always @(*) begin
        case (sw)
            2'b00:   led = 16'd0;
            2'b01:   led = led_ring;
            2'b10:   led = led_pingpong;
            2'b11:   led = led_kitt;
            default: led = 16'd0;
        endcase
    end

endmodule