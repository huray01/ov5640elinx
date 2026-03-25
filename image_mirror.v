`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 10:25:08
// Design Name:
// Module Name: image_mirror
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

module image_mirror
(
    input   wire                i_clk,
    input   wire                i_rst_n,

    // 2'b00: 原图
    // 2'b01: 垂直镜像(上下翻)
    input   wire [1:0]          i_mirror_mode,

    // 显示器时序输入
    input   wire                i_hsyn,
    input   wire                i_vsyn,
    input   wire                i_en_pos,
    input   wire [11:0]         i_x_pos,
    input   wire [11:0]         i_y_pos,

    // 前级 FIFO 接口（输入像素流）
    input   wire [23:0]         i_fifo_rdata,   // {R,G,B}
    input   wire                i_fifo_empty,
    output  wire                o_fifo_rd_en,   // 读使能

    // 视频输出
    output  wire                o_hs,
    output  wire                o_vs,
    output  wire                o_en,
    output  reg  [7:0]          o_r,
    output  reg  [7:0]          o_g,
    output  reg  [7:0]          o_b
);

parameter H_ACTIVE = 1280;
parameter V_ACTIVE = 960;

// 有效显示区
wire de_d0;
assign de_d0 = i_en_pos && (i_x_pos < H_ACTIVE) && (i_y_pos < V_ACTIVE);

// 直接透传时序（最稳，避免拍间错位）
assign o_hs = i_hsyn;
assign o_vs = i_vsyn;
assign o_en = i_en_pos;

// 读取上游FIFO：仅在有效区读
assign o_fifo_rd_en = de_d0 && !i_fifo_empty;

// ------------------------------------------------------------------
// 说明：在“纯串流FIFO”结构里，垂直镜像无法仅靠当前像素直接完成，
// 需要上游按倒序行提供数据（例如SDRAM读地址做 y->H-1-y 映射）。
//
// 因此本模块职责：
// 1) 原图模式下，直接输出输入像素；
// 2) 垂直镜像模式下，仍输出输入像素，但要求上游已经做了垂直镜像地址映射。
// ------------------------------------------------------------------
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        o_r <= 8'd0;
        o_g <= 8'd0;
        o_b <= 8'd0;
    end else if(de_d0) begin
        // 2'b00 原图
        // 2'b01 垂直镜像（由上游供数决定，这里统一取FIFO）
        // 其他模式先按原图处理
        o_r <= i_fifo_rdata[23:16];
        o_g <= i_fifo_rdata[15:8];
        o_b <= i_fifo_rdata[7:0];
    end else begin
        // 消隐区黑色
        o_r <= 8'd0;
        o_g <= 8'd0;
        o_b <= 8'd0;
    end
end

endmodule
