`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 11:44:52
// Design Name:
// Module Name: image_scale_overlay_rom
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


//module image_scale_overlay_rom #(
//    parameter DISP_W  = 1280,
//    parameter DISP_H  = 960,
//    parameter SRC_W   = 120,
//    parameter SRC_H   = 160,
//    parameter BEGIN_X = 560,
//    parameter BEGIN_Y = 400
//)(
//    input  wire        i_clk,
//    input  wire        i_rst_n,
//    input  wire [2:0]  i_scale_mode, // 000:1x 001:2x 010:4x 011:1/2 100:1/4
//    input  wire        i_hs,
//    input  wire        i_vs,
//    input  wire        i_de,
//    input  wire [10:0] i_x,
//    input  wire [10:0] i_y,
//    output reg         o_hs,
//    output reg         o_vs,
//    output reg         o_de,
//    output reg         o_ov_valid,
//    output reg  [7:0]  o_r,
//    output reg  [7:0]  o_g,
//    output reg  [7:0]  o_b
//);
//
//reg [10:0] disp_w, disp_h;
//always @(*) begin
//    case(i_scale_mode)
//        3'b001: begin disp_w = SRC_W<<1; disp_h = SRC_H<<1; end
//        3'b010: begin disp_w = SRC_W<<2; disp_h = SRC_H<<2; end
//        3'b011: begin disp_w = SRC_W>>1; disp_h = SRC_H>>1; end
//        3'b100: begin disp_w = SRC_W>>2; disp_h = SRC_H>>2; end
//        default:begin disp_w = SRC_W;    disp_h = SRC_H;    end
//    endcase
//end
//
//wire in_win = i_de &&
//              (i_x >= BEGIN_X) && (i_x < BEGIN_X + disp_w) &&
//              (i_y >= BEGIN_Y) && (i_y < BEGIN_Y + disp_h);
//
//wire [10:0] lx = i_x - BEGIN_X;
//wire [10:0] ly = i_y - BEGIN_Y;
//
//reg [10:0] sx, sy;
//always @(*) begin
//    case(i_scale_mode)
//        3'b001: begin sx = lx >> 1; sy = ly >> 1; end
//        3'b010: begin sx = lx >> 2; sy = ly >> 2; end
//        3'b011: begin sx = lx << 1; sy = ly << 1; end
//        3'b100: begin sx = lx << 2; sy = ly << 2; end
//        default:begin sx = lx;      sy = ly;      end
//    endcase
//end
//
//wire [10:0] sx_c = (sx >= SRC_W) ? (SRC_W-1) : sx;
//wire [10:0] sy_c = (sy >= SRC_H) ? (SRC_H-1) : sy;
//
//reg [14:0] rom_addr;
//wire [23:0] rom_rgb;
//always @(posedge i_clk) begin
//    if(in_win) rom_addr <= sy_c * SRC_W + sx_c;
//end
//
////rom_120x160_rgb u_rom (
////    .clka  (i_clk),
////    .ena   (in_win),
////    .addra (rom_addr),
////    .douta (rom_rgb)
////);
//    image_120_160_rom u_img_rom (
//        .clock   (i_clk),
//        .clken   (in_win),
//        .address (rom_addr),
//        .q       (rom_rgb)
//    );
//reg in_win_d1;
//always @(posedge i_clk or negedge i_rst_n) begin
//    if(!i_rst_n) begin
//        o_hs <= 0; o_vs <= 0; o_de <= 0; in_win_d1 <= 0; o_ov_valid <= 0;
//        o_r <= 0; o_g <= 0; o_b <= 0;
//    end else begin
//        o_hs <= i_hs; o_vs <= i_vs; o_de <= i_de;
//        in_win_d1 <= in_win;
//        o_ov_valid <= in_win_d1;
//        {o_r,o_g,o_b} <= rom_rgb;
//    end
//end
//
//endmodule


//module image_scale_overlay_rom #(
//    parameter integer DISP_W = 1280,
//    parameter integer DISP_H = 960,
//    parameter integer SRC_W  = 120,
//    parameter integer SRC_H  = 160
//)(
//    input  wire        i_clk,
//    input  wire        i_rst_n,
//
//    // 000:1x 001:2x 010:4x 011:1/2 100:1/4 101:1/8
//    input  wire [2:0]  i_scale_mode,
//
//    // 动态位置输入（顶层可按缩放后尺寸计算居中）
//    input  wire [10:0] i_begin_x,
//    input  wire [10:0] i_begin_y,
//
//    // 全屏时序与坐标
//    input  wire        i_hs,
//    input  wire        i_vs,
//    input  wire        i_de,
//    input  wire [10:0] i_x,
//    input  wire [10:0] i_y,
//
//    // 透传时序
//    output reg         o_hs,
//    output reg         o_vs,
//    output reg         o_de,
//
//    // overlay有效
//    output reg         o_ov_valid,
//
//    // overlay像素
//    output reg  [7:0]  o_r,
//    output reg  [7:0]  o_g,
//    output reg  [7:0]  o_b
//);
//
//    // -----------------------------
//    // 1) 计算缩放后显示尺寸
//    // -----------------------------
//    reg [10:0] disp_w, disp_h;
//    always @(*) begin
//        case (i_scale_mode)
//            3'b001: begin disp_w = SRC_W << 1; disp_h = SRC_H << 1; end // 2x
//            3'b010: begin disp_w = SRC_W << 2; disp_h = SRC_H << 2; end // 4x
//            3'b011: begin disp_w = SRC_W >> 1; disp_h = SRC_H >> 1; end // 1/2
//            3'b100: begin disp_w = SRC_W >> 2; disp_h = SRC_H >> 2; end // 1/4
//            3'b101: begin disp_w = SRC_W >> 3; disp_h = SRC_H >> 3; end // 1/8
//            default:begin disp_w = SRC_W;      disp_h = SRC_H;      end // 1x
//        endcase
//    end
//
//    // -----------------------------
//    // 2) 判断是否在overlay窗口内
//    // -----------------------------
//    wire in_win;
//    assign in_win = i_de &&
//                    (i_x >= i_begin_x) && (i_x < i_begin_x + disp_w) &&
//                    (i_y >= i_begin_y) && (i_y < i_begin_y + disp_h);
//
//    // 局部坐标
//    wire [10:0] local_x = i_x - i_begin_x;
//    wire [10:0] local_y = i_y - i_begin_y;
//
//    // -----------------------------
//    // 3) 显示坐标 -> 源图坐标（最近邻）
//    // -----------------------------
//    reg [10:0] src_x, src_y;
//    always @(*) begin
//        case (i_scale_mode)
//            3'b001: begin src_x = local_x >> 1; src_y = local_y >> 1; end // 2x
//            3'b010: begin src_x = local_x >> 2; src_y = local_y >> 2; end // 4x
//            3'b011: begin src_x = local_x << 1; src_y = local_y << 1; end // 1/2
//            3'b100: begin src_x = local_x << 2; src_y = local_y << 2; end // 1/4
//            3'b101: begin src_x = local_x << 3; src_y = local_y << 3; end // 1/8
//            default:begin src_x = local_x;      src_y = local_y;      end // 1x
//        endcase
//    end
//
//    // clamp，防止缩小时越界
//    wire [10:0] src_x_c = (src_x >= SRC_W) ? (SRC_W - 1) : src_x;
//    wire [10:0] src_y_c = (src_y >= SRC_H) ? (SRC_H - 1) : src_y;
//
//    // -----------------------------
//    // 4) ROM读地址
//    // -----------------------------
//    reg  [15:0] rom_addr;   // 120*160=19200 < 65536
//    wire [23:0] rom_rgb;
//
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if (!i_rst_n)
//            rom_addr <= 16'd0;
//        else if (in_win)
//            rom_addr <= src_y_c * SRC_W + src_x_c;
//    end
//
//    // !!! 这里替换成你工程实际ROM模块名/端口名 !!!
//    image_120_160_rom u_img_rom (
//        .clock   (i_clk),
//        .clken   (in_win),
//        .address (rom_addr),
//        .q       (rom_rgb)
//    );
//
//    // -----------------------------
//    // 5) 对齐时序（按同步ROM 1拍延迟处理）
//    // -----------------------------
//    reg in_win_d1;
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if (!i_rst_n) begin
//            o_hs       <= 1'b0;
//            o_vs       <= 1'b0;
//            o_de       <= 1'b0;
//            in_win_d1  <= 1'b0;
//            o_ov_valid <= 1'b0;
//            o_r        <= 8'd0;
//            o_g        <= 8'd0;
//            o_b        <= 8'd0;
//        end else begin
//            o_hs       <= i_hs;
//            o_vs       <= i_vs;
//            o_de       <= i_de;
//
//            in_win_d1  <= in_win;
//            o_ov_valid <= in_win_d1;
//
//            o_r        <= rom_rgb[23:16];
//            o_g        <= rom_rgb[15:8];
//            o_b        <= rom_rgb[7:0];
//        end
//    end
//
//endmodule

module image_scale_overlay_rom #(
    parameter integer DISP_W = 1280,
    parameter integer DISP_H = 960,
    parameter integer SRC_W  = 120,
    parameter integer SRC_H  = 160
)(
    input  wire        i_clk,
    input  wire        i_rst_n,

    // 000:1x 001:2x 010:4x 011:1/2 100:1/4 101:1/8
    input  wire [2:0]  i_scale_mode,

    // 动态起点（顶层按缩放后尺寸计算居中）
    input  wire [10:0] i_begin_x,
    input  wire [10:0] i_begin_y,

    // 全屏时序与坐标
    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [10:0] i_x,
    input  wire [10:0] i_y,

    // 时序透传（与像素输出对齐后）
    output reg         o_hs,
    output reg         o_vs,
    output reg         o_de,

    // 叠加有效
    output reg         o_ov_valid,

    // 叠加像素
    output reg  [7:0]  o_r,
    output reg  [7:0]  o_g,
    output reg  [7:0]  o_b
);

    // =========================================================
    // 0) 计算当前缩放后的显示尺寸（组合）
    // =========================================================
    reg [10:0] disp_w, disp_h;
    always @(*) begin
        case (i_scale_mode)
            3'b001: begin disp_w = SRC_W << 1; disp_h = SRC_H << 1; end // 2x
            3'b010: begin disp_w = SRC_W << 2; disp_h = SRC_H << 2; end // 4x
            3'b011: begin disp_w = SRC_W >> 1; disp_h = SRC_H >> 1; end // 1/2
            3'b100: begin disp_w = SRC_W >> 2; disp_h = SRC_H >> 2; end // 1/4
            3'b101: begin disp_w = SRC_W >> 3; disp_h = SRC_H >> 3; end // 1/8
            default:begin disp_w = SRC_W;      disp_h = SRC_H;      end // 1x
        endcase
    end

    // 当前像素是否落在overlay窗口
    wire in_win_c;
    assign in_win_c = i_de &&
                      (i_x >= i_begin_x) && (i_x < i_begin_x + disp_w) &&
                      (i_y >= i_begin_y) && (i_y < i_begin_y + disp_h);

    // 局部坐标（仅当in_win为1时有意义）
    wire [10:0] local_x_c = i_x - i_begin_x;
    wire [10:0] local_y_c = i_y - i_begin_y;

    // =========================================================
    // 1) 地址链路流水线（时序优化关键）
    //    S0: 锁存窗口标志和局部坐标
    //    S1: 缩放映射得到源坐标
    //    S2: clamp + 计算ROM地址
    //    S3: ROM同步读输出对齐
    // =========================================================

    // ---------- S0 ----------
    reg        in_win_s0;
    reg [10:0] lx_s0, ly_s0;
    reg [2:0]  scale_s0;   // 锁存scale，避免组合跨级

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            in_win_s0 <= 1'b0;
            lx_s0     <= 11'd0;
            ly_s0     <= 11'd0;
            scale_s0  <= 3'd0;
        end else begin
            in_win_s0 <= in_win_c;
            lx_s0     <= local_x_c;
            ly_s0     <= local_y_c;
            scale_s0  <= i_scale_mode;
        end
    end

    // ---------- S1 ----------
    reg        in_win_s1;
    reg [10:0] sx_s1, sy_s1;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            in_win_s1 <= 1'b0;
            sx_s1     <= 11'd0;
            sy_s1     <= 11'd0;
        end else begin
            in_win_s1 <= in_win_s0;
            case (scale_s0)
                3'b001: begin sx_s1 <= lx_s0 >> 1; sy_s1 <= ly_s0 >> 1; end // 2x
                3'b010: begin sx_s1 <= lx_s0 >> 2; sy_s1 <= ly_s0 >> 2; end // 4x
                3'b011: begin sx_s1 <= lx_s0 << 1; sy_s1 <= ly_s0 << 1; end // 1/2
                3'b100: begin sx_s1 <= lx_s0 << 2; sy_s1 <= ly_s0 << 2; end // 1/4
                3'b101: begin sx_s1 <= lx_s0 << 3; sy_s1 <= ly_s0 << 3; end // 1/8
                default:begin sx_s1 <= lx_s0;      sy_s1 <= ly_s0;      end // 1x
            endcase
        end
    end

    // clamp，防止越界
    wire [10:0] sx_c_s1 = (sx_s1 >= SRC_W) ? (SRC_W - 1) : sx_s1;
    wire [10:0] sy_c_s1 = (sy_s1 >= SRC_H) ? (SRC_H - 1) : sy_s1;

    // ---------- S2 ----------
    reg        in_win_s2;
    reg [15:0] rom_addr_s2;

    // 120 = 64 + 32 + 16 + 8，避免综合成慢乘法器（一般更稳）
    wire [15:0] row_mul_120 = (sy_c_s1 << 6) + (sy_c_s1 << 5) + (sy_c_s1 << 4) + (sy_c_s1 << 3);
    wire [15:0] rom_addr_c  = row_mul_120 + sx_c_s1;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            in_win_s2  <= 1'b0;
            rom_addr_s2 <= 16'd0;
        end else begin
            in_win_s2 <= in_win_s1;
            if (in_win_s1)
                rom_addr_s2 <= rom_addr_c;
        end
    end

    // ---------- ROM ----------
    wire [23:0] rom_rgb;

    // 注意：把这里模块名/端口名替换成你工程真实ROM IP
    image_120_160_rom u_img_rom (
        .clock   (i_clk),
        .clken   (in_win_s2),
        .address (rom_addr_s2),
        .q       (rom_rgb)
    );

    // ---------- S3 ----------
    reg in_win_s3;
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n)
            in_win_s3 <= 1'b0;
        else
            in_win_s3 <= in_win_s2;
    end

    // =========================================================
    // 2) 时序信号延迟对齐（S0~S3共4拍）
    // =========================================================
    reg hs_d0, hs_d1, hs_d2, hs_d3;
    reg vs_d0, vs_d1, vs_d2, vs_d3;
    reg de_d0, de_d1, de_d2, de_d3;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            hs_d0 <= 1'b0; hs_d1 <= 1'b0; hs_d2 <= 1'b0; hs_d3 <= 1'b0;
            vs_d0 <= 1'b0; vs_d1 <= 1'b0; vs_d2 <= 1'b0; vs_d3 <= 1'b0;
            de_d0 <= 1'b0; de_d1 <= 1'b0; de_d2 <= 1'b0; de_d3 <= 1'b0;
        end else begin
            hs_d0 <= i_hs; hs_d1 <= hs_d0; hs_d2 <= hs_d1; hs_d3 <= hs_d2;
            vs_d0 <= i_vs; vs_d1 <= vs_d0; vs_d2 <= vs_d1; vs_d3 <= vs_d2;
            de_d0 <= i_de; de_d1 <= de_d0; de_d2 <= de_d1; de_d3 <= de_d2;
        end
    end

    // =========================================================
    // 3) 输出
    // =========================================================
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_hs       <= 1'b0;
            o_vs       <= 1'b0;
            o_de       <= 1'b0;
            o_ov_valid <= 1'b0;
            o_r        <= 8'd0;
            o_g        <= 8'd0;
            o_b        <= 8'd0;
        end else begin
            o_hs       <= hs_d3;
            o_vs       <= vs_d3;
            o_de       <= de_d3;
            o_ov_valid <= in_win_s3;     // 与rom_rgb对齐
            o_r        <= rom_rgb[23:16];
            o_g        <= rom_rgb[15:8];
            o_b        <= rom_rgb[7:0];
        end
    end

endmodule










