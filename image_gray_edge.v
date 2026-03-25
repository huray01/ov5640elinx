`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-17-2026 11:44:45
// Design Name:
// Module Name: image_gray_edge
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


module image_gray_edge
(
	input   wire				i_clk,
	input   wire				i_rst_n,

	input	wire				i_hsyn,
	input	wire				i_vsyn,
	input	wire				i_en,
	input	wire [7:0]			i_gray,
	
	output	wire 				o_hs,
	output	wire 				o_vs,
	output	wire 				o_en,	
	output  wire [7:0]			o_gray
);


wire 		erode_hsyn;
wire 		erode_vsyn;
wire 		erode_de;	
wire [7:0]	erode_data;

wire 		dilate_hsyn;
wire 		dilate_vsyn;
wire 		dilate_de;	
wire [7:0]	dilate_data;

assign 		o_hs		= erode_hsyn;
assign 		o_vs		= erode_vsyn;
assign 		o_en		= erode_de;		
assign 		o_gray		= dilate_data - erode_data;

image_dilate_gray u_image_dilate_gray
(
	.i_clk			(i_clk				),
	.i_rst_n		(i_rst_n			),
	.i_hsyn		    (i_hsyn				),
	.i_vsyn		    (i_vsyn				),
	.i_en		    (i_en				),
	.i_gray			(i_gray				),
	.o_hs		    (dilate_hsyn		),
	.o_vs		    (dilate_vsyn		),
	.o_en		    (dilate_de			),	
	.o_gray			(dilate_data		)
);

image_erode_gray u_image_erode_gray
(
	.i_clk			(i_clk				),
	.i_rst_n		(i_rst_n			),
	.i_hsyn		    (i_hsyn				),
	.i_vsyn		    (i_vsyn				),
	.i_en		    (i_en				),
	.i_gray			(i_gray				),
	.o_hs		    (erode_hsyn			),
	.o_vs		    (erode_vsyn			),
	.o_en		    (erode_de			),	
	.o_gray			(erode_data 		)
);

endmodule
