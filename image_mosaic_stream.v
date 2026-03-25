`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-18-2026 18:05:05
// Design Name:
// Module Name: image_mosaic_stream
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


//module image_mosaic_stream #(
//    parameter integer BX = 16,   // 水平块宽
//    parameter integer BY = 16    // 垂直块高
//)(
//    input  wire       i_clk,
//    input  wire       i_rst_n,
//
//    input  wire       i_hs,
//    input  wire       i_vs,
//    input  wire       i_de,
//    input  wire [7:0] i_r,
//    input  wire [7:0] i_g,
//    input  wire [7:0] i_b,
//
//    output wire       o_hs,
//    output wire       o_vs,
//    output wire       o_de,
//    output reg  [7:0] o_r,
//    output reg  [7:0] o_g,
//    output reg  [7:0] o_b
//);
//
//assign o_hs = i_hs;   // 时序原样透传
//assign o_vs = i_vs;
//assign o_de = i_de;
//
//reg de_d, vs_d;
//wire de_rise =  i_de & ~de_d;
//wire de_fall = ~i_de &  de_d;
//wire vs_rise =  i_vs & ~vs_d;   // 如极性相反改为下降沿
//
//localparam BXW = (BX <= 2) ? 1 : $clog2(BX);
//localparam BYW = (BY <= 2) ? 1 : $clog2(BY);
//
//reg [BXW-1:0] bx_cnt;   // 0..BX-1
//reg [BYW-1:0] by_cnt;   // 0..BY-1
//
//reg [7:0] seed_r, seed_g, seed_b;
//
//always @(posedge i_clk or negedge i_rst_n) begin
//    if(!i_rst_n) begin
//        de_d   <= 1'b0;
//        vs_d   <= 1'b0;
//        bx_cnt <= {BXW{1'b0}};
//        by_cnt <= {BYW{1'b0}};
//        seed_r <= 8'd0; seed_g <= 8'd0; seed_b <= 8'd0;
//        o_r    <= 8'd0; o_g    <= 8'd0; o_b    <= 8'd0;
//    end else begin
//        de_d <= i_de;
//        vs_d <= i_vs;
//
//        // 帧开始：重置垂直块计数
//        if(vs_rise) begin
//            by_cnt <= {BYW{1'b0}};
//        end
//
//        // 每行有效区开始：水平块计数归零
//        if(de_rise) begin
//            bx_cnt <= {BXW{1'b0}};
//        end
//
//        // 每行有效区结束：垂直块计数+1
//        if(de_fall) begin
//            if(by_cnt == BY-1) by_cnt <= {BYW{1'b0}};
//            else               by_cnt <= by_cnt + 1'b1;
//        end
//
//        if(i_de) begin
//            // 关键：只有块左上角更新seed
//            if((bx_cnt == 0) && (by_cnt == 0)) begin
//                seed_r <= i_r;
//                seed_g <= i_g;
//                seed_b <= i_b;
//            end
//
//            o_r <= seed_r;
//            o_g <= seed_g;
//            o_b <= seed_b;
//
//            // 关键：水平块计数每个有效像素都要推进
//            if(bx_cnt == BX-1) bx_cnt <= {BXW{1'b0}};
//            else               bx_cnt <= bx_cnt + 1'b1;
//        end else begin
//            o_r <= 8'd0;
//            o_g <= 8'd0;
//            o_b <= 8'd0;
//        end
//    end
//end
//
//endmodule

module image_mosaic_stream #(
    parameter integer BX = 16,
    parameter integer BY = 16
)(
    input  wire       i_clk,
    input  wire       i_rst_n,
    input  wire       i_hs,
    input  wire       i_vs,
    input  wire       i_de,
    input  wire [7:0] i_r,
    input  wire [7:0] i_g,
    input  wire [7:0] i_b,
    output wire       o_hs,
    output wire       o_vs,
    output wire       o_de,
    output reg  [7:0] o_r,
    output reg  [7:0] o_g,
    output reg  [7:0] o_b
);

assign o_hs = i_hs;
assign o_vs = i_vs;
assign o_de = i_de;

localparam BXW = (BX <= 2) ? 1 : $clog2(BX);
localparam BYW = (BY <= 2) ? 1 : $clog2(BY);

reg de_d, vs_d;
wire de_rise =  i_de & ~de_d;
wire de_fall = ~i_de &  de_d;
wire vs_rise =  i_vs & ~vs_d;   // 仅用于标记“进入新帧”

reg frame_start_pending;         // 等待“新帧第一行de_rise”
reg [BXW-1:0] bx_cnt;
reg [BYW-1:0] by_cnt;
reg [7:0] seed_r, seed_g, seed_b;

always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        de_d <= 0; vs_d <= 0;
        frame_start_pending <= 1'b1;
        bx_cnt <= 0; by_cnt <= 0;
        seed_r <= 0; seed_g <= 0; seed_b <= 0;
        o_r <= 0; o_g <= 0; o_b <= 0;
    end else begin
        de_d <= i_de;
        vs_d <= i_vs;

        // 看到vs边沿后，不立即清by；等第一行de_rise再清，避免相位误差
        if(vs_rise) frame_start_pending <= 1'b1;

        // 行开始
        if(de_rise) begin
            bx_cnt <= 0;
            if(frame_start_pending) begin
                by_cnt <= 0;                 // 新帧第一行
                frame_start_pending <= 1'b0;
            end
        end

        // 行结束 -> by推进
        if(de_fall) begin
            if(by_cnt == BY-1) by_cnt <= 0;
            else               by_cnt <= by_cnt + 1'b1;
        end

        if(i_de) begin
            if((bx_cnt == 0) && (by_cnt == 0)) begin
                seed_r <= i_r;
                seed_g <= i_g;
                seed_b <= i_b;
            end
            o_r <= seed_r;
            o_g <= seed_g;
            o_b <= seed_b;

            if(bx_cnt == BX-1) bx_cnt <= 0;
            else               bx_cnt <= bx_cnt + 1'b1;
        end else begin
            o_r <= 0; o_g <= 0; o_b <= 0;
        end
    end
end

endmodule


