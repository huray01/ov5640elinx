`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-25-2026 10:52:24
// Design Name:
// Module Name: Image_Skin_Smoothing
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


/*
    Module: Image_Skin_Smoothing
    Description: 3x3 Local Adaptive Variance Filter (Guided Filter Style)
    Latency: 7 Clocks
*/
/*
    Module: Image_Skin_Smoothing
    Description: 3x3 Local Adaptive Variance Filter (Fixed Multiple Drivers Error)
    Latency: 7 Clocks
*/
module Image_Skin_Smoothing #(
    parameter DATA_WIDTH = 8,
    parameter SMOOTH_STRENGTH = 10'd500 // 阈值Eps
)(
    input                       clk,
    input                       rst_n,
    
    // 3x3 窗口像素输入
    input [DATA_WIDTH-1:0]      p11, p12, p13,
    input [DATA_WIDTH-1:0]      p21, p22, p23,
    input [DATA_WIDTH-1:0]      p31, p32, p33,
    
    // 视频同步信号输入
    input                       i_hsync,
    input                       i_vsync,
    input                       i_de,
    
    // 处理后像素及同步信号输出
    output [DATA_WIDTH-1:0]     o_result,
    output                      o_hsync,
    output                      o_vsync,
    output                      o_de
);

    // --- 内部常数 ---
    localparam INV_9 = 16'd7282; // 1/9 * 2^16

    // --- 信号定义 ---
    reg [11:0] sum;
    reg [19:0] sum_sq;
    reg [DATA_WIDTH-1:0] p22_d1, p22_d2, p22_d3, p22_d4, p22_d5, p22_d6, p22_d7;
    reg [7:0]  hsync_r, vsync_r, de_r;
    
    reg [DATA_WIDTH-1:0] mean;
    reg [19:0]           mean_sq;
    reg signed [20:0]    var;
    reg [15:0]           weight_fixed;
    
    reg signed [15:0]    diff;
    reg signed [23:0]    adj_diff;
    reg [DATA_WIDTH-1:0] final_pixel;
    
    // 均值信号延迟线 (用于对齐 Step 2 到 Step 5 的计算)
    reg [DATA_WIDTH-1:0] mean_d1, mean_d2, mean_d3, mean_d4, mean_d5;

    // --- Step 1: 计算和与平方和 (Latency: 1) ---
    always @(posedge clk) begin
        sum <= p11 + p12 + p13 + p21 + p22 + p23 + p31 + p32 + p33;
        sum_sq <= (p11*p11) + (p12*p12) + (p13*p13) + 
                  (p21*p21) + (p22*p22) + (p23*p23) + 
                  (p31*p31) + (p32*p32) + (p33*p33);
        p22_d1 <= p22;
    end

    // --- Step 2: 计算均值 (Latency: 1) ---
    always @(posedge clk) begin
        mean    <= (sum * INV_9) >> 16;
        mean_sq <= ((sum * INV_9) >> 16) * ((sum * INV_9) >> 16);
        p22_d2  <= p22_d1;
    end

    // --- Step 3: 计算方差 (Latency: 1) ---
    always @(posedge clk) begin
        var    <= ((sum_sq * INV_9) >> 16) - mean_sq;
        p22_d3 <= p22_d2;
    end

    // --- Step 4: 计算权重 (Latency: 2) ---
    wire [20:0] var_safe = (var[20] == 1'b1) ? 21'd0 : var; // 防止负数方差
    wire [20:0] divisor  = var_safe + SMOOTH_STRENGTH;
    
    always @(posedge clk) begin
        // 此处为简化除法，实际工程建议替换为 Divider IP
        weight_fixed <= (var_safe << 8) / divisor; 
        p22_d4 <= p22_d3;
        p22_d5 <= p22_d4; 
    end

    // --- Step 5: 核心对齐逻辑与最终合成 (Latency: 2) ---
    // 1. 均值延迟线：将 Step 2 产生的 mean 延迟 5 拍，与 Step 4 结束后的数据对齐
    always @(posedge clk) begin
        mean_d1 <= mean;
        mean_d2 <= mean_d1;
        mean_d3 <= mean_d2;
        mean_d4 <= mean_d3;
        mean_d5 <= mean_d4;
    end

    // 2. 混合计算
    always @(posedge clk) begin
        // 计算差值 (P_in - Mean)
        diff <= p22_d5 - mean_d3; // p22_d5 对应 Step 4 结束，mean_d3 为对应时刻的均值
        p22_d6 <= p22_d5;
        
        // 最终合成
        adj_diff <= diff * weight_fixed;
        final_pixel <= mean_d5 + (adj_diff >> 8);
        p22_d7 <= p22_d6;
    end

    // --- Step 6: 同步信号延迟补偿 (共 7 拍) ---
    always @(posedge clk) begin
        if (!rst_n) begin
            hsync_r <= 8'b0;
            vsync_r <= 8'b0;
            de_r    <= 8'b0;
        end else begin
            hsync_r <= {hsync_r[6:0], i_hsync};
            vsync_r <= {vsync_r[6:0], i_vsync};
            de_r    <= {de_r[6:0], i_de};
        end
    end

    assign o_result = final_pixel;
    assign o_hsync  = hsync_r[7];
    assign o_vsync  = vsync_r[7];
    assign o_de     = de_r[7];

endmodule
