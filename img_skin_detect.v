`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-20-2026 10:25:28
// Design Name:
// Module Name: img_skin_detect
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


module img_skin_detect(
    input  wire        i_clk,
    input  wire        i_rst_n,

    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [10:0] i_x,
    input  wire [10:0] i_y,
    input  wire [7:0]  i_r,
    input  wire [7:0]  i_g,
    input  wire [7:0]  i_b,

    output reg         o_hs,
    output reg         o_vs,
    output reg         o_de,
    output wire  [7:0]  o_r,
    output wire  [7:0]  o_g,
    output wire  [7:0]  o_b
    );
	
	wire        i_hs_1;
    wire        i_vs_1;
    wire        i_de_1;
//    wire [10:0] i_x_1;
//    wire [10:0] i_y_1;
    wire [7:0]  i_r_1;
//    wire [7:0]  i_g_1;
//    wire [7:0]  i_b_1;
	
	
	img_skin_color u_img_skin_color
(
	.i_clk(i_clk),
	.i_rst_n(i_rst_n),

	.i_hsyn(i_hs),
	.i_vsyn(i_vs),
	.i_de(i_de),
	.i_r(i_r),
	.i_g(i_g),
	.i_b(i_b),		
	
	.o_hs(i_hs_1),
	.o_vs(i_vs_1),
	.o_de(i_de_1),	
	.o_r(i_r_1),
	.o_g(),
	.o_b()	
);
	wire        i_hs_2;
    wire        i_vs_2;
    wire        i_de_2;
    wire [7:0]  i_r_2;
image_bin_close u_image_bin_close
(
	.i_clk(i_clk),
	.i_rst_n(i_rst_n),

	.i_hsyn(i_hs_1),
	.i_vsyn(i_vs_1),
	.i_en(i_de_1),
	.i_binary(i_r_1),
	
	.o_hs(i_hs_2),
	.o_vs(i_vs_2),
	.o_en(i_de_2),	
	.o_binary(i_r_2)
);

image_skin_select #(
    .H_ACTIVE  (1280),
    .V_ACTIVE   (960),
    .MAX_RUNS(128),
    // box color
    .R_VALUE     (8'hFF),
    .G_VALUE     (8'h00),
    .B_VALUE     (8'h00),

    // validity threshold
    .AREA_MIN    (32'd3000),
    .AREA_MAX    (32'd250000),
    .W_MIN       (11'd30),
    .H_MIN       (11'd30)
)
u_image_skin_select(
	.i_clk(i_clk),
	.i_rst_n(i_rst_n),

	.i_hsyn(i_hs_2),
	.i_vsyn(i_vs_2),
	.i_de(i_de_2),
	.i_mask(i_r_2),
//	.i_g(i_r_2),
//	.i_b(i_r_2),
	.i_r_original(i_r),
	.i_g_original(i_g),
	.i_b_original(i_b),	
	.i_x_pos(i_x),
	.i_y_pos(i_y),
	.o_r(o_r),
	.o_g(o_g),
	.o_b(o_b)	
);
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        o_hs <= 1'b0;
        o_vs <= 1'b0;
        o_de <= 1'b0;
    end
    else begin
        o_hs <= i_hs_2;
        o_vs <= i_vs_2;
        o_de <= i_de_2;
    end
end
endmodule
