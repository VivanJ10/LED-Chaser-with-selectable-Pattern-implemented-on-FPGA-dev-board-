`timescale 1ns / 1ps

module kitt_pattern (
    input  wire        clk,
    input  wire        rst,
    input  wire        ce,
    input  wire        en,
    output reg  [15:0] led
);

    reg [3:0] head_pos; // 4 bits to index 15 down to 0
    reg [3:0] tail_pos;
    reg [3:0] tail_pos1;
    reg       dir;
    reg [3:0] pwm_cnt;

    always @(posedge clk or posedge rst) begin
        if (rst)
            pwm_cnt <= 4'd0;
        else
            pwm_cnt <= pwm_cnt + 1'b1;
    end

    always @(posedge clk or posedge rst) begin
        if (rst || !en) begin
            head_pos <= 4'd15;
            tail_pos <= 4'd15;
            dir      <= 1'b0;
        end else if (ce) begin
            tail_pos <= head_pos;
            tail_pos1<= tail_pos;
            
            if (dir == 1'b0) begin
                if (head_pos == 4'd1) begin
                    head_pos <= 4'd0;
                    dir      <= 1'b1;
                end else begin
                    head_pos <= head_pos - 1'b1;
                end
            end else begin
                if (head_pos == 4'd14) begin
                    head_pos <= 4'd15;
                    dir      <= 1'b0;
                end else begin
                    head_pos <= head_pos + 1'b1;
                end
            end
        end
    end


    always @(*) begin
        led = 16'd0;
        if (en) begin
            led[head_pos] = 1'b1;          // 100% duty cycle (bright)
            if (pwm_cnt < 4'd4)
                led[tail_pos] = 1'b1;     // 25% duty cycle (medium)
            if (pwm_cnt < 4'd1)
                led[tail_pos1] = 1'b1;     // 6.25% duty cycle (faint)
        end
    end
endmodule