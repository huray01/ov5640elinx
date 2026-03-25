`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 02-02-2026 14:13:23
// Design Name:
// Module Name: sii9134_top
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



module  sii9134_top #(
	parameter    CLK_FREQ   = 26'd50_000_000 // i2c_dri模块的驱动时钟频率(CLK_FREQ)
)
(
	input			sys_clk,
	input			sys_rst_n,
	input	[7:0]	red,
	input	[7:0]	green,
	input	[7:0]	blue,
	input			hsync,
	input			vsync,
	input			rgbvalid,

	output			hdmi_sda,
	output			hdmi_scl,
	output	[23:0]	hdmi_data,
	output			hdmi_hs,
	output			hdmi_vs,
	output			hdmi_de,
	output			hdmi_clk,
	output			hdmi_rst,
	output			cfg_done
);

//********************************************************************//
//****************** Parameter and Internal Signal *******************//
//********************************************************************//
//parameter define

localparam   BIT_CTRL   = 1'b0    		; // 字地址位控制参数(16b/8b)
localparam   I2C_FREQ   = 18'd100_000   ; // I2C的SCL时钟频率
//wire  define
wire            cfg_end     ;
wire            cfg_start   ;
wire    [23:0]  cfg_data    ;
wire            cfg_clk     ;

//********************************************************************//
//*************************** Instantiation **************************//
//********************************************************************//
//------------- i2c_ctrl_inst -------------
i2c_ctrl
#(
    .SYS_CLK_FREQ   (CLK_FREQ   ), //i2c_ctrl模块系统时钟频率
    .SCL_FREQ       (I2C_FREQ   )  //i2c的SCL时钟频率
)
i2c_ctrl_inst_2
(
    .sys_clk     (sys_clk       ),   //输入系统时钟,50MHz
    .sys_rst_n   (sys_rst_n     ),   //输入复位信号,低电平有效
    .wr_en       (1'b1          ),   //输入写使能信号
    .rd_en       (1'b0			),   //输入读使能信号
    .i2c_start   (cfg_start     ),   //输入i2c触发信号
    .addr_num    (BIT_CTRL      ),   //输入i2c字节地址字节数
    .device_addr (cfg_data[23:17]),  //i2c设备器件地址
    .byte_addr   (cfg_data[15: 8]),  //输入i2c字节地址
    .wr_data     (cfg_data[ 7: 0]),  //输入i2c设备数据

    .rd_data     (              ),   //输出i2c设备读取数据
    .i2c_end     (cfg_end       ),   //i2c一次读/写操作完成
    .i2c_clk     (cfg_clk       ),   //i2c驱动时钟
    .i2c_scl     (hdmi_scl      ),   //输出至i2c设备的串行时钟信号scl
    .i2c_sda     (hdmi_sda      )    //输出至i2c设备的串行数据信号sda
);

//------------- ov5640_cfg_inst -------------
sii9134_cfg  sii9134_cfg_inst(

    .sys_clk        (cfg_clk    ),   //系统时钟,由iic模块传入
    .sys_rst_n      (sys_rst_n  ),   //系统复位,低有效
    .cfg_end        (cfg_end    ),   //单个寄存器配置完成

    .cfg_start      (cfg_start  ),   //单个寄存器配置触发信号
    .cfg_data       (cfg_data   ),   //ID,REG_ADDR,REG_VAL
    .cfg_done       (cfg_done   )    //寄存器配置完成
);

//------------- ov5640_data_inst -------------
sii9134_data sii9134_data_inst(

    .clk			(sys_clk	),
	.rst_n			(sys_rst_n	),
	.hsync			(hsync		),
	.vsync			(vsync		),
	.rgb_valid		(rgbvalid	),
	.rgb_red		(red		),
	.rgb_green		(green		),
	.rgb_blue		(blue		),
	.hdmi_clk		(hdmi_clk	),
	.hdmi_de		(hdmi_de	),
	.hdmi_hs		(hdmi_hs	),
	.hdmi_vs		(hdmi_vs	),
	.hdmi_data		(hdmi_data	),
	.hdmi_rst		(hdmi_rst	)
);

endmodule

