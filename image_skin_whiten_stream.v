`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-25-2026 10:26:36
// Design Name:
// Module Name: image_skin_whiten_stream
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


// 简单肤色美白：仅对白名单像素提升亮度/饱和度，避免过曝
module image_skin_whiten_stream #(
    parameter H_ACTIVE = 1280,
    parameter V_ACTIVE = 960,
    // 肤色阈值
    parameter Y_MIN  = 8'd40,
    parameter Y_MAX  = 8'd220,
    parameter CB_MIN = 8'd77,
    parameter CB_MAX = 8'd127,
    parameter CR_MIN = 8'd133,
    parameter CR_MAX = 8'd173,
    // 增益系数（Q0.8 固定小数，1.20 ≈ 308/256）
    parameter Y_GAIN = 9'd308,   // 1.20x
    parameter SAT_GAIN = 9'd282  // 1.10x
)(
    input  wire        i_clk,
    input  wire        i_rst_n,
    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [7:0]  i_r,
    input  wire [7:0]  i_g,
    input  wire [7:0]  i_b,
    output reg         o_hs,
    output reg         o_vs,
    output reg         o_de,
    output reg  [7:0]  o_r,
    output reg  [7:0]  o_g,
    output reg  [7:0]  o_b
);
    // pipeline stage 0: 时序直通
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            o_hs <= 1'b0; o_vs <= 1'b0; o_de <= 1'b0;
        end else begin
            o_hs <= i_hs; o_vs <= i_vs; o_de <= i_de;
        end
    end

    // RGB -> YCbCr (BT.601 8-bit)
    wire [8:0] y_calc  = ( 77*i_r + 150*i_g +  29*i_b) >> 8; // 0.299 0.587 0.114
    wire [8:0] cb_calc = ((-43*i_r - 85*i_g + 128*i_b) >> 8) + 9'd128;
    wire [8:0] cr_calc = ((128*i_r - 107*i_g - 21*i_b) >> 8) + 9'd128;

    wire in_skin = (y_calc  >= Y_MIN  && y_calc  <= Y_MAX ) &&
                   (cb_calc >= CB_MIN && cb_calc <= CB_MAX) &&
                   (cr_calc >= CR_MIN && cr_calc <= CR_MAX);

    // 美白：提升亮度与饱和度
    wire [9:0] y_boost  = (y_calc * Y_GAIN)  >> 8;          // 9+8 bits -> 10 bits
    wire [9:0] cb_center = cb_calc - 9'd128;
    wire [9:0] cr_center = cr_calc - 9'd128;
    wire [9:0] cb_boost  = ((cb_center * SAT_GAIN) >> 8) + 9'd128;
    wire [9:0] cr_boost  = ((cr_center * SAT_GAIN) >> 8) + 9'd128;

    // 限幅
    function [7:0] clip8(input [9:0] v);
        begin
            if(v[9]) clip8 = 8'd0;
            else if(v > 10'd255) clip8 = 8'd255;
            else clip8 = v[7:0];
        end
    endfunction

    wire [7:0] y_out  = in_skin ? clip8(y_boost)  : y_calc[7:0];
    wire [7:0] cb_out = in_skin ? clip8(cb_boost) : cb_calc[7:0];
    wire [7:0] cr_out = in_skin ? clip8(cr_boost) : cr_calc[7:0];

    // YCbCr -> RGB 反变换
    // R = Y + 1.402*(Cr-128)
    // G = Y - 0.344*(Cb-128) - 0.714*(Cr-128)
    // B = Y + 1.772*(Cb-128)
    wire signed [9:0] dcb = {1'b0,cb_out} - 10'sd128;
    wire signed [9:0] dcr = {1'b0,cr_out} - 10'sd128;

    wire signed [18:0] r_tmp = (y_out<<8) + 9'sd358 * dcr;  // 1.402*256=358
    wire signed [18:0] g_tmp = (y_out<<8) - 9'sd88 * dcb - 9'sd183 * dcr; //0.344*256=88, 0.714*256=183
    wire signed [18:0] b_tmp = (y_out<<8) + 9'sd454 * dcb; //1.772*256=454

    wire [7:0] r_out = clip8(r_tmp[18:8]);
    wire [7:0] g_out = clip8(g_tmp[18:8]);
    wire [7:0] b_out = clip8(b_tmp[18:8]);

    // 输出寄存
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            o_r <= 8'd0; o_g <= 8'd0; o_b <= 8'd0;
        end else if(i_de) begin
            o_r <= r_out; o_g <= g_out; o_b <= b_out;
        end else begin
            o_r <= 8'd0; o_g <= 8'd0; o_b <= 8'd0;
        end
    end
endmodule