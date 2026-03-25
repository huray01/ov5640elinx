`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-20-2026 14:31:49
// Design Name:
// Module Name: roi_beauty_stream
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


//module roi_beauty_stream #(
//    parameter ROI_X  = 320,
//    parameter ROI_Y  = 240,
//    parameter ROI_W  = 640,
//    parameter ROI_H  = 480
//)(
//    input               i_clk,
//    input               i_rst_n,
//
//    input               i_hs,
//    input               i_vs,
//    input               i_de,
//    input       [10:0]  i_x,
//    input       [10:0]  i_y,
//
//    input       [7:0]   i_r,
//    input       [7:0]   i_g,
//    input       [7:0]   i_b,
//
//    // 0~3档
//    // 0: 关闭
//    // 1: 弱  (7Y+M)/8
//    // 2: 中  (3Y+M)/4
//    // 3: 强  (Y+M)/2
//    input       [1:0]   i_beauty_level,
//
//    output  reg         o_hs,
//    output  reg         o_vs,
//    output  reg         o_de,
//    output  reg [7:0]   o_r,
//    output  reg [7:0]   o_g,
//    output  reg [7:0]   o_b
//);
//
//    // =========================================================
//    // 0) 输入Y给3x3矩阵
//    // =========================================================
//    wire [15:0] y_mul_in = i_r * 8'd77 + i_g * 8'd150 + i_b * 8'd29;
//    wire [7:0]  pre_img_y = y_mul_in[15:8];
//
//    wire        m_vs, m_hs, m_de;
//    wire [7:0]  p11,p12,p13,p21,p22,p23,p31,p32,p33;
//
//    vip_matrix_generate_3x3_8bit u_vip_matrix_generate_3x3_8bit(
//        .clk                (i_clk),
//        .rst_n              (i_rst_n),
//        .pre_frame_vsync    (i_vs),
//        .pre_frame_href     (i_hs),
//        .pre_frame_clken    (i_de),
//        .pre_img_y          (pre_img_y),
//        .matrix_frame_vsync (m_vs),
//        .matrix_frame_href  (m_hs),
//        .matrix_frame_clken (m_de),
//        .matrix_p11         (p11),
//        .matrix_p12         (p12),
//        .matrix_p13         (p13),
//        .matrix_p21         (p21),
//        .matrix_p22         (p22),
//        .matrix_p23         (p23),
//        .matrix_p31         (p31),
//        .matrix_p32         (p32),
//        .matrix_p33         (p33)
//    );
//
//    // =========================================================
//    // 1) 主链路延迟对齐（5拍）+ 再补2拍（给算法流水）
//    // =========================================================
//    localparam PIPE = 7; // 总延迟拍数
//
//    reg [7:0]  r_d [0:PIPE-1];
//    reg [7:0]  g_d [0:PIPE-1];
//    reg [7:0]  b_d [0:PIPE-1];
//    reg [10:0] x_d [0:PIPE-1];
//    reg [10:0] y_d [0:PIPE-1];
//    reg        hs_d[0:PIPE-1];
//    reg        vs_d[0:PIPE-1];
//    reg        de_d[0:PIPE-1];
//
//    integer i;
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if(!i_rst_n) begin
//            for(i=0;i<PIPE;i=i+1) begin
//                r_d[i]  <= 8'd0; g_d[i]  <= 8'd0; b_d[i]  <= 8'd0;
//                x_d[i]  <= 11'd0; y_d[i] <= 11'd0;
//                hs_d[i] <= 1'b0; vs_d[i] <= 1'b0; de_d[i] <= 1'b0;
//            end
//        end else begin
//            r_d[0]  <= i_r;   g_d[0]  <= i_g;   b_d[0]  <= i_b;
//            x_d[0]  <= i_x;   y_d[0]  <= i_y;
//            hs_d[0] <= i_hs;  vs_d[0] <= i_vs;  de_d[0] <= i_de;
//            for(i=1;i<PIPE;i=i+1) begin
//                r_d[i]  <= r_d[i-1];
//                g_d[i]  <= g_d[i-1];
//                b_d[i]  <= b_d[i-1];
//                x_d[i]  <= x_d[i-1];
//                y_d[i]  <= y_d[i-1];
//                hs_d[i] <= hs_d[i-1];
//                vs_d[i] <= vs_d[i-1];
//                de_d[i] <= de_d[i-1];
//            end
//        end
//    end
//
//    wire [7:0]  r_aln = r_d[PIPE-1];
//    wire [7:0]  g_aln = g_d[PIPE-1];
//    wire [7:0]  b_aln = b_d[PIPE-1];
//    wire [10:0] x_aln = x_d[PIPE-1];
//    wire [10:0] y_aln = y_d[PIPE-1];
//    wire        de_aln = de_d[PIPE-1];
//
//    // matrix时序也补2拍（让m_*和PIPE=7链路一致）
//    reg m_vs_d0, m_hs_d0, m_de_d0;
//    reg m_vs_d1, m_hs_d1, m_de_d1;
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if(!i_rst_n) begin
//            m_vs_d0<=0; m_hs_d0<=0; m_de_d0<=0;
//            m_vs_d1<=0; m_hs_d1<=0; m_de_d1<=0;
//        end else begin
//            m_vs_d0 <= m_vs; m_hs_d0 <= m_hs; m_de_d0 <= m_de;
//            m_vs_d1 <= m_vs_d0; m_hs_d1 <= m_hs_d0; m_de_d1 <= m_de_d0;
//        end
//    end
//
//    // =========================================================
//    // 2) 低时序压力磨皮核
//    //    - 去掉 /9 除法：mean ~= (sum*57)>>9
//    //    - 去掉YCbCr回写乘法链：用 dy 回加 RGB
//    // =========================================================
//
//    // S1: sum9
//    reg [11:0] sum9_s1;
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if(!i_rst_n) sum9_s1 <= 12'd0;
//        else         sum9_s1 <= p11+p12+p13+p21+p22+p23+p31+p32+p33;
//    end
//
//    // S2: mean ~= sum9/9  (57/512)
//    reg [17:0] mul57_s2;
//    reg [7:0]  mean_y_s2;
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if(!i_rst_n) begin
//            mul57_s2 <= 18'd0;
//            mean_y_s2 <= 8'd0;
//        end else begin
//            mul57_s2  <= (sum9_s1 << 6) - (sum9_s1 << 3) + sum9_s1; // *57
//            mean_y_s2 <= mul57_s2[17:9];
//        end
//    end
//
//    // 对齐像素Y
//    wire [15:0] y_mul_aln = r_aln * 8'd77 + g_aln * 8'd150 + b_aln * 8'd29;
//    wire [7:0]  y_in_aln  = y_mul_aln[15:8];
//
//    // S3: 强度混合
//    reg [7:0] y_beauty_s3;
//    always @(*) begin
//        case(i_beauty_level)
//            2'd0: y_beauty_s3 = y_in_aln;
//            2'd1: y_beauty_s3 = (({3'b0,y_in_aln}<<3) - {3'b0,y_in_aln} + {3'b0,mean_y_s2}) >> 3; // (7Y+M)/8
//            2'd2: y_beauty_s3 = (({2'b0,y_in_aln}<<1) + {2'b0,y_in_aln} + {2'b0,mean_y_s2}) >> 2; // (3Y+M)/4
//            default: y_beauty_s3 = ({1'b0,y_in_aln} + {1'b0,mean_y_s2}) >> 1;                      // (Y+M)/2
//        endcase
//    end
//
//    // S4: dy + 饱和加法
//    wire signed [8:0] dy = {1'b0,y_beauty_s3} - {1'b0,y_in_aln};
//
//    function [7:0] sat_add;
//        input [7:0] a;
//        input signed [8:0] d;
//        reg signed [9:0] t;
//        begin
//            t = {1'b0,a} + d;
//            if(t < 0) sat_add = 8'd0;
//            else if(t > 10'd255) sat_add = 8'd255;
//            else sat_add = t[7:0];
//        end
//    endfunction
//
//    wire [7:0] r_beauty = sat_add(r_aln, dy);
//    wire [7:0] g_beauty = sat_add(g_aln, dy);
//    wire [7:0] b_beauty = sat_add(b_aln, dy);
//
//    // ROI判定（不做肤色检测，减关键路径）
//    wire roi_hit = (x_aln >= ROI_X) && (x_aln < ROI_X + ROI_W) &&
//                   (y_aln >= ROI_Y) && (y_aln < ROI_Y + ROI_H);
//
////    wire use_beauty = de_aln && m_de_d1 && roi_hit && (i_beauty_level != 2'd0);
//wire [8:0] diff_abs = (y_in_aln >= mean_y_s2) ? (y_in_aln - mean_y_s2) : (mean_y_s2 - y_in_aln);
//wire noise_like = (diff_abs <= 9'd8);   // T=8，可调 6~10
//
//wire use_beauty = de_aln && m_de_d1 && roi_hit &&
//                  (i_beauty_level != 2'd0) &&
//                  noise_like;
//    // =========================================================
//    // 3) 输出
//    // =========================================================
//    always @(posedge i_clk or negedge i_rst_n) begin
//        if(!i_rst_n) begin
//            o_hs <= 1'b0;
//            o_vs <= 1'b0;
//            o_de <= 1'b0;
//            o_r  <= 8'd0;
//            o_g  <= 8'd0;
//            o_b  <= 8'd0;
//        end else begin
//            o_hs <= m_hs_d1;
//            o_vs <= m_vs_d1;
//            o_de <= m_de_d1;
//
//            if(m_de_d1) begin
//                o_r <= use_beauty ? r_beauty : r_aln;
//                o_g <= use_beauty ? g_beauty : g_aln;
//                o_b <= use_beauty ? b_beauty : b_aln;
//            end else begin
//                o_r <= 8'd0;
//                o_g <= 8'd0;
//                o_b <= 8'd0;
//            end
//        end
//    end
//
//endmodule

module roi_beauty_stream #(
    parameter ROI_X  = 320,
    parameter ROI_Y  = 240,
    parameter ROI_W  = 640,
    parameter ROI_H  = 480,

    // 去噪优先参数
    parameter DIFF_TH = 8,      // |meanY - Y|阈值，建议 6~10
    parameter PRE_DENOISE_EN = 1// 1: 开启ROI内预降噪(轻量IIR) 0:关闭
)(
    input               i_clk,
    input               i_rst_n,

    input               i_hs,
    input               i_vs,
    input               i_de,
    input       [10:0]  i_x,
    input       [10:0]  i_y,

    input       [7:0]   i_r,
    input       [7:0]   i_g,
    input       [7:0]   i_b,

    // 0~3档
    // 0: 关闭
    // 1: 弱  (7Y+M)/8
    // 2: 中  (3Y+M)/4
    // 3: 强  (Y+M)/2
    input       [1:0]   i_beauty_level,

    output  reg         o_hs,
    output  reg         o_vs,
    output  reg         o_de,
    output  reg [7:0]   o_r,
    output  reg [7:0]   o_g,
    output  reg [7:0]   o_b
);

    // =========================================================
    // 0) 输入Y给3x3矩阵
    // =========================================================
    wire [15:0] y_mul_in = i_r * 8'd77 + i_g * 8'd150 + i_b * 8'd29;
    wire [7:0]  pre_img_y = y_mul_in[15:8];

    wire        m_vs, m_hs, m_de;
    wire [7:0]  p11,p12,p13,p21,p22,p23,p31,p32,p33;

    vip_matrix_generate_3x3_8bit u_vip_matrix_generate_3x3_8bit(
        .clk                (i_clk),
        .rst_n              (i_rst_n),
        .pre_frame_vsync    (i_vs),
        .pre_frame_href     (i_hs),
        .pre_frame_clken    (i_de),
        .pre_img_y          (pre_img_y),
        .matrix_frame_vsync (m_vs),
        .matrix_frame_href  (m_hs),
        .matrix_frame_clken (m_de),
        .matrix_p11         (p11),
        .matrix_p12         (p12),
        .matrix_p13         (p13),
        .matrix_p21         (p21),
        .matrix_p22         (p22),
        .matrix_p23         (p23),
        .matrix_p31         (p31),
        .matrix_p32         (p32),
        .matrix_p33         (p33)
    );

    // =========================================================
    // 1) 主链路延迟对齐（7拍）
    // =========================================================
    localparam PIPE = 7;

    reg [7:0]  r_d [0:PIPE-1];
    reg [7:0]  g_d [0:PIPE-1];
    reg [7:0]  b_d [0:PIPE-1];
    reg [10:0] x_d [0:PIPE-1];
    reg [10:0] y_d [0:PIPE-1];
    reg        hs_d[0:PIPE-1];
    reg        vs_d[0:PIPE-1];
    reg        de_d[0:PIPE-1];

    integer i;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            for(i=0;i<PIPE;i=i+1) begin
                r_d[i]  <= 8'd0; g_d[i]  <= 8'd0; b_d[i]  <= 8'd0;
                x_d[i]  <= 11'd0; y_d[i] <= 11'd0;
                hs_d[i] <= 1'b0; vs_d[i] <= 1'b0; de_d[i] <= 1'b0;
            end
        end else begin
            r_d[0]  <= i_r;   g_d[0]  <= i_g;   b_d[0]  <= i_b;
            x_d[0]  <= i_x;   y_d[0]  <= i_y;
            hs_d[0] <= i_hs;  vs_d[0] <= i_vs;  de_d[0] <= i_de;
            for(i=1;i<PIPE;i=i+1) begin
                r_d[i]  <= r_d[i-1];
                g_d[i]  <= g_d[i-1];
                b_d[i]  <= b_d[i-1];
                x_d[i]  <= x_d[i-1];
                y_d[i]  <= y_d[i-1];
                hs_d[i] <= hs_d[i-1];
                vs_d[i] <= vs_d[i-1];
                de_d[i] <= de_d[i-1];
            end
        end
    end

    wire [7:0]  r_aln = r_d[PIPE-1];
    wire [7:0]  g_aln = g_d[PIPE-1];
    wire [7:0]  b_aln = b_d[PIPE-1];
    wire [10:0] x_aln = x_d[PIPE-1];
    wire [10:0] y_aln = y_d[PIPE-1];
    wire        de_aln = de_d[PIPE-1];

    // matrix时序再补2拍
    reg m_vs_d0, m_hs_d0, m_de_d0;
    reg m_vs_d1, m_hs_d1, m_de_d1;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            m_vs_d0<=0; m_hs_d0<=0; m_de_d0<=0;
            m_vs_d1<=0; m_hs_d1<=0; m_de_d1<=0;
        end else begin
            m_vs_d0 <= m_vs;    m_hs_d0 <= m_hs;    m_de_d0 <= m_de;
            m_vs_d1 <= m_vs_d0; m_hs_d1 <= m_hs_d0; m_de_d1 <= m_de_d0;
        end
    end

    // =========================================================
    // 2) 低时序压力磨皮核
    // =========================================================

    // S1: 3x3 sum
    reg [11:0] sum9_s1;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) sum9_s1 <= 12'd0;
        else         sum9_s1 <= p11+p12+p13+p21+p22+p23+p31+p32+p33;
    end

    // S2: mean ~= sum9/9 -> (sum9*57)>>9
    reg [17:0] mul57_s2;
    reg [7:0]  mean_y_s2;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            mul57_s2  <= 18'd0;
            mean_y_s2 <= 8'd0;
        end else begin
            mul57_s2  <= (sum9_s1 << 6) - (sum9_s1 << 3) + sum9_s1; // *57
            mean_y_s2 <= mul57_s2[17:9];
        end
    end

    // 对齐像素Y
    wire [15:0] y_mul_aln = r_aln * 8'd77 + g_aln * 8'd150 + b_aln * 8'd29;
    wire [7:0]  y_in_aln  = y_mul_aln[15:8];

    // ROI判定
    wire roi_hit = (x_aln >= ROI_X) && (x_aln < ROI_X + ROI_W) &&
                   (y_aln >= ROI_Y) && (y_aln < ROI_Y + ROI_H);

    // =========================================================
    // 3) ROI内预降噪（轻量IIR，不加额外乘法器）
    //    y_dn = (3*y_dn_prev + y_in)>>2
    //    只在ROI内更新；出ROI/消隐区复位为当前值
    // =========================================================
    reg [7:0] y_dn;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            y_dn <= 8'd0;
        end else if(de_aln && roi_hit && PRE_DENOISE_EN) begin
            y_dn <= (({2'b0,y_dn}<<1) + {2'b0,y_dn} + {2'b0,y_in_aln}) >> 2;
        end else begin
            y_dn <= y_in_aln;
        end
    end

    wire [7:0] y_base = PRE_DENOISE_EN ? y_dn : y_in_aln;

    // =========================================================
    // 4) 强度混合 + 阈值门控（去噪优先）
    // =========================================================
    reg [7:0] y_beauty;
    always @(*) begin
        case(i_beauty_level)
            2'd0: y_beauty = y_base;
            2'd1: y_beauty = (({3'b0,y_base}<<3) - {3'b0,y_base} + {3'b0,mean_y_s2}) >> 3; // (7Y+M)/8
            2'd2: y_beauty = (({2'b0,y_base}<<1) + {2'b0,y_base} + {2'b0,mean_y_s2}) >> 2; // (3Y+M)/4
            default: y_beauty = ({1'b0,y_base} + {1'b0,mean_y_s2}) >> 1;                    // (Y+M)/2
        endcase
    end

    wire [8:0] diff_abs = (y_base >= mean_y_s2) ? (y_base - mean_y_s2) : (mean_y_s2 - y_base);
    wire noise_like = (diff_abs <= DIFF_TH);

    wire use_beauty = de_aln && m_de_d1 && roi_hit &&
                      (i_beauty_level != 2'd0) &&
                      noise_like;

    // dy回加RGB（低开销）
    wire signed [8:0] dy = {1'b0,y_beauty} - {1'b0,y_base};

    function [7:0] sat_add;
        input [7:0] a;
        input signed [8:0] d;
        reg signed [9:0] t;
        begin
            t = {1'b0,a} + d;
            if(t < 0) sat_add = 8'd0;
            else if(t > 10'd255) sat_add = 8'd255;
            else sat_add = t[7:0];
        end
    endfunction

    wire [7:0] r_beauty = sat_add(r_aln, dy);
    wire [7:0] g_beauty = sat_add(g_aln, dy);
    wire [7:0] b_beauty = sat_add(b_aln, dy);

    // =========================================================
    // 5) 输出
    // =========================================================
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            o_hs <= 1'b0;
            o_vs <= 1'b0;
            o_de <= 1'b0;
            o_r  <= 8'd0;
            o_g  <= 8'd0;
            o_b  <= 8'd0;
        end else begin
            o_hs <= m_hs_d1;
            o_vs <= m_vs_d1;
            o_de <= m_de_d1;

            if(m_de_d1) begin
                o_r <= use_beauty ? r_beauty : r_aln;
                o_g <= use_beauty ? g_beauty : g_aln;
                o_b <= use_beauty ? b_beauty : b_aln;
            end else begin
                o_r <= 8'd0;
                o_g <= 8'd0;
                o_b <= 8'd0;
            end
        end
    end

endmodule









