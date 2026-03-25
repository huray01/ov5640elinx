`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 13:31:19
// Design Name:
// Module Name: image_log_stream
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


//module image_log_stream
//(
//	input   wire				i_clk,
//	input   wire				i_rst_n,
//
//	input	wire				i_hsyn,
//	input	wire				i_vsyn,
//	input	wire				i_en,
//	input	wire [7:0]			i_r,
//	input	wire [7:0] 			i_g,
//	input	wire [7:0] 			i_b,		
//	
//	output	wire 				o_hs,
//	output	wire 				o_vs,
//	output	wire 				o_en,	
//	output  wire [7:0]			o_r,
//	output  wire [7:0]			o_g,
//	output  wire [7:0]			o_b	
//);
//
////同步输出使能信号
//	assign o_hs = i_hsyn;
//	assign o_vs = i_vsyn;
//	assign o_en = i_en;
//
//image_rom_log_para u_i_r
//(
//	.clka	(i_clk		),
//	.addra	(i_r		),
//	.ena	(1'b1		),
//	.douta	(o_r		)
//);
//
//image_rom_log_para u_i_g
//(
//	.clka	(i_clk		),
//	.addra	(i_g		),
//	.ena	(1'b1		),
//	.douta	(o_g		)
//);
//
//image_rom_log_para u_i_b
//(
//	.clka	(i_clk		),
//	.addra	(i_b		),
//	.ena	(1'b1		),
//	.douta	(o_b		)
//);
//
//endmodule

module image_log_stream
(
    input   wire                i_clk,
    input   wire                i_rst_n,

    input   wire                i_hsyn,
    input   wire                i_vsyn,
    input   wire                i_en,
    input   wire [7:0]          i_r,
    input   wire [7:0]          i_g,
    input   wire [7:0]          i_b,

    output  wire                o_hs,
    output  wire                o_vs,
    output  wire                o_en,
    output  wire [7:0]          o_r,
    output  wire [7:0]          o_g,
    output  wire [7:0]          o_b
);

// -----------------------------------------------------------------------------
// 说明：
// 1) 假设 image_rom_log_para 为同步ROM（1拍延迟）
// 2) 因此将 hs/vs/en 同步延迟1拍与 o_r/o_g/o_b 对齐
// 3) 修复原代码中 B 通道地址误接 i_g 的问题（改为 i_b）
// -----------------------------------------------------------------------------

reg hsyn_d0, vsyn_d0, en_d0;

// 同步信号打一拍，对齐 ROM 输出数据
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        hsyn_d0 <= 1'b0;
        vsyn_d0 <= 1'b0;
        en_d0   <= 1'b0;
    end else begin
        hsyn_d0 <= i_hsyn;
        vsyn_d0 <= i_vsyn;
        en_d0   <= i_en;
    end
end

assign o_hs = hsyn_d0;
assign o_vs = vsyn_d0;
assign o_en = en_d0;

// R 通道 log LUT
image_rom_log_para u_i_r
(
    .clka   (i_clk),
    .addra  (i_r),
    .ena    (i_en),   // 也可改 1'b1；建议用 i_en
    .douta  (o_r)
);

// G 通道 log LUT
image_rom_log_para u_i_g
(
    .clka   (i_clk),
    .addra  (i_g),
    .ena    (i_en),
    .douta  (o_g)
);

// B 通道 log LUT（已修正：addra 接 i_b）
image_rom_log_para u_i_b
(
    .clka   (i_clk),
    .addra  (i_b),
    .ena    (i_en),
    .douta  (o_b)
);

endmodule
