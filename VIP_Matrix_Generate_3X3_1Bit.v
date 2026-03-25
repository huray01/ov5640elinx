`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 20:16:36
// Design Name:
// Module Name: VIP_Matrix_Generate_3X3_1Bit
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


module VIP_Matrix_Generate_3X3_1Bit #(
    parameter [10:0] IMG_HDISP = 11'd1024,  // 图像水平分辨率
    parameter [10:0] IMG_VDISP = 11'd720    // 图像垂直分辨率
)(
    // 全局时钟
    input               clk,                // 像素时钟
    input               rst_n,              // 全局复位
    
    // 输入图像接口
    input               per_frame_vsync,    // 垂直同步有效信号
    input               per_frame_href,     // 行有效信号
    input               per_frame_clken,    // 像素时钟使能
    input               per_img_Bit,        // 二值像素输入(1:有效,0:无效)
    
    // 输出图像接口
    output              matrix_frame_vsync, // 处理后垂直同步
    output              matrix_frame_href,  // 处理后行有效
    output              matrix_frame_clken, // 处理后像素使能
    output reg          matrix_p11, matrix_p12, matrix_p13, matrix_p14, matrix_p15, // 5X5矩阵输出
    output reg          matrix_p21, matrix_p22, matrix_p23, matrix_p24, matrix_p25,
    output reg          matrix_p31, matrix_p32, matrix_p33, matrix_p34, matrix_p35,
    output reg          matrix_p41, matrix_p42, matrix_p43, matrix_p44, matrix_p45,
    output reg          matrix_p51, matrix_p52, matrix_p53, matrix_p54, matrix_p55
);

// 行缓存数据线
wire row1_data;  // 第1行数据(最早的行)
wire row2_data;  // 第2行数据
wire row3_data;  // 第3行数据
wire row4_data;  // 第4行数据
reg  row5_data;  // 第5行数据(当前行)

// 当前行数据寄存器
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        row5_data <= 0;
    else if (per_frame_clken)
        row5_data <= per_img_Bit;
end

// 行移位寄存器实例化
Shift_RAM_1Bit  u_Line_Shift_RAM_Row1 (
    .clock(clk),
    .clken(per_frame_clken),
    .pre_frame_href(per_frame_href),
    .shiftin(row5_data),
    .taps0x(row4_data),  // 第4行
    .taps1x(row3_data)   // 第3行
);

Shift_RAM_1Bit  u_Line_Shift_RAM_Row2 (
    .clock(clk),
    .clken(per_frame_clken),
    .pre_frame_href(per_frame_href),
    .shiftin(row3_data),
    .taps0x(row2_data),  // 第2行
    .taps1x(row1_data)   // 第1行
);

// 控制信号延迟(4周期延迟)
reg [3:0] per_frame_vsync_r;
reg [3:0] per_frame_href_r;
reg [3:0] per_frame_clken_r;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        per_frame_vsync_r <= 0;
        per_frame_href_r <= 0;
        per_frame_clken_r <= 0;
    end else begin
        per_frame_vsync_r <= {per_frame_vsync_r[2:0], per_frame_vsync};
        per_frame_href_r <= {per_frame_href_r[2:0], per_frame_href};
        per_frame_clken_r <= {per_frame_clken_r[2:0], per_frame_clken};
    end
end

assign matrix_frame_vsync = per_frame_vsync_r[3];
assign matrix_frame_href = per_frame_href_r[3];
assign matrix_frame_clken = per_frame_clken_r[3];

// 5x5矩阵生成逻辑
reg [4:0] row1_shift, row2_shift, row3_shift, row4_shift, row5_shift;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        // 初始化所有行为0
        {row1_shift, row2_shift, row3_shift, row4_shift, row5_shift} <= 0;
        // 初始化矩阵输出
        {matrix_p11, matrix_p12, matrix_p13, matrix_p14, matrix_p15} <= 0;
        {matrix_p21, matrix_p22, matrix_p23, matrix_p24, matrix_p25} <= 0;
        {matrix_p31, matrix_p32, matrix_p33, matrix_p34, matrix_p35} <= 0;
        {matrix_p41, matrix_p42, matrix_p43, matrix_p44, matrix_p45} <= 0;
        {matrix_p51, matrix_p52, matrix_p53, matrix_p54, matrix_p55} <= 0;
    end 
    else if (per_frame_href_r[3]) begin  // 使用延迟后的href信号
        if (per_frame_clken_r[3]) begin  // 使用延迟后的clken信号
            // 行移位寄存器更新
            row1_shift <= {row1_shift[3:0], row1_data};
            row2_shift <= {row2_shift[3:0], row2_data};
            row3_shift <= {row3_shift[3:0], row3_data};
            row4_shift <= {row4_shift[3:0], row4_data};
            row5_shift <= {row5_shift[3:0], row5_data};
            
            // 5x5矩阵输出
            {matrix_p11, matrix_p12, matrix_p13, matrix_p14, matrix_p15} <= row1_shift;
            {matrix_p21, matrix_p22, matrix_p23, matrix_p24, matrix_p25} <= row2_shift;
            {matrix_p31, matrix_p32, matrix_p33, matrix_p34, matrix_p35} <= row3_shift;
            {matrix_p41, matrix_p42, matrix_p43, matrix_p44, matrix_p45} <= row4_shift;
            {matrix_p51, matrix_p52, matrix_p53, matrix_p54, matrix_p55} <= row5_shift;
        end
    end
    else begin
        // 行无效时清零
        {row1_shift, row2_shift, row3_shift, row4_shift, row5_shift} <= 0;
    end
end

endmodule
