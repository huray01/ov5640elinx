`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-18-2026 13:51:55
// Design Name:
// Module Name: VIP_RGB888_MIN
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


module VIP_RGB888_MIN
(
    //global clock
    input           clk,
    input           rst_n,
    
    //Image data prepared to be processed
    input               per_frame_vsync,
    input               per_frame_href,
    input               per_frame_clken,
    input       [7:0]   per_img_red,
    input       [7:0]   per_img_green,
    input       [7:0]   per_img_blue,
    
    //Image data has been processed
    output reg          post_frame_vsync,
    output reg          post_frame_href,
    output reg          post_frame_clken,
    output reg  [7:0]   post_RGB_MIN
);

always@(posedge clk or negedge rst_n)
    if(rst_n == 1'b0)
        post_RGB_MIN <= 8'h0;
    else    if((per_img_red <= per_img_green) && (per_img_red <= per_img_blue))
        post_RGB_MIN <= per_img_red;
    else    if((per_img_green <= per_img_red) && (per_img_green <= per_img_blue))
        post_RGB_MIN <= per_img_green;
    else
        post_RGB_MIN <= per_img_blue;
        
//ÑÓ³ÙÒ»¸öÅÄ
always@(posedge clk) begin
    post_frame_vsync <= per_frame_vsync;
    post_frame_href <= per_frame_href;
    post_frame_clken <= per_frame_clken;
end
   
endmodule