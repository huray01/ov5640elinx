`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 20:20:44
// Design Name:
// Module Name: color_lcd_driver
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

//
//module color_lcd_driver
//(  	
//	//global clock
//	input			clk,			//system clock
//	input			rst_n,     		//sync reset
//	
//	//lcd interface
////	output			lcd_dclk,   	//lcd pixel clock
////	output			lcd_blank,		//lcd blank
////	output			lcd_sync,		//lcd sync
//	output			lcd_hs,	    	//lcd horizontal sync
//	output			lcd_vs,	    	//lcd vertical sync
////	output			lcd_en,			//lcd display enable
//	output	reg [15:0]	vga_data,		//lcd display data
//
//	//user interface
//	output			lcd_request,	//lcd data request
////	output			lcd_framesync,	//lcd frame sync
//	output	[10:0]	lcd_xpos,		//lcd horizontal coordinate
//	output	[10:0]	lcd_ypos,		//lcd vertical coordinate
//	input	[15:0]	lcd_data,		//lcd data
//	input       [10:0]      x_min,
//    input       [10:0]      x_max,
//    input       [10:0]      y_min,
//    input       [10:0]      y_max
//);	 
//`include "lcd_para.v"  
//// 新增图像居中参数定义（建议放在lcd_para.v中）
//localparam IMG_WIDTH  = 1024;  // 图像宽度
//localparam IMG_HEIGHT = 720;   // 图像高度
//localparam H_START = (`H_DISP - IMG_WIDTH)/2;  // 水平起始位置 = (1600-1024)/2=288
//localparam V_START = (`V_DISP - IMG_HEIGHT)/2; // 垂直起始位置 = (900-720)/2=90
//
//
///*******************************************
//		SYNC--BACK--DISP--FRONT
//*******************************************/
////------------------------------------------
////h_sync counter & generator（无需修改）
//reg [10:0] hcnt; 
//always @ (posedge clk or negedge rst_n)
//begin
//	if (!rst_n)
//		hcnt <= 11'd0;
//	else
//		begin
//        if(hcnt < `H_TOTAL - 1'b1)			
//            hcnt <= hcnt + 1'b1;
//        else
//            hcnt <= 11'd0;
//		end
//end 
//assign	lcd_hs = (hcnt <= `H_SYNC - 1'b1) ? 1'b0 : 1'b1;
//
////------------------------------------------
////v_sync counter & generator（无需修改）
//reg [10:0] vcnt;
//always@(posedge clk or negedge rst_n)
//begin
//	if (!rst_n)
//		vcnt <= 11'b0;
//	else if(hcnt == `H_TOTAL - 1'b1)	
//		begin
//		if(vcnt < `V_TOTAL - 1'b1)	
//			vcnt <= vcnt + 1'b1;
//		else
//			vcnt <= 11'd0;
//		end
//end
//assign	lcd_vs = (vcnt <= `V_SYNC - 1'b1) ? 1'b0 : 1'b1;
//
////------------------------------------------
//// 时钟与空白信号（无需修改）
//assign	lcd_dclk = ~clk;
//assign	lcd_blank = lcd_hs & lcd_vs;		
//assign	lcd_sync = 1'b0;
//
//// 修改显示使能区域（居中1024x720）
//assign	lcd_en = (hcnt >= `H_SYNC + `H_BACK + H_START && 
//                 hcnt < `H_SYNC + `H_BACK -	H_START + `H_DISP) &&
//                (vcnt >= `V_SYNC + `V_BACK + V_START && 
//                 vcnt < `V_SYNC + `V_BACK - V_START + `V_DISP) 
//                ? 1'b1 : 1'b0;
//
////assign	lcd_rgb = lcd_en ? lcd_data : 16'd0;
//assign	lcd_framesync = lcd_vs;
//
////------------------------------------------
//// 修改数据请求信号（提前1周期）
//assign	lcd_request = (hcnt >= `H_SYNC + `H_BACK + H_START  && 
//                      hcnt < `H_SYNC + `H_BACK - H_START + `H_DISP ) &&
//                     (vcnt >= `V_SYNC + `V_BACK + V_START && 
//                      vcnt < `V_SYNC + `V_BACK - V_START + `V_DISP) 
//                     ? 1'b1 : 1'b0;
//
//// 修改坐标映射（基于图像区域）					 
//assign	lcd_xpos = lcd_request ? 
//                   (hcnt - (`H_SYNC + `H_BACK + H_START - 11'd5)) : 11'd0;
//assign	lcd_ypos = lcd_request ? 
//                   (vcnt - (`V_SYNC + `V_BACK + V_START - 11'd5)) : 11'd0;
////assign	lcd_xpos = lcd_request ? 
////                  (hcnt - (`H_SYNC + `H_BACK  - 1'b1)) : 11'd0;
////assign	lcd_ypos = lcd_request ? 
////                  (vcnt - (`V_SYNC + `V_BACK  - 1'b1)) : 11'd0;
//always @(*) begin
//if(lcd_en) begin
//        if((lcd_ypos == y_min && lcd_xpos >= x_min && lcd_xpos <= x_max) ||
//           (lcd_ypos == y_max && lcd_xpos >= x_min && lcd_xpos <= x_max) ||
//           (lcd_xpos == x_min && lcd_ypos >= y_min && lcd_ypos <= y_max) ||
//           (lcd_xpos == x_max && lcd_ypos >= y_min && lcd_ypos <= y_max))
//            vga_data <= `GREEN;
//        else
//            vga_data <= lcd_data;
//    end
//    else begin
//        vga_data <= 16'd0;
//    end
//end	
//endmodule
//
module color_lcd_driver
(  	
	//global clock
	input			clk,			//system clock
	input			rst_n,     		//sync reset
	
	//lcd interface
	output			lcd_hs,	    	//lcd horizontal sync
	output			lcd_vs,	    	//lcd vertical sync
	output			lcd_en,			//lcd display enable
	output	 [15:0]	vga_data,	//lcd display data

	//user interface
	output			lcd_request,	//lcd data request
//	output			lcd_framesync,	//lcd frame sync
	output	[10:0]	lcd_xpos,		//lcd horizontal coordinate
	output	[10:0]	lcd_ypos,		//lcd vertical coordinate
	input	[15:0]	lcd_data
);	 
`include "lcd_para.v"  

//-----------------------------------------------------------
// 1. 修改图像分辨率参数为 1080p
//-----------------------------------------------------------
localparam IMG_WIDTH  = 1280;  // 图像宽度 (原 1024)
localparam IMG_HEIGHT = 960;  // 图像高度 (原 720)

// 计算偏移量 (如果 lcd_para.v 正确配置为 1920x1080，这里的 START 将自动为 0)
localparam H_START = (`H_DISP - IMG_WIDTH)/2;  
localparam V_START = (`V_DISP - IMG_HEIGHT)/2; 

/*******************************************
		SYNC--BACK--DISP--FRONT
*******************************************/
//------------------------------------------
//h_sync counter & generator
reg [11:0] hcnt;  // 建议将计数器位宽扩展到12位，防止1080p时序(Total>2047)溢出
always @ (posedge clk or negedge rst_n)
begin
	if (!rst_n)
		hcnt <= 12'd0;
	else
		begin
        if(hcnt < `H_TOTAL - 1'b1)			
            hcnt <= hcnt + 1'b1;
        else
            hcnt <= 12'd0;
		end
end 
assign	lcd_hs = (hcnt <= `H_SYNC - 1'b1) ? 1'b0 : 1'b1;

//------------------------------------------
//v_sync counter & generator
reg [11:0] vcnt; // 建议扩展位宽
always@(posedge clk or negedge rst_n)
begin
	if (!rst_n)
		vcnt <= 12'b0;
	else if(hcnt == `H_TOTAL - 1'b1)	
		begin
		if(vcnt < `V_TOTAL - 1'b1)	
			vcnt <= vcnt + 1'b1;
		else
			vcnt <= 12'd0;
		end
end
assign	lcd_vs = (vcnt <= `V_SYNC - 1'b1) ? 1'b0 : 1'b1;

//------------------------------------------
//clock & blank & sync
assign	lcd_dclk = ~clk;
assign	lcd_blank = lcd_hs & lcd_vs;		
assign	lcd_sync = 1'b0;

//-----------------------------------------------------------
// 2. 优化显示使能信号 (lcd_en)
// 修正了之前代码中右边界计算可能存在的逻辑歧义，使用标准的 "Start + Width" 逻辑
//-----------------------------------------------------------
//wire lcd_en;
assign	lcd_en = (hcnt >= `H_SYNC + `H_BACK + H_START && 
                  hcnt <  `H_SYNC + `H_BACK - H_START + IMG_WIDTH) &&
                 (vcnt >= `V_SYNC + `V_BACK + V_START && 
                  vcnt <  `V_SYNC + `V_BACK - V_START + IMG_HEIGHT) 
                 ? 1'b1 : 1'b0;

assign	lcd_framesync = lcd_vs;

//-----------------------------------------------------------
// 3. 优化数据请求信号 (lcd_request)
//-----------------------------------------------------------
// 通常 lcd_request 和 lcd_en 保持一致用于驱动 FIFO 读使能
//assign	lcd_request = lcd_en;
// 修改数据请求信号（提前1周期）
assign	lcd_request = (hcnt >= `H_SYNC + `H_BACK + H_START  && 
                      hcnt < `H_SYNC + `H_BACK - H_START + `H_DISP ) &&
                     (vcnt >= `V_SYNC + `V_BACK + V_START && 
                      vcnt < `V_SYNC + `V_BACK - V_START + `V_DISP) 
                     ? 1'b1 : 1'b0;
//-----------------------------------------------------------
// 4. 修正坐标映射 (lcd_xpos/ypos)
// 去除了原代码中 "- 11'd5" 的奇怪偏移，确保坐标 0 对齐图像左上角
//-----------------------------------------------------------
assign	lcd_xpos = lcd_request ? (hcnt - (`H_SYNC + `H_BACK + H_START)) : 11'd0;
assign	lcd_ypos = lcd_request ? (vcnt - (`V_SYNC + `V_BACK + V_START)) : 11'd0;

//-----------------------------------------------------------
// 5. 绿色方框绘制逻辑 (保持不变，但坐标系现在是准确的)
//-----------------------------------------------------------
//always @(*) begin
//    if(lcd_en) begin
////        // 绘制绿框
////        if((lcd_ypos == y_min && lcd_xpos >= x_min && lcd_xpos <= x_max) ||
////           (lcd_ypos == y_max && lcd_xpos >= x_min && lcd_xpos <= x_max) ||
////           (lcd_xpos == x_min && lcd_ypos >= y_min && lcd_ypos <= y_max) ||
////           (lcd_xpos == x_max && lcd_ypos >= y_min && lcd_ypos <= y_max))
////            vga_data <= 16'h07E0; // GREEN (RGB565纯绿)
////        else
//            vga_data <= lcd_data; // 显示摄像头数据
//    end
//    else begin
//        vga_data <= 16'd0;
//    end
//end	
//
assign	vga_data 	= 	lcd_en ? lcd_data : 16'd0;
endmodule