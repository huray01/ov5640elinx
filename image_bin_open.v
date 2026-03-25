`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-17-2026 10:43:05
// Design Name:
// Module Name: image_bin_open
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

module image_bin_open
(
	input   wire				i_clk,
	input   wire				i_rst_n,

	input	wire				i_hsyn,
	input	wire				i_vsyn,
	input	wire				i_en,
	input	wire [7:0]			i_binary,
	
	output	wire 				o_hs,
	output	wire 				o_vs,
	output	wire 				o_en,	
	output  wire [7:0]			o_binary
);


wire 		erode_hsyn;
wire 		erode_vsyn;
wire 		erode_de;	
wire [7:0]	erode_data;

wire 		dilate_hsyn;
wire 		dilate_vsyn;
wire 		dilate_de;	
wire [7:0]	dilate_data;

assign 		o_hs		= dilate_hsyn;
assign 		o_vs		= dilate_vsyn;
assign 		o_en		= dilate_de;		
assign 		o_binary	= dilate_data;

image_bin_erode u_image_erode_filtering
(
	.i_clk			(i_clk				),
	.i_rst_n		(i_rst_n			),
	.i_hsyn		    (i_hsyn				),
	.i_vsyn		    (i_vsyn				),
	.i_en		    (i_en				),
	.i_binary		(i_binary			),
	.o_hs		    (erode_hsyn			),
	.o_vs		    (erode_vsyn			),
	.o_en		    (erode_de			),	
	.o_binary		(erode_data 		)
);

image_bin_dilate u_image_dilate_filtering
(
	.i_clk			(i_clk				),
	.i_rst_n		(i_rst_n			),
	.i_hsyn		    (erode_hsyn			),
	.i_vsyn		    (erode_vsyn			),
	.i_en		    (erode_de			),
	.i_binary		(erode_data 		),
	.o_hs		    (dilate_hsyn		),
	.o_vs		    (dilate_vsyn		),
	.o_en		    (dilate_de			),	
	.o_binary		(dilate_data 		)
);

endmodule
