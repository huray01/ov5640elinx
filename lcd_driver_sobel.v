`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 05-18-2025 16:41:50
// Design Name:
// Module Name: lcd_driver_sobel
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


module lcd_driver_sobel
(  	
	//global clock
	input			clk,			//system clock
	input			rst_n,     		//sync reset
	
	//lcd interface
	output			lcd_dclk,   	//lcd pixel clock
	output			lcd_blank,		//lcd blank
	output			lcd_sync,		//lcd sync
	output			lcd_hs,	    	//lcd horizontal sync
	output			lcd_vs,	    	//lcd vertical sync
	output			lcd_en,			//lcd display enable
	output	[15:0]	lcd_rgb,		//lcd display data

	//user interface
	output			lcd_request,	//lcd data request
	output			lcd_framesync,	//lcd frame sync
	output	[10:0]	lcd_xpos,		//lcd horizontal coordinate
	output	[10:0]	lcd_ypos,		//lcd vertical coordinate
	input	[15:0]	lcd_data		//lcd data
);	 
`include "lcd_para.v"  
// 新增图像居中参数定义（建议放在lcd_para.v中）
localparam IMG_WIDTH  = 1024;  // 图像宽度
localparam IMG_HEIGHT = 720;   // 图像高度
localparam H_START = (`H_DISP - IMG_WIDTH)/2;  // 水平起始位置 = (1600-1024)/2=288
localparam V_START = (`V_DISP - IMG_HEIGHT)/2; // 垂直起始位置 = (900-720)/2=90


/*******************************************
		SYNC--BACK--DISP--FRONT
*******************************************/
//------------------------------------------
//h_sync counter & generator（无需修改）
reg [10:0] hcnt; 
always @ (posedge clk or negedge rst_n)
begin
	if (!rst_n)
		hcnt <= 11'd0;
	else
		begin
        if(hcnt < `H_TOTAL - 1'b1)			
            hcnt <= hcnt + 1'b1;
        else
            hcnt <= 11'd0;
		end
end 
assign	lcd_hs = (hcnt <= `H_SYNC - 1'b1) ? 1'b0 : 1'b1;

//------------------------------------------
//v_sync counter & generator（无需修改）
reg [10:0] vcnt;
always@(posedge clk or negedge rst_n)
begin
	if (!rst_n)
		vcnt <= 11'b0;
	else if(hcnt == `H_TOTAL - 1'b1)	
		begin
		if(vcnt < `V_TOTAL - 1'b1)	
			vcnt <= vcnt + 1'b1;
		else
			vcnt <= 11'd0;
		end
end
assign	lcd_vs = (vcnt <= `V_SYNC - 1'b1) ? 1'b0 : 1'b1;

//------------------------------------------
// 时钟与空白信号（无需修改）
assign	lcd_dclk = ~clk;
assign	lcd_blank = lcd_hs & lcd_vs;		
assign	lcd_sync = 1'b0;

// 修改显示使能区域（居中1024x720）
assign	lcd_en = (hcnt >= `H_SYNC + `H_BACK + H_START && 
                 hcnt < `H_SYNC + `H_BACK -	H_START + `H_DISP) &&
                (vcnt >= `V_SYNC + `V_BACK + V_START && 
                 vcnt < `V_SYNC + `V_BACK - V_START + `V_DISP) 
                ? 1'b1 : 1'b0;

assign	lcd_rgb = lcd_en ? lcd_data : 16'd0;
assign	lcd_framesync = lcd_vs;

//------------------------------------------
// 修改数据请求信号（提前1周期）
assign	lcd_request = (hcnt >= `H_SYNC + `H_BACK + H_START  && 
                      hcnt < `H_SYNC + `H_BACK - H_START + `H_DISP ) &&
                     (vcnt >= `V_SYNC + `V_BACK + V_START && 
                      vcnt < `V_SYNC + `V_BACK - V_START + `V_DISP) 
                     ? 1'b1 : 1'b0;

//// 修改坐标映射（基于图像区域）					 
//assign	lcd_xpos = lcd_request ? 
//                   (hcnt - (`H_SYNC + `H_BACK + H_START - 1'b1)) : 11'd0;
//assign	lcd_ypos = lcd_request ? 
//                   (vcnt - (`V_SYNC + `V_BACK + V_START - 1'b1)) : 11'd0;
assign	lcd_xpos = lcd_request ? 
                  (hcnt - (`H_SYNC + `H_BACK  - 1'b1)) : 11'd0;
assign	lcd_ypos = lcd_request ? 
                  (vcnt - (`V_SYNC + `V_BACK  - 1'b1)) : 11'd0;

endmodule
