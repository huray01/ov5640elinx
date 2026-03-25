`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 14:35:51
// Design Name:
// Module Name: image_middiff_stream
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

module image_middiff_stream
(
    input   wire                i_clk,
    input   wire                i_rst_n,

    input   wire                i_hsyn,
    input   wire                i_vsyn,
    input   wire                i_en,
    input   wire [7:0]          i_r,
    input   wire [7:0]          i_g,
    input   wire [7:0]          i_b,

    output  wire                o_hs,
    output  wire                o_vs,
    output  wire                o_en,
    output  wire [7:0]          o_r,
    output  wire [7:0]          o_g,
    output  wire [7:0]          o_b
);

//------------------------------
// 同步信号2拍延时（与原工程保持一致）
//------------------------------
reg [1:0] i_hsyn_d, i_vsyn_d, i_en_d;

// 像素历史（上一拍）
// 用独立寄存器比16位拼接更清��，综合结果等价
reg [7:0] pix_r_d1, pix_g_d1, pix_b_d1;

// 差分输出寄存器
reg [7:0] diff_reg_r, diff_reg_g, diff_reg_b;

// 输出映射
assign o_hs = i_hsyn_d[1];
assign o_vs = i_vsyn_d[1];
assign o_en = i_en_d[1];
assign o_r  = diff_reg_r;
assign o_g  = diff_reg_g;
assign o_b  = diff_reg_b;

//------------------------------
// 第1级：同步信号与像素打一拍
//------------------------------
always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
        i_hsyn_d <= 2'b00;
        i_vsyn_d <= 2'b00;
        i_en_d   <= 2'b00;
        pix_r_d1 <= 8'd0;
        pix_g_d1 <= 8'd0;
        pix_b_d1 <= 8'd0;
    end else begin
        i_hsyn_d <= {i_hsyn_d[0], i_hsyn};
        i_vsyn_d <= {i_vsyn_d[0], i_vsyn};
        i_en_d   <= {i_en_d[0],   i_en};

        pix_r_d1 <= i_r;
        pix_g_d1 <= i_g;
        pix_b_d1 <= i_b;
    end
end

//------------------------------
// 第2级：差分计算
// 与你原来语义一致： (prev - curr) >> 1
// 这里显式扩1bit，减轻综合器在8bit借位上的歧义
//------------------------------
wire [8:0] sub_r = {1'b0, pix_r_d1} - {1'b0, i_r};
wire [8:0] sub_g = {1'b0, pix_g_d1} - {1'b0, i_g};
wire [8:0] sub_b = {1'b0, pix_b_d1} - {1'b0, i_b};

always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
        diff_reg_r <= 8'd0;
        diff_reg_g <= 8'd0;
        diff_reg_b <= 8'd0;
    end else begin
        diff_reg_r <= sub_r[8:1];
        diff_reg_g <= sub_g[8:1];
        diff_reg_b <= sub_b[8:1];
    end
end

endmodule