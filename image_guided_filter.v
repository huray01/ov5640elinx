`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-25-2026 12:08:37
// Design Name:
// Module Name: image_guided_filter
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


// Verilog‑2001, guided filter (灰度引导), 窗口固定 5x5
module image_guided_filter #(
    parameter integer IMG_W   = 1280,
    parameter integer IMG_H   = 960,
    parameter integer EPSILON = 16'd50 // 正则项
)(
    input  wire        i_clk,
    input  wire        i_rst_n,
    input  wire        i_hsyn,
    input  wire        i_vsyn,
    input  wire        i_en,
    input  wire [7:0]  i_r,
    input  wire [7:0]  i_g,
    input  wire [7:0]  i_b,
    output wire        o_hs,
    output wire        o_vs,
    output wire        o_en,
    output wire [7:0]  o_r,
    output wire [7:0]  o_g,
    output wire [7:0]  o_b
);
    // Gray: Y = (77*R +150*G +29*B)>>8
    wire [15:0] y_tmp = 16'd77*i_r + 16'd150*i_g + 16'd29*i_b;
    wire [7:0]  I     = y_tmp[15:8];
    wire [7:0]  P     = I;

    // 均值：I, I^2, I*P
    wire        m_hs, m_vs, m_de;
    wire [15:0] mean_I;   // 0.16
    wire [15:0] mean_I2;
    wire [15:0] mean_IP;

    box_filter_mean_5x5 #(.IMG_W(IMG_W)) u_mean_I (
        .i_clk(i_clk), .i_rst_n(i_rst_n), .i_hs(i_hsyn), .i_vs(i_vsyn), .i_de(i_en),
        .i_data({8'd0,I}), .o_hs(), .o_vs(), .o_de(), .o_mean(mean_I)
    );

    wire [15:0] I_sq = I*I;
    box_filter_mean_5x5 #(.IMG_W(IMG_W)) u_mean_I2 (
        .i_clk(i_clk), .i_rst_n(i_rst_n), .i_hs(i_hsyn), .i_vs(i_vsyn), .i_de(i_en),
        .i_data(I_sq), .o_hs(), .o_vs(), .o_de(), .o_mean(mean_I2)
    );

    wire [15:0] I_P = I*P;
    box_filter_mean_5x5 #(.IMG_W(IMG_W)) u_mean_IP (
        .i_clk(i_clk), .i_rst_n(i_rst_n), .i_hs(i_hsyn), .i_vs(i_vsyn), .i_de(i_en),
        .i_data(I_P), .o_hs(m_hs), .o_vs(m_vs), .o_de(m_de), .o_mean(mean_IP)
    );

    // 计算 a,b
    wire [31:0] mean_I_16  = {16'd0, mean_I};
    wire [31:0] mean_I2_16 = {16'd0, mean_I2};
    wire [31:0] mean_IP_16 = {16'd0, mean_IP};

    wire [47:0] meanI_mul = mean_I_16 * mean_I_16; //32.32
    wire [31:0] var_I  = mean_I2_16 - meanI_mul[47:16];
    wire [31:0] cov_IP = mean_IP_16 - meanI_mul[47:16];

    wire [31:0] denom = var_I + {16'd0, EPSILON};
    wire [63:0] a_tmp = (cov_IP << 16);
    wire [31:0] a_fix = denom ? (a_tmp / denom) : 32'd0; //16.16

    wire [63:0] a_mul_meanI = a_fix * mean_I_16;
    wire [31:0] b_fix = mean_I_16 - a_mul_meanI[47:16];  //16.16

    // q = a*I + b
    wire [63:0] a_mul_I = a_fix * {16'd0, I};
    wire [31:0] q_fix   = a_mul_I[47:16] + b_fix; //16.16
    wire [7:0]  q       = q_fix[23:16];

    // 时序对齐采用 m_* 信号
    assign o_hs = m_hs;
    assign o_vs = m_vs;
    assign o_en = m_de;
    assign o_r  = q;
    assign o_g  = q;
    assign o_b  = q;
endmodule


