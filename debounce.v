`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 21:31:20
// Design Name:
// Module Name: debounce
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////


module debounce (
    input clk,          // 系统时钟(如50MHz)
    input reset_n,      // 低电平复位
    input button_in,    // 原始按键输入
    output reg button_out // 消抖后的按键输出
);

parameter DEBOUNCE_TIME = 20'd500000; // 50MHz时钟下10ms计数值
reg [19:0] counter;
reg button_sync;

// 两级同步器防止亚稳态
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        button_sync <= 1'b1; // 假设按键低有效
    end else begin
        button_sync <= button_in;
    end
end

// 消抖核心逻辑
always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        counter <= 20'd0;
        button_out <= 1'b1;
    end else begin
        if (button_sync != button_out) begin
            if (counter == DEBOUNCE_TIME) begin
                button_out <= button_sync;
                counter <= 20'd0;
            end else begin
                counter <= counter + 1'b1;
            end
        end else begin
            counter <= 20'd0;
        end
    end
end
endmodule
