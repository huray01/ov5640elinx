`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 04-13-2025 13:42:54
// Design Name:
// Module Name: lcd_driver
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


module lcd_driver
(  	
	//global clock
	input			clk,			//system clock
	input			sys_rst_n,     		//sync reset
	input           sys_init_done, 
	input          [8:0]      digit,
	//lcd interface
	output			lcd_dclk,   	//lcd pixel clock
	output			lcd_blank,		//lcd blank
	output			lcd_sync,		//lcd sync
	output			lcd_hs,	    	//lcd horizontal sync
	output			lcd_vs,	    	//lcd vertical sync
	output			lcd_en,			//lcd display enable
	output	[15:0]	lcd_rgb,		//lcd display data
    output	 reg  [15:0]   vga_data,
	//user interface
	output			lcd_request,	//lcd data request
	output			lcd_framesync,	//lcd frame sync
	output	[10:0]	lcd_xpos,		//lcd horizontal coordinate
	output	[10:0]	lcd_ypos,		//lcd vertical coordinate
	input	[15:0]	lcd_data,		//lcd data
	input   [15:0]  post_rgb,
    input           post_de	           
);	 
`include "lcd_para.v"  
// 新增图像居中参数定义（建议放在lcd_para.v中）
localparam IMG_WIDTH  = 1024;  // 图像宽度
localparam IMG_HEIGHT = 720;   // 图像高度
localparam H_START = (`H_DISP - IMG_WIDTH)/2;  // 水平起始位置 = (1600-1024)/2=288
localparam V_START = (`V_DISP - IMG_HEIGHT)/2; // 垂直起始位置 = (900-720)/2=90
wire  [15:0] lcd_rgb_o;
assign lcd_rgb_o = post_de ? post_rgb   : 16'd0;
wire   rst_n;
assign rst_n=sys_init_done&sys_rst_n;
//assign vga_data = post_de ?  lcd_rgb_o :  {16{1'bz}};
always @ (posedge clk or negedge rst_n)
begin
	if (!rst_n)
		vga_data <= 16'd0;
	else if(!post_de)
	vga_data<=16'd0;
	/*else if(((hcnt >= `H_SYNC + `H_BACK+11'd100)  && (hcnt < `H_SYNC + `H_BACK +11'd200)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
	begin
	rom_addr<=rom_addr1;
     case(digit[15:12])	
	 4'd0  :              vga_data<={16{rom_00_data}};
	 4'd1  :              vga_data<={16{rom_01_data}};
	 4'd2  :              vga_data<={16{rom_02_data}};
	 4'd3  :              vga_data<={16{rom_03_data}};
	 4'd4  :              vga_data<={16{rom_04_data}};
	 4'd5  :              vga_data<={16{rom_05_data}};
	 4'd6  :              vga_data<={16{rom_06_data}};
	 4'd7  :              vga_data<={16{rom_07_data}};
	 4'd8  :              vga_data<={16{rom_08_data}};
	 4'd9  :              vga_data<={16{rom_09_data}};
	  default :            vga_data<=16'hffff;
	 endcase
	 end
	 else if(((hcnt >= `H_SYNC + `H_BACK+11'd200 ) && (hcnt < `H_SYNC + `H_BACK +11'd300)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
	 begin	rom_addr<=rom_addr2;
     case(digit[11:8])	
	 4'd0  :              vga_data<={16{rom_00_data}};
	 4'd1  :              vga_data<={16{rom_01_data}};
	 4'd2  :              vga_data<={16{rom_02_data}};
	 4'd3  :              vga_data<={16{rom_03_data}};
	 4'd4  :              vga_data<={16{rom_04_data}};
	 4'd5  :              vga_data<={16{rom_05_data}};
	 4'd6  :              vga_data<={16{rom_06_data}};
	 4'd7  :              vga_data<={16{rom_07_data}};
	 4'd8  :              vga_data<={16{rom_08_data}};
	 4'd9  :              vga_data<={16{rom_09_data}};
	  default :            vga_data<=16'hffff;
	 endcase
	 end*/
	 else if(((hcnt >= `H_SYNC + `H_BACK+11'd300 ) && (hcnt < `H_SYNC + `H_BACK +11'd400)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
	 begin	rom_addr<=rom_addr3;
     case(digit[7:4])	
	 4'd0  :              vga_data<={16{rom_00_data}};
	 4'd1  :              vga_data<={16{rom_01_data}};
	 4'd2  :              vga_data<={16{rom_02_data}};
	 4'd3  :              vga_data<={16{rom_03_data}};
	 4'd4  :              vga_data<={16{rom_04_data}};
	 4'd5  :              vga_data<={16{rom_05_data}};
	 4'd6  :              vga_data<={16{rom_06_data}};
	 4'd7  :              vga_data<={16{rom_07_data}};
	 4'd8  :              vga_data<={16{rom_08_data}};
	 4'd9  :              vga_data<={16{rom_09_data}};
	  default :            vga_data<=16'hffff;
	 endcase
	 end
	 else if(((hcnt >= `H_SYNC + `H_BACK +11'd400) && (hcnt < `H_SYNC + `H_BACK +11'd500)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
	 begin	rom_addr<=rom_addr4;
     case(digit[3:0])	
	 4'd0  :              vga_data<={16{rom_00_data}};
	 4'd1  :              vga_data<={16{rom_01_data}};
	 4'd2  :              vga_data<={16{rom_02_data}};
	 4'd3  :              vga_data<={16{rom_03_data}};
	 4'd4  :              vga_data<={16{rom_04_data}};
	 4'd5  :              vga_data<={16{rom_05_data}};
	 4'd6  :              vga_data<={16{rom_06_data}};
	 4'd7  :              vga_data<={16{rom_07_data}};
	 4'd8  :              vga_data<={16{rom_08_data}};
	 4'd9  :              vga_data<={16{rom_09_data}};
	  default :            vga_data<=16'hffff;
	 endcase
	 end
//	 	 else if(((hcnt >= `H_SYNC + `H_BACK +11'd500) && (hcnt < `H_SYNC + `H_BACK +11'd600)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
//     case(digit[7:4])	
//	 4'd0  :              vga_data<={16{rom_00_data}};
//	 4'd1  :              vga_data<={16{rom_01_data}};
//	 4'd2  :              vga_data<={16{rom_02_data}};
//	 4'd3  :              vga_data<={16{rom_03_data}};
//	 4'd4  :              vga_data<={16{rom_04_data}};
//	 4'd5  :              vga_data<={16{rom_05_data}};
//	 4'd6  :              vga_data<={16{rom_06_data}};
//	 4'd7  :              vga_data<={16{rom_07_data}};
//	 4'd8  :              vga_data<={16{rom_08_data}};
//	 4'd9  :              vga_data<={16{rom_09_data}};
//	  default :            vga_data<=16'hffff;
//	 endcase
//	 	 else if(((hcnt >= `H_SYNC + `H_BACK +11'd600) && (hcnt < `H_SYNC + `H_BACK +11'd700)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
//     case(digit[3:0])	
//	 4'd0  :              vga_data<={16{rom_00_data}};
//	 4'd1  :              vga_data<={16{rom_01_data}};
//	 4'd2  :              vga_data<={16{rom_02_data}};
//	 4'd3  :              vga_data<={16{rom_03_data}};
//	 4'd4  :              vga_data<={16{rom_04_data}};
//	 4'd5  :              vga_data<={16{rom_05_data}};
//	 4'd6  :              vga_data<={16{rom_06_data}};
//	 4'd7  :              vga_data<={16{rom_07_data}};
//	 4'd8  :              vga_data<={16{rom_08_data}};
//	 4'd9  :              vga_data<={16{rom_09_data}};
//	  default :            vga_data<=16'hffff;
//	 endcase
	 else vga_data<=lcd_rgb_o;
	 end

// 地址计数器逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rom_addr1 <= 14'd0;
		else if(rom_addr1==14'd9999)
		rom_addr1<=14'd0;  
    else if(((hcnt >= `H_SYNC + `H_BACK+11'd100)  && (hcnt < `H_SYNC + `H_BACK +11'd200)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
        // 达到127时归零，否则递增
        rom_addr1 <=  rom_addr1 + 14'd1;
end
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rom_addr2 <= 14'd0;
		else if(rom_addr2==14'd9999)
		rom_addr2<=14'd0;  
    else if(((hcnt >= `H_SYNC + `H_BACK+11'd200 ) && (hcnt < `H_SYNC + `H_BACK +11'd300)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)) )
        // 达到127时归零，否则递增
        rom_addr2 <=  rom_addr2 + 14'd1;
end
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rom_addr3 <= 14'd0;
		else if(rom_addr3==14'd9999)
		rom_addr3<=14'd0;  
    else if(((hcnt >= `H_SYNC + `H_BACK+11'd300 ) && (hcnt < `H_SYNC + `H_BACK +11'd400)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)))
        // 达到127时归零，否则递增
        rom_addr3<=  rom_addr3 + 14'd1;
end
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rom_addr4 <= 14'd0;
		else if(rom_addr4==14'd9999)
		rom_addr4<=14'd0;  
    else if(((hcnt >= `H_SYNC + `H_BACK +11'd400) && (hcnt < `H_SYNC + `H_BACK +11'd500)) &&((vcnt >= `V_SYNC + `V_BACK+11'd100)  && (vcnt < `V_SYNC + `V_BACK +11'd200)))
        // 达到127时归零，否则递增
        rom_addr4<=  rom_addr4 + 14'd1;
end
reg[13:0] rom_addr1;
reg[13:0] rom_addr2;
reg[13:0] rom_addr3;
reg[13:0] rom_addr4;
reg[13:0] rom_addr;
wire rom_00_data;
wire rom_01_data;
wire rom_02_data;
wire rom_03_data;
wire rom_04_data;
wire rom_05_data;
wire rom_06_data;
wire rom_07_data;
wire rom_08_data;
wire rom_09_data;
// ROM实例化列表
rom_01 u_rom01 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_01_data)
);

rom_02 u_rom02 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_02_data)
);

rom_03 u_rom03 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_03_data)
);

rom_04 u_rom04 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_04_data)
);

rom_05 u_rom05 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_05_data)
);

rom_06 u_rom06 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_06_data)
);

rom_07 u_rom07 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_07_data)
);

rom_08 u_rom08 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_08_data)
);

rom_09 u_rom09 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_09_data)
);

rom_00 u_rom00 (  
    .clock(clk),
    .address(rom_addr),
    .q(rom_00_data)
);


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
