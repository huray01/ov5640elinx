`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-25-2026 11:06:39
// Design Name:
// Module Name: beauty_filter_top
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


module beauty_filter_top #(
    parameter SMOOTH_LEVEL = 10'd400 // 磨皮强度，越大越平滑
)(
    input           clk,
    input           rst_n,
    
    input           i_hs,
    input           i_vs,
    input           i_de,
    input [7:0]     i_r,
    input [7:0]     i_g,
    input [7:0]     i_b,
    
    output          o_hs,
    output          o_vs,
    output          o_de,
    output [7:0]    o_r,
    output [7:0]    o_g,
    output [7:0]    o_b
);

    // 内部 3x3 矩阵信号
    wire [7:0] r11,r12,r13,r21,r22,r23,r31,r32,r33;
    wire [7:0] g11,g12,g13,g21,g22,g23,g31,g32,g33;
    wire [7:0] b11,b12,b13,b21,b22,b23,b31,b32,b33;
    
    // 1. 生成 R 矩阵 (时序信号由此模块传递)
    wire m_hs, m_vs, m_de;
//    vip_matrix_generate_3x3_8bit u_matrix_r (
//        .clk(clk), .rst_n(rst_n),
//        .pre_frame_vsync(i_vs), .pre_frame_href(i_hs), .pre_frame_de(i_de),
//        .img_data(i_r),
//        .matrix_p11(r11), .matrix_p12(r12), .matrix_p13(r13),
//        .matrix_p21(r21), .matrix_p22(r22), .matrix_p23(r23),
//        .matrix_p31(r31), .matrix_p32(r32), .matrix_p33(r33),
//        .post_frame_vsync(m_vs), .post_frame_href(m_hs), .post_frame_de(m_de)
//    );
    vip_matrix_generate_3x3_8bit u_matrix_r(
        .clk                (clk),
        .rst_n              (rst_n),
        .pre_frame_vsync    (i_vs),
        .pre_frame_href     (i_hs),
        .pre_frame_clken    (i_de),
        .pre_img_y          (i_r),
        .matrix_frame_vsync (m_vs),
        .matrix_frame_href  (m_hs),
        .matrix_frame_clken (m_de),
        .matrix_p11         (r11),
        .matrix_p12         (r12),
        .matrix_p13         (r13),
        .matrix_p21         (r21),
        .matrix_p22         (r22),
        .matrix_p23         (r23),
        .matrix_p31         (r31),
        .matrix_p32         (r32),
        .matrix_p33         (r33)
    );
    // 2. 生成 G, B 矩阵 (只需取数据，时序用上面的即可)
//    vip_matrix_generate_3x3_8bit u_matrix_g (
//        .clk(clk), .rst_n(rst_n),
//        .pre_frame_vsync(i_vs), .pre_frame_href(i_hs), .pre_frame_de(i_de),
//        .img_data(i_g),
//        .matrix_p11(g11), .matrix_p12(g12), .matrix_p13(g13),
//        .matrix_p21(g21), .matrix_p22(g22), .matrix_p23(g23),
//        .matrix_p31(g31), .matrix_p32(g32), .matrix_p33(g33)
//    );
    vip_matrix_generate_3x3_8bit u_matrix_g(
        .clk                (clk),
        .rst_n              (rst_n),
        .pre_frame_vsync    (i_vs),
        .pre_frame_href     (i_hs),
        .pre_frame_clken    (i_de),
        .pre_img_y          (i_r),
        .matrix_frame_vsync (),
        .matrix_frame_href  (),
        .matrix_frame_clken (),
        .matrix_p11         (g11),
        .matrix_p12         (g12),
        .matrix_p13         (g13),
        .matrix_p21         (g21),
        .matrix_p22         (g22),
        .matrix_p23         (g23),
        .matrix_p31         (g31),
        .matrix_p32         (g32),
        .matrix_p33         (g33)
    );
	
//    vip_matrix_generate_3x3_8bit u_matrix_b (
//        .clk(clk), .rst_n(rst_n),
//        .pre_frame_vsync(i_vs), .pre_frame_href(i_hs), .pre_frame_de(i_de),
//        .img_data(i_b),
//        .matrix_p11(b11), .matrix_p12(b12), .matrix_p13(b13),
//        .matrix_p21(b21), .matrix_p22(b22), .matrix_p23(b23),
//        .matrix_p31(b31), .matrix_p32(b32), .matrix_p33(b33)
//    );
   vip_matrix_generate_3x3_8bit u_matrix_b(
        .clk                (clk),
        .rst_n              (rst_n),
        .pre_frame_vsync    (i_vs),
        .pre_frame_href     (i_hs),
        .pre_frame_clken    (i_de),
        .pre_img_y          (i_r),
        .matrix_frame_vsync (),
        .matrix_frame_href  (),
        .matrix_frame_clken (),
        .matrix_p11         (b11),
        .matrix_p12         (b12),
        .matrix_p13         (b13),
        .matrix_p21         (b21),
        .matrix_p22         (b22),
        .matrix_p23         (b23),
        .matrix_p31         (b31),
        .matrix_p32         (b32),
        .matrix_p33         (b33)
    );
	
	
    // 3. 计算磨皮 (实例化之前给你的计算模块)
    // 注意：o_hs/vs/de 只取其中一个实例的即可，因为是同步的
    Image_Skin_Smoothing #(8, SMOOTH_LEVEL) u_smooth_r (
        .clk(clk), .rst_n(rst_n),
        .p11(r11), .p12(r12), .p13(r13), .p21(r21), .p22(r22), .p23(r23), .p31(r31), .p32(r32), .p33(r33),
        .i_hsync(m_hs), .i_vsync(m_vs), .i_de(m_de),
        .o_result(o_r), .o_hsync(o_hs), .o_vsync(o_vs), .o_de(o_de)
    );

    Image_Skin_Smoothing #(8, SMOOTH_LEVEL) u_smooth_g (
        .clk(clk), .rst_n(rst_n),
        .p11(g11), .p12(g12), .p13(g13), .p21(g21), .p22(g22), .p23(g23), .p31(g31), .p32(g32), .p33(g33),
        .i_hsync(m_hs), .i_vsync(m_vs), .i_de(m_de),
        .o_result(o_g)
    );

    Image_Skin_Smoothing #(8, SMOOTH_LEVEL) u_smooth_b (
        .clk(clk), .rst_n(rst_n),
        .p11(b11), .p12(b12), .p13(b13), .p21(b21), .p22(b22), .p23(b23), .p31(b31), .p32(b32), .p33(b33),
        .i_hsync(m_hs), .i_vsync(m_vs), .i_de(m_de),
        .o_result(o_b)
    );

endmodule