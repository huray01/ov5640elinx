`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 20:09:22
// Design Name:
// Module Name: RGB565_YCbCr_gray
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


module RGB565_YCbCr_gray (
    input               clk,     // 像素时钟(24MHz)
    input               rst_n,
	input		[2:0]	change,	
    // RGB565输入
    input       [4:0]   cmos_R,
    input       [5:0]   cmos_G,
    input       [4:0]   cmos_B,
    // 控制信号输入
    input               per_frame_clken,
    input               per_frame_vsync,
    input               per_frame_href,
    // 输出信号
    output  reg [0:0]   img_Y,   // 二值化输出(肤色为1)
    output      [7:0]   img_Cb,  // Cb分量(调试用)
    output      [7:0]   img_Cr,  // Cr分量(调试用)
    output              post_frame_clken,
    output              post_frame_vsync,
    output              post_frame_href
);
    reg  [7:0] CB_LOW;  // Cb下限阈值
    reg  [7:0] CB_HIGH;  // Cb上限阈值
    reg  [7:0] CR_LOW;  // Cr下限阈值
    reg  [7:0] CR_HIGH;   // Cr上限阈值
always @(*) begin
        case (change)
            3'b000: begin  // 默认蓝色检测
                CB_LOW  <= 8'd80;  // Cb下限
                CB_HIGH <= 8'd120;  // Cb上限
                CR_LOW  <= 8'd160;   // Cr下限
                CR_HIGH <= 8'd240;  // Cr上限
            end
            3'b001: begin  // 绿色物体检测
                CB_LOW  <= 8'd16;   // Cb下限
                CB_HIGH <= 8'd120;  // Cb上限
                CR_LOW  <= 8'd16;  // Cr下限
                CR_HIGH <= 8'd120;  // Cr上限
            end
            3'b010: begin  // 紫色色物体检测
                CB_LOW  <= 8'd120;  // Cb下限
                CB_HIGH <= 8'd150;  // Cb上限
                CR_LOW  <= 8'd190;   // Cr下限
                CR_HIGH <= 8'd240;  // Cr上限
            end
            3'b011: begin  // 红色物体检测
                CB_LOW  <= 8'd170;   // Cb下限
                CB_HIGH <= 8'd220;  // Cb上限
                CR_LOW  <= 8'd100;  // Cr下限
                CR_HIGH <= 8'd140;  // Cr上限
            end
			 3'b100: begin  // 白色物体检测
                CB_LOW  <= 8'd100;   // Cb下限
                CB_HIGH <= 8'd120;  // Cb上限
                CR_LOW  <= 8'd140;  // Cr下限
                CR_HIGH <= 8'd160;  // Cr上限
            end
			 3'b101: begin  // 黄色物体检测
                CB_LOW  <= 8'd130;   // Cb下限
                CB_HIGH <= 8'd190;  // Cb上限
                CR_LOW  <= 8'd70;  // Cr下限
                CR_HIGH <= 8'd120;  // Cr上限
            end
			 3'b110: begin  // 青色物体检测
                CB_LOW  <= 8'd16;   // Cb下限
                CB_HIGH <= 8'd100;  // Cb上限
                CR_LOW  <= 8'd120;  // Cr下限
                CR_HIGH <= 8'd190;  // Cr上限
            end
			 3'b111: begin  // 肤色物体检测
                CB_LOW  <= 8'd77;   // Cb下限
                CB_HIGH <= 8'd127;  // Cb上限
                CR_LOW  <= 8'd133;  // Cr下限
                CR_HIGH <= 8'd173;  // Cr上限
            end
        endcase
end
// ==========================================================
// 第一阶段: RGB565转RGB888 (组合逻辑)
// ==========================================================
wire [7:0] cmos_R0 = {cmos_R, cmos_R[4:2]};  // R分量扩展
wire [7:0] cmos_G0 = {cmos_G, cmos_G[5:4]};  // G分量扩展
wire [7:0] cmos_B0 = {cmos_B, cmos_B[4:2]};  // B分量扩展

// ==========================================================
// 第二阶段: RGB888转YCbCr - 乘法运算 (流水线级1)
// 使用移位相加优化替代乘法器
// ==========================================================
// Y = 0.299R + 0.587G + 0.114B → (77R + 150G + 29B) >> 8
reg [15:0] R_x77, G_x150, B_x29;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        R_x77 <= 16'd0; G_x150 <= 16'd0; B_x29 <= 16'd0;
    end else if(per_frame_clken) begin
        // 77 = 64 + 8 + 4 + 1 → (x<<6) + (x<<3) + (x<<2) + x
        R_x77 <= (cmos_R0<<6) + (cmos_R0<<3) + (cmos_R0<<2) + cmos_R0;
        // 150 = 128 + 16 + 4 + 2 → (x<<7) + (x<<4) + (x<<2) + (x<<1)
        G_x150 <= (cmos_G0<<7) + (cmos_G0<<4) + (cmos_G0<<2) + (cmos_G0<<1);
        // 29 = 16 + 8 + 4 + 1 → (x<<4) + (x<<3) + (x<<2) + x
        B_x29 <= (cmos_G0<<4) + (cmos_G0<<3) + (cmos_G0<<2) + cmos_G0;
    end
end

// Cb = -0.1687R - 0.3313G + 0.5B + 128 → (-43R -85G +128B +32768)>>8
reg [15:0] R_x43, G_x85, B_x128;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        R_x43 <= 16'd0; G_x85 <= 16'd0; B_x128 <= 16'd0;
    end else if(per_frame_clken) begin
        // 43 = 32 + 8 + 2 + 1
        R_x43 <= (cmos_R0<<5) + (cmos_R0<<3) + (cmos_R0<<1) + cmos_R0;
        // 85 = 64 + 16 + 4 + 1
        G_x85 <= (cmos_G0<<6) + (cmos_G0<<4) + (cmos_G0<<2) + cmos_G0;
        // 128 = 128
        B_x128 <= cmos_B0<<7;
    end
end

// Cr = 0.5R - 0.4187G - 0.0813B + 128 → (128R -107G -21B +32768)>>8
reg [15:0] R_x128, G_x107, B_x21;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        R_x128 <= 16'd0; G_x107 <= 16'd0; B_x21 <= 16'd0;
    end else if(per_frame_clken) begin
        // 128 = 128
        R_x128 <= cmos_R0<<7;
        // 107 = 64 + 32 + 8 + 2 + 1
        G_x107 <= (cmos_G0<<6) + (cmos_G0<<5) + (cmos_G0<<3) + (cmos_G0<<1) + cmos_G0;
        // 21 = 16 + 4 + 1
        B_x21 <= (cmos_G0<<4) + (cmos_G0<<2) + cmos_G0;
    end
end

// ==========================================================
// 第三阶段: RGB888转YCbCr - 加法运算 (流水线级2)
// ==========================================================
reg [16:0] img_Y0;   // 扩展1位防止溢出
reg [16:0] img_Cb0;
reg [16:0] img_Cr0;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        img_Y0 <= 17'd0; img_Cb0 <= 17'd0; img_Cr0 <= 17'd0;
    end else if(per_frame_clken) begin
        img_Y0  <= R_x77 + G_x150 + B_x29;
        img_Cb0 <= B_x128 - R_x43 - G_x85 + 17'd32768;
        img_Cr0 <= R_x128 - G_x107 - B_x21 + 17'd32768;
    end
end

// ==========================================================
// 第四阶段: 取结果高8位(带四舍五入) (流水线级3)
// ==========================================================
reg [7:0] img_Y1, img_Cb1, img_Cr1;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        img_Y1 <= 8'd0; img_Cb1 <= 8'd0; img_Cr1 <= 8'd0;
    end else if(per_frame_clken) begin
        // 四舍五入: 加0.5(即加128然后取高8位)
        img_Y1  <= (img_Y0[15:0]  + 16'd128) >> 8;
        img_Cb1 <= (img_Cb0[15:0] + 16'd128) >> 8;
        img_Cr1 <= (img_Cr0[15:0] + 16'd128) >> 8;
    end
end

// ==========================================================
// 第五阶段: 肤色检测 (流水线级4)
// ==========================================================
reg skin_pixel;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        skin_pixel <= 1'b0;
    end else if(per_frame_clken) begin
        skin_pixel <= (img_Cb1 > CB_LOW)  && (img_Cb1 < CB_HIGH) && 
                      (img_Cr1 > CR_LOW)  && (img_Cr1 < CR_HIGH);
    end
end

// ==========================================================
// 控制信号同步 (4级延迟匹配数据处理流水线)
// ==========================================================
reg [3:0] per_frame_clken_r;
reg [3:0] per_frame_href_r;
reg [3:0] per_frame_vsync_r;

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        per_frame_clken_r <= 4'b0;
        per_frame_href_r  <= 4'b0;
        per_frame_vsync_r <= 4'b0;
    end else begin
        per_frame_clken_r <= {per_frame_clken_r[2:0], per_frame_clken};
        per_frame_href_r  <= {per_frame_href_r[2:0],  per_frame_href};
        per_frame_vsync_r <= {per_frame_vsync_r[2:0], per_frame_vsync};
    end
end

assign post_frame_clken = per_frame_clken_r[3];
assign post_frame_href  = per_frame_href_r[3];
assign post_frame_vsync = per_frame_vsync_r[3];

// ==========================================================
// 输出寄存器 (流水线级5)
// ==========================================================
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        img_Y <= 1'b0;
    end else if(post_frame_clken) begin
        img_Y <= post_frame_href ? skin_pixel : 1'b0;
    end
end

assign img_Cb = post_frame_href ? img_Cb1 : 8'd0;
assign img_Cr = post_frame_href ? img_Cr1 : 8'd0;

endmodule
