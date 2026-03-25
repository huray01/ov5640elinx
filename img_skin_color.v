`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-20-2026 10:37:20
// Design Name:
// Module Name: img_skin_color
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


module img_skin_color
(
	input   wire				i_clk,
	input   wire				i_rst_n,

	input	wire				i_hsyn,
	input	wire				i_vsyn,
	input	wire				i_de,
	input	wire [7:0]			i_r,
	input	wire [7:0] 			i_g,
	input	wire [7:0] 			i_b,		
	
	output	wire				o_hs,
	output	wire				o_vs,
	output	wire				o_de,	
	output  wire [7:0]			o_r,
	output  wire [7:0]			o_g,
	output  wire [7:0]			o_b	
);

// ycbcr0(:,:,1)  =  0.2568*image_in_r + 0.5041*image_in_g + 0.0979*image_in_b + 16; 
// ycbcr0(:,:,2)  = -0.1482*image_in_r - 0.2910*image_in_g + 0.4392*image_in_b + 128;
// ycbcr0(:,:,3)  =  0.4392*image_in_r - 0.3678*image_in_g - 0.0714*image_in_b + 128;

// ycbcr0(:,:,1)  = 256*( 0.2568*image_in_r + 0.5041*image_in_g + 0.0979*image_in_b + 16 )>>8; 
// ycbcr0(:,:,2)  = 256*(-0.1482*image_in_r - 0.2910*image_in_g + 0.4392*image_in_b + 128)>>8;
// ycbcr0(:,:,3)  = 256*( 0.4392*image_in_r - 0.3678*image_in_g - 0.0714*image_in_b + 128)>>8;

// ycbcr0(:,:,1)  = (66*image_in_r + 129*image_in_g + 25*image_in_b + 4096  )>>8; 
// ycbcr0(:,:,2)  = (-38*image_in_r - 74*image_in_g + 112*image_in_b + 32768)>>8;
// ycbcr0(:,:,3)  = (112*image_in_r - 94*image_in_g - 18*image_in_b + 32768 )>>8;

reg [15:0] r_d0;
reg [15:0] g_d0;
reg [15:0] b_d0;

reg [15:0] r_d1;
reg [15:0] g_d1;
reg [15:0] b_d1;

reg [15:0] r_d2;
reg [15:0] g_d2;
reg [15:0] b_d2;

reg [15:0] y_d0;
reg [15:0] cb_d0;
reg [15:0] cr_d0;

reg [7:0] y_d1;
reg [7:0] cb_d1;
reg [7:0] cr_d1;

reg [7:0] skin_color_r;
reg [7:0] skin_color_g;
reg [7:0] skin_color_b;

reg [3:0] hsyn;
reg [3:0] vsyn;
reg [3:0] de;

always@(posedge i_clk or negedge i_rst_n) 
begin
    if(!i_rst_n)
	begin
        r_d0 <= 16'd0;
        g_d0 <= 16'd0;
        b_d0 <= 16'd0;
		r_d1 <= 16'd0;
		g_d1 <= 16'd0;
		b_d1 <= 16'd0;
		r_d2 <= 16'd0;
		g_d2 <= 16'd0;
		b_d2 <= 16'd0;	
    end
    else 
	begin
        r_d0 <= 66  * i_r;
        g_d0 <= 129 * i_g;
        b_d0 <= 25  * i_b;
		r_d1 <= 38  * i_r;
		g_d1 <= 74  * i_g;
		b_d1 <= 112 * i_b;
		r_d2 <= 112 * i_r;
		g_d2 <= 94  * i_g;
		b_d2 <= 18  * i_b;	        	
    end
end

always@(posedge i_clk or negedge i_rst_n) 
begin
    if(!i_rst_n)
	begin
		y_d0  <= 16'd0;
		cb_d0 <= 16'd0;
		cr_d0 <= 16'd0;
    end
    else 
	begin
		y_d0  <= r_d0 + g_d0 + b_d0 + 4096 ;
		cb_d0 <= b_d1 - r_d1 - g_d1 + 32768;
		cr_d0 <= r_d2 - g_d2 - b_d2 + 32768;      	
    end
end

always@(posedge i_clk or negedge i_rst_n) 
begin
    if(!i_rst_n)
	begin
		y_d1  <= 8'd0;
		cb_d1 <= 8'd0;
		cr_d1 <= 8'd0;
    end
    else 
	begin
		y_d1  <= y_d0[15:8];
		cb_d1 <= cb_d0[15:8];
		cr_d1 <= cr_d0[15:8];      	
    end
end

always@(posedge i_clk or negedge i_rst_n) 
begin
    if(!i_rst_n)
	begin
		skin_color_r <= 8'd0;
		skin_color_g <= 8'd0;
		skin_color_b <= 8'd0;
    end
    else if(cb_d1 > 77 && cb_d1 < 127 && cr_d1 > 133 && cr_d1 < 173)
	begin
		skin_color_r <= 8'd255;
		skin_color_g <= 8'd255;
		skin_color_b <= 8'd255;     	
    end
    else 
	begin
		skin_color_r <= 8'd0;
		skin_color_g <= 8'd0;
		skin_color_b <= 8'd0;     	
    end	
end

always@(posedge i_clk ) 
begin
	hsyn	<= {hsyn[2:0],i_hsyn};
	vsyn	<= {vsyn[2:0],i_vsyn};
	de		<= {de[2:0],i_de};
end

assign 	o_hs	= hsyn[3];
assign 	o_vs	= vsyn[3];
assign 	o_r		= skin_color_r;
assign 	o_g		= skin_color_g;
assign 	o_b 	= skin_color_b;
assign 	o_de	= de[3];

endmodule
