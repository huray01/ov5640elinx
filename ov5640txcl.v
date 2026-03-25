`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-24-2025 17:32:25
// Design Name:
// Module Name: ov5640txcl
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



module ov5640txcl
(
	//global clock 50MHz
	input			CLOCK,	
	input			sys_rst_n,			//global reset输入复位信号,低电平有效
	
	//sdram control
	output			S_CLK,		//sdram clock
	output			S_CKE,		//sdram clock enable
	output			S_NCS,		//sdram chip select
	output			S_NWE,		//sdram write enable
	output			S_NCAS,	//sdram column address strobe
	output			S_NRAS,	//sdram row address strobe
	output	[1:0]	S_BA,		//sdram bank address
	output	[12:0]	S_A,		//sdram address
	inout	[15:0]	S_DB,		//sdram data
	
//	//VGA port			
//	output	wire		VGA_HSYNC,			//horizontal sync 
//	output	wire 		VGA_VSYNC,			//vertical sync
//	output	wire [15:0]	VGAD,		//VGA data
	//HDMI
	output	wire	[23:0]	hdmi_9134_data,
	output	wire			hdmi_9134_clk,
	output	wire			hdmi_9134_de,
	output	wire			hdmi_9134_hs,
	output	wire			hdmi_9134_vs,
    output	wire			hdmi_9134_rst_n,
	output	wire			hdmi_9134_scl,
	inout	wire			hdmi_9134_sda,
	//cmos interface
	output			CMOS_SCLK,		//cmos i2c clock
	inout			CMOS_SDAT,		//cmos i2c data
	input			CMOS_VSYNC,		//cmos vsync
	input			CMOS_HREF,		//cmos hsync refrence
	input			CMOS_PCLK,		//cmos pxiel clock
	output			CMOS_XCLK,		//cmos externl clock
	input	[7:0]	CMOS_DB,		//cmos data
	output			cmos_rst_n,		//cmos reset
	output			cmos_pwdn,		//cmos pwer down
    input           KEY1,     //KEY1 input
    input     [1:0] key,  
    input           uart_rxd, 
    output          uart_txd 
);

//parameter definitions
parameter   H_PIXEL = 1280;
parameter   V_PIXEL = 960;

// Clock and reset signals
wire    clk_camera;
wire	clk_vga;		//vga clock
wire	clk_125m;		//sdram ctrl clock
wire	clk_125m_shift;	//sdram clock output
wire rst_n;
assign  rst_n = (sys_rst_n & locked1 & locked2);
reg [1:0] cam_rst_sync;
always @(posedge clk_camera or negedge sys_rst_n) begin
    if(!sys_rst_n)
        cam_rst_sync <= 2'b00;
    else
        cam_rst_sync <= {cam_rst_sync[0], 1'b1};
end

wire rst_n_cam = cam_rst_sync[1];
// Debounced key signals
wire [1:0] key_debounced;
debounce debounce_key0 (
    .clk(CLOCK),
    .reset_n(sys_rst_n),
    .button_in(key[0]),
    .button_out(key_debounced[0])
);
debounce debounce_key1 (
    .clk(CLOCK),
    .reset_n(sys_rst_n),
    .button_in(key[1]),
    .button_out(key_debounced[1])
);
// Clock generation
clk_gen clk_gen_inst
(
    .areset (~sys_rst_n),
    .inclk0 (CLOCK),
    .c0     (clk_125m),
    .c1     (clk_125m_shift),
    .c2     (clk_camera), //25MHz
    .locked (locked1)
);

clk_vga clk_vga_inst
(
    .areset (~sys_rst_n),
    .inclk0 (CLOCK),
    .c0     (clk_vga), //108MHz//改成75
    .locked (locked2)
);

wire initial_en; 
 
// Power on delay
power_on_delay power_on_delay_inst(
	.clk_50M         (clk_camera),
	.reset_n         (rst_n),	
	.camera_rstn     (cmos_rst_n),
	.camera_pwnd     (cmos_pwdn),
	.initial_en      (initial_en)		
);

wire Config_Done;
// Camera initialization
//reg_config reg_config_inst(
//	.clk_25M         (clk_camera),
//	.camera_rstn     (cmos_rst_n),
//	.initial_en      (initial_en),		
//	.i2c_sclk        (CMOS_SCLK),
//	.i2c_sdat        (CMOS_SDAT),
//	.reg_conf_done   (Config_Done),
//	.strobe_flash    (),
//	.reg_index       (),
//	//.clock_20k       (),
//	.key1            (KEY1)
//);
 reg_config reg_config_inst(
    .clk_25M       (clk_camera),
    .rst_n         (rst_n_cam),   // 新增
    .camera_rstn   (cmos_rst_n),
    .initial_en    (initial_en),
    .i2c_sclk      (CMOS_SCLK),
    .i2c_sdat      (CMOS_SDAT),
    .reg_conf_done (Config_Done),
    .strobe_flash  (),
    .reg_index     (),
    .key1          (KEY1)
);
// CMOS capture
wire    [15:0]  wr_data;
//CMOS_Capture u_CMOS_Capture
//(
//	.iCLK			(clk_camera),
//	.iRST_N			(sys_rst_n),
//	.Init_Done		(Config_Done & sdram_init_done),
//	.CMOS_RST_N		(),
//	.CMOS_PWDN		(),
//	.CMOS_XCLK		(CMOS_XCLK),
//	.CMOS_PCLK		(CMOS_PCLK),
//	.CMOS_iDATA		(CMOS_DB),
//	.CMOS_VSYNC		(CMOS_VSYNC),
//	.CMOS_HREF		(CMOS_HREF),
//	.CMOS_oCLK		(sys_we),
//	.CMOS_oDATA		(wr_data),
//	.CMOS_VALID		(),
//	.CMOS_FPS_DATA	()
//);
CMOS_Capture u_CMOS_Capture
(
	.iCLK			(clk_camera),          // 原来是 clk_camera
	.iRST_N			(rst_n_cmos),         // 原来是 sys_rst_n
	.Init_Done		(init_done_cmos),     // 原来是 Config_Done & sdram_init_done
	.CMOS_RST_N		(),
	.CMOS_PWDN		(),
	.CMOS_XCLK		(CMOS_XCLK),
	.CMOS_PCLK		(CMOS_PCLK),
	.CMOS_iDATA		(CMOS_DB),
	.CMOS_VSYNC		(CMOS_VSYNC),
	.CMOS_HREF		(CMOS_HREF),
	.CMOS_oCLK		(sys_we),
	.CMOS_oDATA		(wr_data),
	.CMOS_VALID		(),
	.CMOS_FPS_DATA	()
);
//////////////////////////////////////////////////////////
// ========================
// CMOS_PCLK 域同步信号
// ========================
reg [1:0] rst_cmos_sync;
reg [1:0] cfg_done_sync;
reg [1:0] sdram_init_sync;

always @(posedge CMOS_PCLK or negedge rst_n) begin
    if(!rst_n) begin
        rst_cmos_sync   <= 2'b00;
        cfg_done_sync   <= 2'b00;
        sdram_init_sync <= 2'b00;
    end else begin
        // 复位：异步拉低，同步释放
        rst_cmos_sync   <= {rst_cmos_sync[0], 1'b1};
        // 控制信号同步到 CMOS_PCLK 域
        cfg_done_sync   <= {cfg_done_sync[0], Config_Done};
        sdram_init_sync <= {sdram_init_sync[0], sdram_init_done};
    end
end

wire rst_n_cmos         = rst_cmos_sync[1];
wire config_done_cmos   = cfg_done_sync[1];
wire sdram_init_cmos    = sdram_init_sync[1];
wire init_done_cmos     = config_done_cmos & sdram_init_cmos;
/////////////////////////////////////////////////////////////////
wire lcd_de;

	wire		VGA_HSYNC;			//horizontal sync 
    wire 		VGA_VSYNC;			//vertical sync
	wire [15:0]	VGAD;		//VGA data
// Color detection display
color_lcd_driver u_color_lcd_driver
(
    .clk			(clk_vga),
    .rst_n			(rst_n),
//    .x_min		    (x_min),
//    .x_max		    (x_max),
//    .y_max		    (y_max),
//    .y_min			(y_min),
    .lcd_en         (lcd_de),
    .lcd_vs			(VGA_VSYNC),
    .lcd_hs			(VGA_HSYNC),
    .vga_data		({VGAD[4:0],VGAD[10:5],VGAD[15:11]}),//{VGAD[4:0],VGAD[10:5],VGAD[15:11]}
    .lcd_request	(sys_rd),
    .lcd_data		(sys_data_out),
    .lcd_xpos		(lcd_xpos),
    .lcd_ypos		(lcd_ypos)
);

// 增加清零逻辑：当 lcd_de 为低电平（即一行扫描结束进入消隐区时），清空 FIFO

wire [15:0]vgad1;
vga_fifo vga_fifo (
	.clock(clk_vga),
	.data({VGAD[4:0],VGAD[10:5],VGAD[15:11]}),//更改深度可以避免错位
	.rdreq(rd_en),//图像平移的读请求为rd_en,
	.wrreq(lcd_de),
	.empty(rdempty),
	.sclr(~lcd_de),
	.q(vgad1)
	);


//-----图像处理基础------
wire pe_frame_vsync;
wire pe_frame_href;
wire pe_frame_clken;
wire [7:0] img_y;
wire [7:0]img_cb;
wire [7:0]img_cr;
//RGB转YCbCr模块
rgb2ycbcr_1 u_rgb2ycbcr(
    //module clock
    .clk             (clk_vga    ),            // 时钟信号
    .rst_n           (rst_n  ),            // 复位信号（低有效）
    //图像处理前的数据接口
    .pre_frame_vsync (VGA_VSYNC),    // vsync信号
    .pre_frame_href  (VGA_HSYNC ),    // href信号
    .pre_frame_de    (lcd_de   ),    // data enable信号
    .img_red         (VGAD[15:11] ),
    .img_green       (VGAD[10:5 ] ),
    .img_blue        (VGAD[ 4:0 ] ),
    //图像处理后的数据接口
    .post_frame_vsync(pe_frame_vsync),     // vsync信号
    .post_frame_href (pe_frame_href ),     // href信号
    .post_frame_de   (pe_frame_clken),     // data enable信号
    .img_y           (img_y),              //灰度数据
    .img_cb          (img_cb),
    .img_cr          (img_cr)
);

//rgb2gray
wire				o_gray_hsyn;	
wire				o_gray_vsyn;	
wire	[23:0]		o_gray_data;	
wire				o_gray_de;
rgb2gray u_rgb2gray
(
	.i_clk			(clk_vga			),	
	.i_rst_n        (rst_n		),
	.i_hsyn			(VGA_HSYNC			),		
	.i_vsyn			(VGA_VSYNC			),		
	.i_r			({VGAD[15:11],3'd0}			),
	.i_g			({VGAD[10:5],2'd0}			),
	.i_b			({VGAD[4:0],3'd0}			),	
	.i_de			(lcd_de			),		
	.o_gray_hsyn	(o_gray_hsyn	),	
	.o_gray_vsyn	(o_gray_vsyn	),	
	.o_gray_data	(o_gray_data	),	
	.o_gray_de		(o_gray_de	    )
);
//图像平移
	wire	[10:0]	lcd_xpos;
	wire	[10:0]	lcd_ypos;
wire				o_hs;
wire				o_vs;
wire				o_en;	
wire[7:0]			o_r;
wire  [7:0]			o_g;
wire  [7:0]			o_b;
wire rdempty;
image_translate u_image_translate
(
    . i_clk (clk_vga),       // 像素时钟 (Pixel Clock)
    . i_rst_n (rst_n),

    // 显示器时序输入
    . i_hsyn (VGA_HSYNC),
    . i_vsyn (VGA_VSYNC),
    . i_en_pos(lcd_de),    // 输入的有效显示区域使能
    . i_x_pos(lcd_xpos),     // 全局X坐标
    . i_y_pos(lcd_ypos),     // 全局Y坐标
	
    // ---------------- 新增：与前级 FIFO 的接口 ----------------
    . i_fifo_rdata({vgad1[4:0],3'd0,vgad1[10:5],2'd0,vgad1[15:11],3'd0}),// 包含 {R, G, B} 各8位
    . i_fifo_empty(rdempty),
    . o_fifo_rd_en(rd_en),// 读使能信号，去 FIFO pop 数据

    // ---------------- 视频输出 ----------------
    . o_hs(o_hs),
    . o_vs(o_vs),
    . o_en(o_en),	
    . o_r(o_r),
    . o_g(o_g),
    . o_b(o_b)	
);

//双线性插值缩放
wire				o_hs_2;
wire				o_vs_2;
wire				o_en_2;	
wire[4:0]			o_r_2;
wire  [5:0]			o_g_2;
wire  [4:0]			o_b_2;


Video_processing_top#(
    .HDMI_DATA_WIDTH   (16)    ,
    .HDMI_RGB_R_WIDTH  (5)     ,
    .HDMI_RGB_G_WIDTH  (6)     ,
    .HDMI_RGB_B_WIDTH  (5)     ,
    .HDMI_H_PIXEL      (1280)  ,
    .HDMI_V_PIXEL      (960)  
)
 u_Video_processing_top(
    .sys_rst_n       (rst_n),
    
    .hdmi_pix_clk    (clk_vga),
    .hdmi_vs         (VGA_VSYNC),
    .hdmi_hs         (VGA_HSYNC),
    .hdmi_de         (lcd_de),
    .hdmi_data       ({VGAD[4:0],VGAD[10:5],VGAD[15:11]}),
    
    .hdmi_frame_vs   (o_vs_2),
    .hdmi_frame_hs   (o_hs_2),
    .hdmi_frame_valid(o_en_2),
    .hdmi_frame_data({o_r_2,o_g_2,o_b_2}) 
);
///需要相应模块，把注释去掉即可
//localparam DISP_W = 1280;
//localparam DISP_H = 960;
//localparam IMG_W  = 640;
//localparam IMG_H  = 480;
//
//localparam X_OFFSET = (DISP_W - IMG_W)/2;  // 320
//localparam Y_OFFSET = (DISP_H - IMG_H)/2;  // 240
//
//wire in_win;
//assign in_win = lcd_de &&
//                (lcd_xpos >= X_OFFSET) && (lcd_xpos < X_OFFSET + IMG_W) &&
//                (lcd_ypos >= Y_OFFSET) && (lcd_ypos < Y_OFFSET + IMG_H);
//
//// 最终输出时序建议使用全屏时序
//assign hdmi_hs = VGA_HSYNC;
//assign hdmi_vs = VGA_VSYNC;
//assign hdmi_de = lcd_de;
//
//// 在窗口内显示缩放图，窗口外显示黑色
//assign hdmi_r = in_win ? {o_b_2,3'b0} : 8'd0;
//assign hdmi_g = in_win ? {o_g_2,2'b0} : 8'd0;
//assign hdmi_b = in_win ? {o_r_2,3'b0} : 8'd0;
//////////////////////////////////////////////////////////////////

////图像旋转
wire        ov_hs, ov_vs, ov_de, ov_valid;
wire [7:0]  ov_r, ov_g, ov_b;
wire [1:0]  rot_mode;
assign rot_mode = 2'b10; // 按键切换旋转角
image_rotating #(
    .DISP_W(1280), .DISP_H(960),
    .IMG_W(120), .IMG_H(160),
    .CANVAS_W(160), .CANVAS_H(160)
) u_rom_rotate_overlay (
    .i_clk      (clk_vga),
    .i_rst_n    (rst_n),
    .i_rot_mode (rot_mode),
    .i_hs       (VGA_HSYNC),
    .i_vs       (VGA_VSYNC),
    .i_de       (lcd_de),
    .i_x        (lcd_xpos),
    .i_y        (lcd_ypos),
    .o_hs       (ov_hs),
    .o_vs       (ov_vs),
    .o_de       (ov_de),
    .o_ov_valid (ov_valid),
    .o_r        (ov_r),
    .o_g        (ov_g),
    .o_b        (ov_b)
);
wire ov_transparent = (ov_r == 8'h00) && (ov_g == 8'h00) && (ov_b == 8'h00);

// 背景：先用原始VGAD（你也可换成o_r_2/o_gray_data）
wire [7:0] bg_r = {VGAD[15:11],3'd0};
wire [7:0] bg_g = {VGAD[10:5 ],2'd0};
wire [7:0] bg_b = {VGAD[4:0  ],3'd0};

//assign hdmi_hs = ov_hs;
//assign hdmi_vs = ov_vs;
//assign hdmi_de = ov_de;
//
//assign hdmi_r  = (ov_valid && !ov_transparent) ? ov_r : bg_r;
//assign hdmi_g  = (ov_valid && !ov_transparent) ? ov_g : bg_g;
//assign hdmi_b  = (ov_valid && !ov_transparent) ? ov_b : bg_b;

//图像镜像、、、、、、、、、、、、、、、、、、、、、、、

/////////////////////////////////////////////////////////////////////////////
// ============================================================
// 1) 顶层内部新增信号（放在 ov5640txcl 的 wire/reg 定义区）
// ============================================================
wire        ovm_hs, ovm_vs, ovm_de, ovm_valid;
wire [7:0]  ovm_r, ovm_g, ovm_b;
wire [1:0]  mirror_mode_rom;

// 与你旋转模块风格一致：固定模式，可后续改按键/UART
// 00:水平镜像 01:垂直镜像 10:双镜像 11:原图
assign mirror_mode_rom = 2'b10;   // 示例：垂直镜像


// ============================================================
// 2) 例化 ROM 图片镜像叠加模块（与 image_rotating 用法一致）
// ============================================================
image_mirroring_rom #(
    .DISP_W   (1280),
    .DISP_H   (960),
    .IMG_W    (120),
    .IMG_H    (160),
    .CANVAS_W (160),
    .CANVAS_H (160),
    .BEGIN_X  ((1280-160)/2),   // 560
    .BEGIN_Y  ((960-160)/2)     // 400
) u_rom_mirror_overlay (
    .i_clk         (clk_vga),
    .i_rst_n       (rst_n),
    .i_mirror_mode (mirror_mode_rom),
    .i_hs          (VGA_HSYNC),
    .i_vs          (VGA_VSYNC),
    .i_de          (lcd_de),
    .i_x           (lcd_xpos),
    .i_y           (lcd_ypos),

    .o_hs          (ovm_hs),
    .o_vs          (ovm_vs),
    .o_de          (ovm_de),
    .o_ov_valid    (ovm_valid),
    .o_r           (ovm_r),
    .o_g           (ovm_g),
    .o_b           (ovm_b)
);


// ============================================================
// 3) 与“前面的图像旋转类似”的叠加方式：
//    overlay有效且非黑色时显示overlay，否则显示原视频背景
// ============================================================
wire ovm_transparent;
assign ovm_transparent = (ovm_r == 8'h00) && (ovm_g == 8'h00) && (ovm_b == 8'h00);

//// 背景视频（沿用你当前工程）
//wire [7:0] bg_r = {VGAD[15:11],3'd0};
//wire [7:0] bg_g = {VGAD[10:5 ],2'd0};
//wire [7:0] bg_b = {VGAD[4:0  ],3'd0};

//// HDMI时序用overlay输出（与旋转模块一致的接法）
//assign hdmi_hs = ovm_hs;
//assign hdmi_vs = ovm_vs;
//assign hdmi_de = ovm_de;
//
//// 像素合成
//assign hdmi_r  = (ovm_valid && !ovm_transparent) ? ovm_r : bg_r;
//assign hdmi_g  = (ovm_valid && !ovm_transparent) ? ovm_g : bg_g;
//assign hdmi_b  = (ovm_valid && !ovm_transparent) ? ovm_b : bg_b;
////////////////////////////////////////////////////////////////////////////////

//////图像缩放//////////////////////////////////////////////////////////////////////////////////
//////图像缩放（居中）////////////////////////////////////////////////////////
wire        ovs_hs, ovs_vs, ovs_de, ovs_valid;
wire [7:0]  ovs_r, ovs_g, ovs_b;

// 缩放模式：000:1x 001:2x 010:4x 011:1/2 100:1/4 101:1/8
wire [2:0]  i_scale_mode;
assign i_scale_mode = 3'b010; // 例：4x，可改按键/UART控制

// 根据缩放模式计算显示尺寸（用于居中）
localparam [10:0] SRC_W_C = 11'd120;
localparam [10:0] SRC_H_C = 11'd160;
localparam [10:0] DISP_W_C = 11'd1280;
localparam [10:0] DISP_H_C = 11'd960;

reg [10:0] disp_img_w, disp_img_h;
always @(*) begin
    case (i_scale_mode)
        3'b001: begin disp_img_w = (SRC_W_C << 1); disp_img_h = (SRC_H_C << 1); end // 2x
        3'b010: begin disp_img_w = (SRC_W_C << 2); disp_img_h = (SRC_H_C << 2); end // 4x
        3'b011: begin disp_img_w = (SRC_W_C >> 1); disp_img_h = (SRC_H_C >> 1); end // 1/2
        3'b100: begin disp_img_w = (SRC_W_C >> 2); disp_img_h = (SRC_H_C >> 2); end // 1/4
        3'b101: begin disp_img_w = (SRC_W_C >> 3); disp_img_h = (SRC_H_C >> 3); end // 1/8
        default:begin disp_img_w = SRC_W_C;        disp_img_h = SRC_H_C;        end // 1x
    endcase
end

wire [10:0] ov_begin_x = (DISP_W_C - disp_img_w) >> 1;
wire [10:0] ov_begin_y = (DISP_H_C - disp_img_h) >> 1;

image_scale_overlay_rom #(
    .DISP_W (1280),
    .DISP_H (960),
    .SRC_W  (120),
    .SRC_H  (160)
) u_image_scale_overlay_rom (
    .i_clk        (clk_vga),
    .i_rst_n      (rst_n),
    .i_scale_mode (i_scale_mode),
    .i_begin_x    (ov_begin_x),
    .i_begin_y    (ov_begin_y),
    .i_hs         (VGA_HSYNC),
    .i_vs         (VGA_VSYNC),
    .i_de         (lcd_de),
    .i_x          (lcd_xpos),
    .i_y          (lcd_ypos),

    .o_hs         (ovs_hs),
    .o_vs         (ovs_vs),
    .o_de         (ovs_de),
    .o_ov_valid   (ovs_valid),
    .o_r          (ovs_r),
    .o_g          (ovs_g),
    .o_b          (ovs_b)
);

wire ovs_transparent;
assign ovs_transparent = (ovs_r == 8'h00) && (ovs_g == 8'h00) && (ovs_b == 8'h00);

//// HDMI时序与像素合成
//assign hdmi_hs = ovs_hs;
//assign hdmi_vs = ovs_vs;
//assign hdmi_de = ovs_de;
//
//assign hdmi_r  = (ovs_valid && !ovs_transparent) ? ovs_r : bg_r;
//assign hdmi_g  = (ovs_valid && !ovs_transparent) ? ovs_g : bg_g;
//assign hdmi_b  = (ovs_valid && !ovs_transparent) ? ovs_b : bg_b;
///////////////////////////////////////////////////////////////////////////////

//图像裁剪/////////////////////
wire        crop_hs, crop_vs, crop_de;
wire [7:0]  crop_r, crop_g, crop_b;

// 示例：在1280x960中间裁 640x480改值可任意裁剪
image_crop_stream #(
    .DISP_W(1280),
    .DISP_H(960),
    .CROP_X(320),
    .CROP_Y(240),
    .CROP_W(640),
    .CROP_H(480),
    .OUTSIDE_BYPASS(1'b0) // 0=窗外黑色，1=窗外原图
) u_image_crop_stream (
    .i_clk (clk_vga),
    .i_rst_n(rst_n),

    .i_hs  (VGA_HSYNC),
    .i_vs  (VGA_VSYNC),
    .i_de  (lcd_de),
    .i_x   (lcd_xpos),
    .i_y   (lcd_ypos),

    .i_r   (bg_r),
    .i_g   (bg_g),
    .i_b   (bg_b),

    .o_hs  (crop_hs),
    .o_vs  (crop_vs),
    .o_de  (crop_de),
    .o_r   (crop_r),
    .o_g   (crop_g),
    .o_b   (crop_b)
);
//assign hdmi_hs = crop_hs;
//assign hdmi_vs = crop_vs;
//assign hdmi_de = crop_de;
//assign hdmi_r  = crop_r;
//assign hdmi_g  = crop_g;
//assign hdmi_b  = crop_b;
///////////////////////////////////////////////

//图像对数log变换///////////////////////////////
wire        log_hs, log_vs, log_de;
wire [7:0]  log_r, log_g, log_b;

image_gamma_stream u_image_gamma_stream
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn			(VGA_HSYNC				),
	.i_vsyn			(VGA_VSYNC				),
	.i_en			(lcd_de				),
	.i_r			(bg_r				),
	.i_g			(bg_g				),
	.i_b			(bg_b				),		
	.o_hs			(log_hs		),
	.o_vs			(log_vs		),
	.o_en			(log_de			),	
	.o_r			(log_r	),
	.o_g			(log_g	),
	.o_b			(log_b	)	
);
//assign hdmi_hs = log_hs;
//assign hdmi_vs = log_vs;
//assign hdmi_de = log_de;
//assign hdmi_r  = log_r;
//assign hdmi_g  = log_g;
//assign hdmi_b  = log_b;
////////////////////////////////////////////

//gamma变换//////////////////////////////////////////////////
wire        gamma_hs, gamma_vs, gamma_de;
wire [7:0]  gamma_r, gamma_g, gamma_b;

image_log_stream u_image_log_stream
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn			(VGA_HSYNC				),
	.i_vsyn			(VGA_VSYNC				),
	.i_en			(lcd_de				),
	.i_r			(bg_r				),
	.i_g			(bg_g				),
	.i_b			(bg_b				),		
	.o_hs			(gamma_hs		),
	.o_vs			(gamma_vs		),
	.o_en			(gamma_de			),	
	.o_r			(gamma_r	),
	.o_g			(gamma_g	),
	.o_b			(gamma_b	)	
);
//assign hdmi_hs = gamma_hs;
//assign hdmi_vs = gamma_vs;
//assign hdmi_de = gamma_de;
//assign hdmi_r  = gamma_r;
//assign hdmi_g  = gamma_g;
//assign hdmi_b  = gamma_g;
//////////////////////////////////////////////////////////////

//图像中心差分变换//////////////////////////////////////////////
wire        middiff_hs, middiff_vs, middiff_de;
wire [7:0]  middiff_r, middiff_g, middiff_b;

image_middiff_stream u_image_middiff_stream
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn			(o_gray_hsyn				),
	.i_vsyn			(o_gray_vsyn				),
	.i_en			(o_gray_de				),
	.i_r			(o_gray_data[23:16]				),
	.i_g			(o_gray_data[15:8]				),
	.i_b			(o_gray_data[7:0]				),		
	.o_hs			(middiff_hs		),
	.o_vs			(middiff_vs		),
	.o_en			(middiff_de			),	
	.o_r			(middiff_r	),
	.o_g			(middiff_g	),
	.o_b			(middiff_b	)	
);
//assign hdmi_hs = middiff_hs;
//assign hdmi_vs = middiff_vs;
//assign hdmi_de = middiff_de;
//assign hdmi_r  = middiff_r;
//assign hdmi_g  = middiff_g;
//assign hdmi_b  = middiff_b;

////////////////////////////////////////////////////////////

////直方图均衡化///////////////////////////////////////////////////

//wire        he_hs, he_vs, he_de;
//wire [7:0]  he_r, he_g, he_b;
//
//image_equal_stream #(
//    .H_ACTIVE(1280),
//    .V_ACTIVE(960)
//) u_image_equal_stream (
//    .i_clk   (clk_vga),
//    .i_rst_n (rst_n),
//
//    .i_hsyn  (VGA_HSYNC),
//    .i_vsyn  (VGA_VSYNC),
//    .i_en    (lcd_de),
//    .i_r     (bg_r),
//    .i_g     (bg_g),
//    .i_b     (bg_b),
//
//    .o_hs    (he_hs),
//    .o_vs    (he_vs),
//    .o_en    (he_de),
//    .o_r     (he_r),
//    .o_g     (he_g),
//    .o_b     (he_b)
//);
//
//// 先固定用均衡化结果输出
//assign hdmi_hs = he_hs;
//assign hdmi_vs = he_vs;
//assign hdmi_de = he_de;
//assign hdmi_r  = he_r;
//assign hdmi_g  = he_g;
//assign hdmi_b  = he_b;

////////////////////////////////////////////////////////////////

//均值滤波//////////////////////////////////////////////////////
wire        aver_hs, aver_vs, aver_de;
wire [7:0]  aver_r, aver_g, aver_b;

 image_average_filtering u_image_average_filtering
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n),
	.i_hsyn		    (VGA_HSYNC				),
	.i_vsyn		    (VGA_VSYNC				),
	.i_en		    (lcd_de				),
	.i_r		    (bg_r),
	.i_g		    (bg_g),
	.i_b		    (bg_b),		
	.o_hs		    (aver_hs		),
	.o_vs		    (aver_vs		),
	.o_en		    (aver_de			),	
	.o_r		    (aver_r	),
	.o_g		    (aver_g	),
	.o_b		    (aver_b	)	
);
//assign hdmi_hs = aver_hs;
//assign hdmi_vs = aver_vs;
//assign hdmi_de = aver_de;
//assign hdmi_r  = aver_r;
//assign hdmi_g  = aver_g;
//assign hdmi_b  = aver_b;
////////////////////////////////////



//高斯滤波///////////////////////////////
wire        gaus_hs, gaus_vs, gaus_de;
wire [7:0]  gaus_r, gaus_g, gaus_b;

 image_gaussian_filtering u_image_gaussian_filtering
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n),
	.i_hsyn		    (VGA_HSYNC				),
	.i_vsyn		    (VGA_VSYNC				),
	.i_en		    (lcd_de				),
	.i_r		    (bg_r),
	.i_g		    (bg_g),
	.i_b		    (bg_b),		
	.o_hs		    (gaus_hs		),
	.o_vs		    (gaus_vs		),
	.o_en		    (gaus_de			),	
	.o_r		    (gaus_r	),
	.o_g		    (gaus_g	),
	.o_b		    (gaus_b	)	
);
//assign hdmi_hs = gaus_hs;
//assign hdmi_vs = gaus_vs;
//assign hdmi_de = gaus_de;
//assign hdmi_r  = gaus_r;
//assign hdmi_g  = gaus_g;
//assign hdmi_b  = gaus_b;

/////////////////////////////////////////

//拉普拉斯滤波///////////////////////////
wire        lap_hs, lap_vs, lap_de;
wire [7:0]  lap_r, lap_g, lap_b;

 image_laplacian_filtering u_image_laplacian_filtering
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n),
	.i_hsyn		    (VGA_HSYNC				),
	.i_vsyn		    (VGA_VSYNC				),
	.i_en		    (lcd_de				),
	.i_r		    (bg_r),
	.i_g		    (bg_g),
	.i_b		    (bg_b),		
	.o_hs		    (lap_hs		),
	.o_vs		    (lap_vs		),
	.o_en		    (lap_de			),	
	.o_r		    (lap_r	),
	.o_g		    (lap_g	),
	.o_b		    (lap_b	)	
);
//assign hdmi_hs = lap_hs;
//assign hdmi_vs = lap_vs;
//assign hdmi_de = lap_de;
//assign hdmi_r  = lap_r;
//assign hdmi_g  = lap_g;
//assign hdmi_b  = lap_b;

///////////////////////////////////////

//拉普拉斯边缘检测///////////////////////
wire        laps_hs, laps_vs, laps_de;
wire [7:0]  laps_r, laps_g, laps_b;

 image_lapl_edge_filtering u_image_lapl_edge_filtering
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n),
	.i_hsyn		    (VGA_HSYNC				),
	.i_vsyn		    (VGA_VSYNC				),
	.i_en		    (lcd_de				),
	.i_r		    (bg_r),
	.i_g		    (bg_g),
	.i_b		    (bg_b),		
	.o_hs		    (laps_hs		),
	.o_vs		    (laps_vs		),
	.o_en		    (laps_de			),	
	.o_r		    (laps_r	),
	.o_g		    (laps_g	),
	.o_b		    (laps_b	)	
);
//assign hdmi_hs = laps_hs;
//assign hdmi_vs = laps_vs;
//assign hdmi_de = laps_de;
//assign hdmi_r  = laps_r;
//assign hdmi_g  = laps_g;
//assign hdmi_b  = laps_b;

//////////////////////////////////////

//二值化腐蚀/////////////////////////////
wire [7:0] 			binary;
assign binary = o_gray_data[7:0] > 90 ? 255 : 0;
wire        bin_ero_hs, bin_ero_vs, bin_ero_de;
wire [7:0] 			bin_erode_data;

image_bin_erode u_image_bin_erode
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_binary		(binary				),
	.o_hs		    (bin_ero_hs				),
	.o_vs		    (bin_ero_vs				),
	.o_en		    (bin_ero_de				),	
	.o_binary		(bin_erode_data				)
);
//assign hdmi_hs = bin_ero_hs;
//assign hdmi_vs = bin_ero_vs;
//assign hdmi_de = bin_ero_de;
//assign hdmi_r  = bin_erode_data;
//assign hdmi_g  = bin_erode_data;
//assign hdmi_b  = bin_erode_data;

//////////////////////////////////////////////////

//二值化膨胀/////////////////////////////////////////
wire        bin_dil_hs, bin_dil_vs, bin_dil_de;
wire [7:0] 			bin_dilate_data;

image_bin_dilate u_image_bin_dilate
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_binary		(binary				),
	.o_hs		    (bin_dil_hs				),
	.o_vs		    (bin_dil_vs				),
	.o_en		    (bin_dil_de				),	
	.o_binary		(bin_dilate_data				)
);
//assign hdmi_hs = bin_dil_hs;
//assign hdmi_vs = bin_dil_vs;
//assign hdmi_de = bin_dil_de;
//assign hdmi_r  = bin_dilate_data;
//assign hdmi_g  = bin_dilate_data;
//assign hdmi_b  = bin_dilate_data;

//////////////////////////////////////////////////

//二值化开运算/////////////////////////////////////
wire        bin_open_hs, bin_open_vs, bin_open_de;
wire [7:0] 			bin_open_data;

image_bin_open u_image_bin_open
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_binary		(binary				),
	.o_hs		    (bin_open_hs				),
	.o_vs		    (bin_open_vs				),
	.o_en		    (bin_open_de				),	
	.o_binary		(bin_open_data				)
);
//assign hdmi_hs = bin_open_hs;
//assign hdmi_vs = bin_open_vs;
//assign hdmi_de = bin_open_de;
//assign hdmi_r  = bin_open_data;
//assign hdmi_g  = bin_open_data;
//assign hdmi_b  = bin_open_data;

///////////////////////////////////////////////////

//二值化闭运算//////////////////////////////////////
wire        bin_close_hs, bin_close_vs, bin_close_de;
wire [7:0] 			bin_close_data;

image_bin_close u_image_bin_close
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_binary		(binary				),
	.o_hs		    (bin_close_hs				),
	.o_vs		    (bin_close_vs				),
	.o_en		    (bin_close_de				),	
	.o_binary		(bin_close_data				)
);
//assign hdmi_hs = bin_close_hs;
//assign hdmi_vs = bin_close_vs;
//assign hdmi_de = bin_close_de;
//assign hdmi_r  = bin_close_data;
//assign hdmi_g  = bin_close_data;
//assign hdmi_b  = bin_close_data;

///////////////////////////////////////////////////

//二值化轮廓提取/////////////////////////////////////
wire        bin_outline_hs, bin_outline_vs, bin_outline_de;
wire [7:0] 			bin_outline_data;

image_bin_outline u_image_bin_outline
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_binary		(binary				),
	.o_hs		    (bin_outline_hs				),
	.o_vs		    (bin_outline_vs				),
	.o_en		    (bin_outline_de				),	
	.o_binary		(bin_outline_data				)
);
//assign hdmi_hs = bin_outline_hs;
//assign hdmi_vs = bin_outline_vs;
//assign hdmi_de = bin_outline_de;
//assign hdmi_r  = bin_outline_data;
//assign hdmi_g  = bin_outline_data;
//assign hdmi_b  = bin_outline_data;

//////////////////////////////////////////////////

//图像灰度形态学梯度边缘提取/////////////////////////////
wire        gray_edge_hs, gray_edge_vs, gray_edge_de;
wire [7:0] 			gray_edge_data;

image_gray_edge u_image_gray_edge
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_gray			(o_gray_data[7:0]		),
	.o_hs		    (gray_edge_hs				),
	.o_vs		    (gray_edge_vs				),
	.o_en		    (gray_edge_de				),	
	.o_gray			(gray_edge_data 			)
);
//assign hdmi_hs = gray_edge_hs;
//assign hdmi_vs = gray_edge_vs;
//assign hdmi_de = gray_edge_de;
//assign hdmi_r  = gray_edge_data;
//assign hdmi_g  = gray_edge_data;
//assign hdmi_b  = gray_edge_data;

////////////////////////////////////////////////////

//图像浮雕///////////////////////////////////////////
wire        relief_hs, relief_vs, relief_de;
wire [7:0] 			relief_data;

image_relief u_image_relief
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n			),
	.i_hsyn		    (o_gray_hsyn			),
	.i_vsyn		    (o_gray_vsyn			),
	.i_en		    (o_gray_de			),
	.i_gray			(o_gray_data[7:0]		),
	.o_hs		    (relief_hs				),
	.o_vs		    (relief_vs				),
	.o_en		    (relief_de				),	
	.o_gray			(relief_data 			)
);
//assign hdmi_hs = relief_hs;
//assign hdmi_vs = relief_vs;
//assign hdmi_de = relief_de;
//assign hdmi_r  = relief_data;
//assign hdmi_g  = relief_data;
//assign hdmi_b  = relief_data;

///////////////////////////////////////////////////

//暗通道先验法去雾///////////////////////////////////
//wire            dehaze_vsync;
//wire            dehaze_href;
//wire            haze_rgb_data_en;
//wire[23:0]      haze_rgb_data;
//Hazze_Removal_top #(
//    .IMG_HDISP 	( 11'd1280  ),
//    .IMG_VDISP 	( 11'd960  )
//)u_Hazze_Removal_top(
//    .clk              	( clk_vga           ),
//    .rst_n            	( rst_n             ),
//    .per_frame_vsync  	(  VGA_VSYNC            ),//r_vs_out_1
//    .per_frame_href   	( VGA_HSYNC             ),//r_hs_out_1
//    .per_frame_clken  	( lcd_de   ),//r_de_out_1
//    .per_img_data     	( {bg_r,bg_g,bg_b}      ),
//    .post_frame_vsync 	( dehaze_vsync               ),
//    .post_frame_href  	( dehaze_href                ),
//    .post_frame_clken 	( haze_rgb_data_en  ),
//    .post_img_data    	( haze_rgb_data     )
//);
////assign hdmi_hs = dehaze_href;
////assign hdmi_vs = dehaze_vsync;
////assign hdmi_de = haze_rgb_data_en;
////assign hdmi_r  = haze_rgb_data[23:16];
////assign hdmi_g  = haze_rgb_data[15:8];
////assign hdmi_b  = haze_rgb_data[7:0];

////////////////////////////////////////////////


//中值滤波///////////////////////////////加入中值滤波后可以有效去除绿色条纹
wire        med_hs, med_vs, med_de;
wire [7:0]  med_r, med_g, med_b;
//把去雾后的视频流进行一个中值滤波可以减小噪点
 image_median_filtering u_image_median_filtering
(
	.i_clk			(clk_vga				),
	.i_rst_n		(rst_n),
	.i_hsyn		    (VGA_HSYNC				),//VGA_HSYNC
	.i_vsyn		    (VGA_VSYNC				),//VGA_VSYNC
	.i_en		    (lcd_de				),//lcd_de
	.i_r		    (bg_r),//bg_r
	.i_g		    (bg_g),//bg_g
	.i_b		    (bg_b),	//bg_b	
	.o_hs		    (med_hs		),//med_hs
	.o_vs		    (med_vs		),//med_vs
	.o_en		    (med_de			),//med_de	
	.o_r		    (med_r	),
	.o_g		    (med_g	),
	.o_b		    (med_b	)	
);
//assign hdmi_hs = med_hs;
//assign hdmi_vs = med_vs;
//assign hdmi_de = med_de;
//assign hdmi_r  = med_r;
//assign hdmi_g  = med_g;
//assign hdmi_b  = med_b;

//////////////////////////////////////

//马赛克///////////////////////////////
wire        mos_hs, mos_vs, mos_de;
wire [7:0]  mos_r, mos_g, mos_b;

image_mosaic_stream #(
    .BX(16),
    .BY(1)
) u_image_mosaic_stream (
    .i_clk  (clk_vga),
    .i_rst_n(rst_n),
    .i_hs   (VGA_HSYNC),
    .i_vs   (VGA_VSYNC),
    .i_de   (lcd_de),
    .i_r    (bg_r),
    .i_g    (bg_g),
    .i_b    (bg_b),
    .o_hs   (mos_hs),
    .o_vs   (mos_vs),
    .o_de   (mos_de),
    .o_r    (mos_r),
    .o_g    (mos_g),
    .o_b    (mos_b)
);

//assign hdmi_hs = mos_hs;
//assign hdmi_vs = mos_vs;
//assign hdmi_de = mos_de;
//assign hdmi_r  = mos_r;
//assign hdmi_g  = mos_g;
//assign hdmi_b  = mos_b;
////////////////////////////////////////////

////人脸识别（基于肤色）////////////////////////效果太差了
//wire        skin_hs, skin_vs, skin_de;
//wire [7:0]  skin_r, skin_g, skin_b;
//
//// 示例：在1280x960中间裁 640x480改值可任意裁剪
//img_skin_detect u_img_skin_detect (
//    .i_clk (clk_vga),
//    .i_rst_n(rst_n),
//
//    .i_hs  (VGA_HSYNC),
//    .i_vs  (VGA_VSYNC),
//    .i_de  (lcd_de),
//    .i_x   (lcd_xpos),
//    .i_y   (lcd_ypos),
//
//    .i_r   (bg_r),
//    .i_g   (bg_g),
//    .i_b   (bg_b),
//
//    .o_hs  (skin_hs),
//    .o_vs  (skin_vs),
//    .o_de  (skin_de),
//    .o_r   (skin_r),
//    .o_g   (skin_g),
//    .o_b   (skin_b)
//);
//assign hdmi_hs = skin_hs;
//assign hdmi_vs = skin_vs;
//assign hdmi_de = skin_de;
//assign hdmi_r  = skin_r;
//assign hdmi_g  = skin_g;
//assign hdmi_b  = skin_b;
//
//////////////////////////////////////////

//暗光增强，高光抑制(往自动方向改)////////////////////////

//video_enhance u_video_enhance(
//.pix_clk(clk_vga),//input  wire            
//.vs_in  (VGA_VSYNC),//input  wire            
//.hs_in  (VGA_HSYNC),//input  wire            
//.de_in  (lcd_de),//input  wire         zoom_de_out              
//.r_in   (bg_r),//input  wire [7 : 0] zoom_data_out[31 : 24]   
//.g_in   (bg_g),//input  wire [7 : 0] zoom_data_out[21 : 14]   
//.b_in   (bg_b),//input  wire [7 : 0] zoom_data_out[11 :  4]
//   
//.vs_out (video_enhance_vs_out  ),//output wire                               
//.hs_out (video_enhance_hs_out  ),//output wire            
//.de_out (video_enhance_de_out  ),//output wire            
//.r_out  (video_enhance_r_out   ),//output wire [7 : 0]    
//.g_out  (video_enhance_g_out   ),//output wire [7 : 0]    
//.b_out  (video_enhance_b_out   ), //output wire [7 : 0]    
//.video_enhance_lightdown_num (video_enhance_lightdown_num),//input wire [7 : 0]            
//.video_enhance_lightdown_sw  (video_enhance_lightdown_sw ),//input wire                    
//.video_enhance_darkup_num    (video_enhance_darkup_num   ),//input wire [7 : 0]            
//.video_enhance_darkup_sw     (video_enhance_darkup_sw    )//input wire                            
//   );

////////////////////////////////////////////////////////


////固定框中人脸磨皮（后续看能不能接入人脸检测画框并且磨皮）/////
//wire        beauty_hs, beauty_vs, beauty_de;
//wire [7:0]  beauty_r, beauty_g, beauty_b;
//roi_beauty_stream  #(
//    .ROI_X(320),
//    .ROI_Y(240),
//    .ROI_W(640),
//    .ROI_H(480),
//	 .DIFF_TH (7),      // |meanY - Y|阈值，建议 6~10
//	 .PRE_DENOISE_EN(1)
//)u_roi_beauty_stream(
//    .i_clk (clk_vga),
//    .i_rst_n(rst_n),
//
//    .i_hs  (VGA_HSYNC),
//    .i_vs  (VGA_VSYNC),
//    .i_de  (lcd_de),
//    .i_x   (lcd_xpos),
//    .i_y   (lcd_ypos),
//    .i_beauty_level(2'd1),
//    .i_r   (bg_r),
//    .i_g   (bg_g),
//    .i_b   (bg_b),
//
//    .o_hs  (beauty_hs),
//    .o_vs  (beauty_vs),
//    .o_de  (beauty_de),
//    .o_r   (beauty_r),
//    .o_g   (beauty_g),
//    .o_b   (beauty_b)
//);
//assign hdmi_hs = beauty_hs;
//assign hdmi_vs = beauty_vs;
//assign hdmi_de = beauty_de;
//assign hdmi_r  = beauty_r;
//assign hdmi_g  = beauty_g;
//assign hdmi_b  = beauty_b;
//////////////////////////////////////////////


//// 肤色美白 /////////////////////////////////////////////////////
//wire        white_hs, white_vs, white_de;
//wire [7:0]  white_r, white_g, white_b;
//
//image_skin_whiten_stream #(
//    .H_ACTIVE(1280),
//    .V_ACTIVE(960),
//    .Y_GAIN   (9'd340), // 1.20x 亮度
//    .SAT_GAIN (9'd310)  // 1.10x 饱和度
//) u_image_skin_whiten_stream (
//    .i_clk (clk_vga),
//    .i_rst_n(rst_n),
//    .i_hs  (VGA_HSYNC),
//    .i_vs  (VGA_VSYNC),
//    .i_de  (lcd_de),
//    .i_r   (bg_r),
//    .i_g   (bg_g),
//    .i_b   (bg_b),
//    .o_hs  (white_hs),
//    .o_vs  (white_vs),
//    .o_de  (white_de),
//    .o_r   (white_r),
//    .o_g   (white_g),
//    .o_b   (white_b)
//);
//
//// 将 HDMI 输出切到美白结果
//assign hdmi_hs = white_hs;
//assign hdmi_vs = white_vs;
//assign hdmi_de = white_de;
//assign hdmi_r  = white_r;
//assign hdmi_g  = white_g;
//assign hdmi_b  = white_b;
//
///////////////////////////////////////////////
// 在“高斯滤波”之后、“拉普拉斯滤波”之前增加导引滤波信号定义
wire        gf_hs, gf_vs, gf_de;
wire [7:0]  gf_r, gf_g, gf_b;

image_guided_filter #(
    .IMG_W    (1280),   // 与当前显示分辨率一致
    .IMG_H    (960),
    //.WIN_SIZE (5),      // 引导窗口尺寸，可根据资源调整为 3/5/7
    .EPSILON  (16'd50)  // 正则项，数值越大平滑越强
) u_image_guided_filter (
    .i_clk  (clk_vga),
    .i_rst_n(rst_n),

    .i_hsyn (VGA_HSYNC),
    .i_vsyn (VGA_VSYNC),
    .i_en   (lcd_de),

    // 输入使用当前背景视频 bg_r/bg_g/bg_b
    .i_r    (bg_r),
    .i_g    (bg_g),
    .i_b    (bg_b),

    .o_hs   (gf_hs),
    .o_vs   (gf_vs),
    .o_en   (gf_de),
    .o_r    (gf_r),
    .o_g    (gf_g),
    .o_b    (gf_b)
);

// 如需直接把导引滤波结果送到 HDMI，把末尾输出切换为：
assign hdmi_hs = gf_hs;
assign hdmi_vs = gf_vs;
assign hdmi_de = gf_de;
assign hdmi_r  = gf_r;
assign hdmi_g  = gf_g;
assign hdmi_b  = gf_b;



//-----over-------
wire [7:0]hdmi_r;
wire [7:0]hdmi_g;
wire [7:0]hdmi_b;
wire hdmi_hs;
wire hdmi_vs;
wire hdmi_de;

//assign hdmi_r={o_r_2,3'b0};
//assign hdmi_g={o_g_2,2'b0};
//assign hdmi_b={o_b_2,3'b0};
//assign hdmi_hs=o_hs_2;
//assign hdmi_vs=o_vs_2;
//assign hdmi_de=o_en_2;

//assign hdmi_r=o_r;
//assign hdmi_g=o_g;
//assign hdmi_b=o_b;
//assign hdmi_hs=o_hs;
//assign hdmi_vs=o_vs;
//assign hdmi_de=o_en;

//assign hdmi_r=o_gray_data[23:16];
//assign hdmi_g=o_gray_data[15:8];
//assign hdmi_b=o_gray_data[7:0];
//assign hdmi_hs=o_gray_hsyn;
//assign hdmi_vs=o_gray_vsyn;
//assign hdmi_de=o_gray_de;
// ------------- sii9134_inst -------------
 sii9134_top #(
    .CLK_FREQ(75_000_000)
 )	sii9134_top_inst
 (
 	.red		(hdmi_r			),//{VGAD[15:11],3'd0}
 	.green		(hdmi_g			),//{VGAD[10:5],2'd0}
 	.blue		(hdmi_b			),//{VGAD[4:0],3'd0}
 	.sys_clk	(clk_vga		),
 	.sys_rst_n	(rst_n  		),
 	.hdmi_data	(hdmi_9134_data	),
 	.hsync		(hdmi_hs			),
 	.vsync		(hdmi_vs			),
 	.rgbvalid	(hdmi_de			),
 	.hdmi_sda	(hdmi_9134_sda	),
 	.hdmi_scl	(hdmi_9134_scl	),
 	.hdmi_hs	(hdmi_9134_hs	),
 	.hdmi_vs	(hdmi_9134_vs	),
 	.hdmi_de	(hdmi_9134_de	),
 	.hdmi_clk	(hdmi_9134_clk	),
    .hdmi_rst	(hdmi_9134_rst_n),
 	.cfg_done	(		)
 );
// SDRAM control signals
wire sdram_we;
wire [15:0] sdram_wr_data;
wire sys_rd;
wire [15:0] sys_data_out;
wire sdram_init_done;

// Mode selection based on key input
reg [1:0] display_mode;
always @(posedge clk_vga or negedge rst_n) begin
    if (!rst_n) begin
        display_mode <= 2'b00;
    end else begin
        case (key_debounced)
            2'b01: display_mode <= 2'b01; // Edge detection
            2'b10: display_mode <= 2'b10; // Digit recognition
            2'b11: display_mode <= 2'b11; // Color detection
            default: display_mode <= display_mode;
        endcase
    end
end

//// Mux for SDRAM write control
//assign sdram_we = (display_mode == 2'b01) ? post_frame_de : sys_we;
//assign sdram_wr_data = (display_mode == 2'b01) ? sobel_post_rgb : 
//                      (display_mode == 2'b10) ? wr_data : 
//                      (display_mode == 2'b11) ? wr_data : 16'h0000;
assign sdram_we =sys_we;
assign sdram_wr_data =wr_data;

// SDRAM controller
sdram_top sdram_top_inst
(
    .sys_clk            (clk_125m),
    .clk_out            (clk_125m_shift),
    .sys_rst_n          (rst_n),
	
    .wr_fifo_wr_clk     (CMOS_PCLK),
    .wr_fifo_wr_req     (sdram_we),
    .wr_fifo_wr_data    (sdram_wr_data),
    .sdram_wr_b_addr    (24'd0),
    .sdram_wr_e_addr    (H_PIXEL*V_PIXEL),
    .wr_burst_len       (10'd512),
    .wr_rst             (~rst_n),
    .rd_fifo_rd_clk     (clk_vga),
    .rd_fifo_rd_req     (sys_rd),
    .rd_fifo_rd_data    (sys_data_out),
    .sdram_rd_b_addr    (24'd0),
    .sdram_rd_e_addr    (H_PIXEL*V_PIXEL),
    .rd_burst_len       (10'd512),
    .rd_fifo_num        (),
    .rd_rst             (~rst_n),
	//.rdempty            (rdempty),
    .read_valid         (1'b1),
    .pingpang_en        (1'b1),
    .init_end           (sdram_init_done),
    .sdram_clk          (S_CLK),
    .sdram_cke          (S_CKE),
    .sdram_cs_n         (S_NCS),
    .sdram_ras_n        (S_NRAS),
    .sdram_cas_n        (S_NCAS),
    .sdram_we_n         (S_NWE),
    .sdram_ba           (S_BA),
    .sdram_addr         (S_A),
    .sdram_dq           (S_DB),
    .sdram_dqm          ()
);

endmodule

