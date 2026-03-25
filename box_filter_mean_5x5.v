`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-25-2026 12:10:18
// Design Name:
// Module Name: box_filter_mean_5x5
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


// ------------------------------------------------------------
// 5x5 box mean, Verilog‑2001, 行缓冲展开为 linebuf0..4
// sum/N 用 16.16 倒数 1/25 = 0x000A3D70
// ------------------------------------------------------------
module box_filter_mean_5x5 #(
    parameter integer IMG_W = 1280
)(
    input  wire        i_clk,
    input  wire        i_rst_n,
    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [15:0] i_data,
    output reg         o_hs,
    output reg         o_vs,
    output reg         o_de,
    output reg  [15:0] o_mean
);
    // 行缓冲：5 行
    reg [15:0] linebuf0 [0:IMG_W-1];
    reg [15:0] linebuf1 [0:IMG_W-1];
    reg [15:0] linebuf2 [0:IMG_W-1];
    reg [15:0] linebuf3 [0:IMG_W-1];
    reg [15:0] linebuf4 [0:IMG_W-1];

    reg [2:0]  lb_wr_ptr;
    reg [$clog2(IMG_W)-1:0] col;

    // 列和
    reg [31:0] col_sum [0:IMG_W-1];
    reg [31:0] win_sum;

    // 1/25 in 16.16
    localparam [31:0] INV_N = 32'h000A3D70;

    integer i;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            col <= 0; lb_wr_ptr <= 0; win_sum <= 0;
            for(i=0;i<IMG_W;i=i+1) col_sum[i] <= 0;
            o_hs<=0; o_vs<=0; o_de<=0; o_mean<=0;
        end else begin
            o_hs <= i_hs;
            o_vs <= i_vs;
            o_de <= i_de;

            if(i_de) begin
                // 旧像素：读出被覆盖的行
                reg [15:0] old_pixel;
                case(lb_wr_ptr)
                    3'd0: old_pixel = linebuf1[col];
                    3'd1: old_pixel = linebuf2[col];
                    3'd2: old_pixel = linebuf3[col];
                    3'd3: old_pixel = linebuf4[col];
                    default: old_pixel = linebuf0[col]; // lb_wr_ptr==4
                endcase

                // 写当前行缓冲
                case(lb_wr_ptr)
                    3'd0: linebuf0[col] <= i_data;
                    3'd1: linebuf1[col] <= i_data;
                    3'd2: linebuf2[col] <= i_data;
                    3'd3: linebuf3[col] <= i_data;
                    default: linebuf4[col] <= i_data;
                endcase

                // 列和更新
                col_sum[col] <= col_sum[col] + i_data - old_pixel;

                // 窗口和更新
                if(col < 5)
                    win_sum <= win_sum + col_sum[col];
                else
                    win_sum <= win_sum + col_sum[col] - col_sum[col-5];

                // 输出均值（有效区域）
                if(col >= 4)
                    o_mean <= (win_sum * INV_N) >> 16;
                else
                    o_mean <= 0;

                // 列计数与行指针
                if(col == IMG_W-1) begin
                    col <= 0;
                    if(i_hs) begin
                        if(lb_wr_ptr == 3'd4) lb_wr_ptr <= 0;
                        else lb_wr_ptr <= lb_wr_ptr + 1'b1;
                    end
                end else begin
                    col <= col + 1'b1;
                end
            end else begin
                col <= 0;
                win_sum <= 0;
            end
        end
    end
endmodule