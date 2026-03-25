`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 20:09:53
// Design Name:
// Module Name: VIP_Bit_Erosion_Detector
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

module VIP_Bit_Erosion_Detector #(
    parameter [10:0] IMG_HDISP = 11'd1024,  // 图像水平分辨率
    parameter [10:0] IMG_VDISP = 11'd720    // 图像垂直分辨率
)(
    // 全局时钟
    input               clk,                // 像素时钟
    input               rst_n,              // 异步复位(低有效)
    
    // 输入图像接口
    input               per_frame_vsync,    // 垂直同步
    input               per_frame_href,     // 行有效
    input               per_frame_clken,    // 像素使能
    input               per_img_Bit,        // 二值像素输入(1:有效,0:无效)
    
    // 输出图像接口
    output              post_frame_vsync,   // 处理后垂直同步
    output              post_frame_href,    // 处理后行有效
    output              post_frame_clken,   // 处理后像素使能
    output              post_img_Bit        // 处理后二值像素
);

// ==========================================================
// 5x5矩阵生成模块实例化
// ==========================================================
wire            matrix_frame_vsync;
wire            matrix_frame_href;
wire            matrix_frame_clken;
wire            matrix_p11, matrix_p12, matrix_p13, matrix_p14, matrix_p15;
wire            matrix_p21, matrix_p22, matrix_p23, matrix_p24, matrix_p25;
wire            matrix_p31, matrix_p32, matrix_p33, matrix_p34, matrix_p35; 
wire            matrix_p41, matrix_p42, matrix_p43, matrix_p44, matrix_p45;
wire            matrix_p51, matrix_p52, matrix_p53, matrix_p54, matrix_p55;

VIP_Matrix_Generate_3X3_1Bit #(
    .IMG_HDISP(IMG_HDISP),
    .IMG_VDISP(IMG_VDISP)
)u_VIP_Matrix_Generate_5X5_1Bit (
    .clk                (clk),
    .rst_n              (rst_n),
    .per_frame_vsync    (per_frame_vsync),
    .per_frame_href     (per_frame_href),
    .per_frame_clken    (per_frame_clken),
    .per_img_Bit        (per_img_Bit),
    .matrix_frame_vsync (matrix_frame_vsync),
    .matrix_frame_href  (matrix_frame_href),
    .matrix_frame_clken (matrix_frame_clken),
    // 5x5矩阵输出
    .matrix_p11(matrix_p11), .matrix_p12(matrix_p12), .matrix_p13(matrix_p13), 
    .matrix_p14(matrix_p14), .matrix_p15(matrix_p15),
    .matrix_p21(matrix_p21), .matrix_p22(matrix_p22), .matrix_p23(matrix_p23),
    .matrix_p24(matrix_p24), .matrix_p25(matrix_p25),
    .matrix_p31(matrix_p31), .matrix_p32(matrix_p32), .matrix_p33(matrix_p33),
    .matrix_p34(matrix_p34), .matrix_p35(matrix_p35),
    .matrix_p41(matrix_p41), .matrix_p42(matrix_p42), .matrix_p43(matrix_p43),
    .matrix_p44(matrix_p44), .matrix_p45(matrix_p45),
    .matrix_p51(matrix_p51), .matrix_p52(matrix_p52), .matrix_p53(matrix_p53),
    .matrix_p54(matrix_p54), .matrix_p55(matrix_p55)
);

// ==========================================================
// 5x5腐蚀处理
// 5x5区域内所有像素为1时输出1，否则输出0
// ==========================================================
wire erosion_5x5_result = 
    matrix_p11 & matrix_p12 & matrix_p13 & matrix_p14 & matrix_p15 &
    matrix_p21 & matrix_p22 & matrix_p23 & matrix_p24 & matrix_p25 &
    matrix_p31 & matrix_p32 & matrix_p33 & matrix_p34 & matrix_p35 &
    matrix_p41 & matrix_p42 & matrix_p43 & matrix_p44 & matrix_p45 &
    matrix_p51 & matrix_p52 & matrix_p53 & matrix_p54 & matrix_p55;

// 腐蚀结果寄存器
reg post_img_Bit_reg;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)
        post_img_Bit_reg <= 1'b0;
    else
        post_img_Bit_reg <= erosion_5x5_result;
end

// ==========================================================
// 控制信号同步(4周期延迟，匹配5x5处理流水线)
// ==========================================================
reg [3:0] per_frame_vsync_r;
reg [3:0] per_frame_href_r;
reg [3:0] per_frame_clken_r;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        per_frame_vsync_r <= 4'b0;
        per_frame_href_r <= 4'b0;
        per_frame_clken_r <= 4'b0;
    end else begin
        per_frame_vsync_r <= {per_frame_vsync_r[2:0], matrix_frame_vsync};
        per_frame_href_r <= {per_frame_href_r[2:0], matrix_frame_href};
        per_frame_clken_r <= {per_frame_clken_r[2:0], matrix_frame_clken};
    end
end

// ==========================================================
// 输出赋值
// ==========================================================
assign post_frame_vsync = per_frame_vsync_r[3];
assign post_frame_href = per_frame_href_r[3];
assign post_frame_clken = per_frame_clken_r[3];
assign post_img_Bit = post_frame_href ? post_img_Bit_reg : 1'b0;

endmodule

