`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 13:19:48
// Design Name:
// Module Name: image_crop_stream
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


module image_crop_stream #(
    parameter DISP_W  = 1280,
    parameter DISP_H  = 960,

    // 裁剪窗口左上角 + 尺寸
    parameter CROP_X  = 320,
    parameter CROP_Y  = 240,
    parameter CROP_W  = 640,
    parameter CROP_H  = 480,

    // 0: 窗外黑色, 1: 窗外透传原图
    parameter OUTSIDE_BYPASS = 1'b0
)(
    input  wire        i_clk,
    input  wire        i_rst_n,

    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [10:0] i_x,
    input  wire [10:0] i_y,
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

wire in_crop;
assign in_crop = i_de &&
                 (i_x >= CROP_X) && (i_x < CROP_X + CROP_W) &&
                 (i_y >= CROP_Y) && (i_y < CROP_Y + CROP_H);

always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        o_hs <= 1'b0;
        o_vs <= 1'b0;
        o_de <= 1'b0;
        o_r  <= 8'd0;
        o_g  <= 8'd0;
        o_b  <= 8'd0;
    end else begin
        // 时序全程透传，保持 1280x960 输出时序完整
        o_hs <= i_hs;
        o_vs <= i_vs;
        o_de <= i_de;

        if(in_crop) begin
            o_r <= i_r;
            o_g <= i_g;
            o_b <= i_b;
        end else begin
            if(OUTSIDE_BYPASS) begin
                o_r <= i_r;
                o_g <= i_g;
                o_b <= i_b;
            end else begin
                o_r <= 8'd0;
                o_g <= 8'd0;
                o_b <= 8'd0;
            end
        end
    end
end

endmodule
