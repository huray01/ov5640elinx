`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-12-2026 17:17:19
// Design Name:
// Module Name: image_translate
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


module image_translate
(
    input   wire				i_clk,       // 像素时钟 (Pixel Clock)
    input   wire				i_rst_n,

    // 显示器时序输入
    input	wire				i_hsyn,
    input	wire				i_vsyn,
    input	wire				i_en_pos,    // 输入的有效显示区域使能
    input	wire[11:0]			i_x_pos,     // 全局X坐标
    input	wire [11:0] 		i_y_pos,     // 全局Y坐标
	
    // ---------------- 新增：与前级 FIFO 的接口 ----------------
    input   wire [23:0]         i_fifo_rdata,// 包含 {R, G, B} 各8位
    input   wire                i_fifo_empty,
    output  wire                o_fifo_rd_en,// 读使能信号，去 FIFO pop 数据

    // ---------------- 视频输出 ----------------
    output	wire				o_hs,
    output	wire				o_vs,
    output	wire				o_en,	
    output  reg[7:0]			o_r,
    output  reg  [7:0]			o_g,
    output  reg  [7:0]			o_b	
);

parameter  H_ACTIVE 		= 1280; 
parameter  V_ACTIVE 		= 960; 

// 平移参数为有符号数 (>0右移/下移，<0左移/上移)
parameter signed H_MOVE_X	= -500;                                
parameter signed V_MOVE_Y	= -400; 

// =========================================================================
// 核心逻辑：分离正负平移参数
// 向右/向下（正数）：由本模块产生黑边延迟 FIFO 读取。
// 向左/向上（负数）：由于超出屏幕，必须由 SDRAM 控制器跳过这些像素，本模块只补右/下侧黑边。
// =========================================================================
wire[11:0] padding_top  = (V_MOVE_Y > 0) ? V_MOVE_Y : 12'd0;
wire [11:0] padding_left = (H_MOVE_X > 0) ? H_MOVE_X : 12'd0;

// 计算图像在屏幕上的实际有效显示边界
wire [11:0] valid_x_end  = (H_MOVE_X < 0) ? (H_ACTIVE + H_MOVE_X) : H_ACTIVE;
wire [11:0] valid_y_end  = (V_MOVE_Y < 0) ? (V_ACTIVE + V_MOVE_Y) : V_ACTIVE;

reg signed [11:0] h_cnt;
reg signed [11:0] v_cnt;

reg  hsyn_d0, vsyn_d0, en_pos_d0;
wire de_d0; // 屏幕有效区域使能

// 屏幕区域判定
assign de_d0 = i_en_pos && (i_x_pos < H_ACTIVE) && (i_y_pos < V_ACTIVE) ? 1'b1 : 1'b0;

// 同步打拍
always@(posedge i_clk) begin	
	hsyn_d0		<= i_hsyn;
	vsyn_d0		<= i_vsyn;
	en_pos_d0	<= i_en_pos;		
end

assign o_hs  = hsyn_d0;
assign o_vs  = vsyn_d0;
assign o_en  = en_pos_d0;

// 局部坐标计数器 (全屏)
always@(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        h_cnt <= 12'd0;
        v_cnt <= 12'd0;
    end
    else if(de_d0) begin
		if(h_cnt == H_ACTIVE - 1'b1) begin
			h_cnt <= 12'd0;
            if(v_cnt == V_ACTIVE - 1'b1)
                v_cnt <= 12'd0;
            else 
                v_cnt <= v_cnt + 12'd1;
        end
		else begin
			h_cnt <= h_cnt + 12'd1;
        end
    end
end

// =========================================================================
// FIFO 读请求生成 (仅在图像实际应该显示的区域才请求 FIFO 数据)
// =========================================================================
wire image_active_area = de_d0 && 
                         (h_cnt >= padding_left) && (h_cnt < valid_x_end) &&
                         (v_cnt >= padding_top)  && (v_cnt < valid_y_end);

// 组合逻辑输出 FIFO 读使能（提前量取决于你 FIFO 的 Latency，这里假设FWFT模式，0延时）
// 如果你的 FIFO 是 standard 模式(1 cycle 延迟)，你需要提前一个时钟周期 assert rd_en
assign o_fifo_rd_en = image_active_area && !i_fifo_empty;

// =========================================================================
// 像素输出与边界消隐
// =========================================================================
always@(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        o_r <= 8'd0; o_g <= 8'd0; o_b <= 8'd0;
    end
    else if(en_pos_d0) begin // 注意这里使用打了一拍的en_pos_d0与FIFO数据对齐
        // 打了一拍的有效区域判定
        if( (h_cnt > padding_left) && (h_cnt <= valid_x_end) &&
            (v_cnt >= padding_top) && (v_cnt < valid_y_end) ) 
        begin
            // 在图像区域内，输出 FIFO 的数据
            o_r <= i_fifo_rdata[23:16];
            o_g <= i_fifo_rdata[15:8];
            o_b <= i_fifo_rdata[7:0];
        end
        else begin
            // 移位产生的空白区域，强制输出黑色
            o_r <= 8'd0;
            o_g <= 8'd0;
            o_b <= 8'd0;
        end
    end
    else begin
        // 屏幕消隐区输出白或黑
        o_r <= 8'hff; o_g <= 8'hff; o_b <= 8'hff;
    end
end

endmodule