`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-20-2026 13:21:49
// Design Name:
// Module Name: rgb2yuv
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


module rgb2yuv(
    input clk,
    input [7:0] r_in,
    input [7:0] g_in,
    input [7:0] b_in,
    input vs_in,
    input hs_in,
    input de_in,
    output [7:0] y_out,
    output [7:0] u_out,
    output [7:0] v_out,
    output vs_out,
    output hs_out,
    output de_out,
    input  wire [7 : 0]   video_enhance_lightdown_num/* synthesis PAP_MARK_DEBUG="1" */,
    input  wire           video_enhance_lightdown_sw /* synthesis PAP_MARK_DEBUG="1" */,
    input  wire [7 : 0]   video_enhance_darkup_num   /* synthesis PAP_MARK_DEBUG="1" */,
    input  wire           video_enhance_darkup_sw   /* synthesis PAP_MARK_DEBUG="1" */
);

//----------------------------
// 1st stage: shift-add multiply
//----------------------------
reg [15:0] mult_r_for_y_16b = 16'd0;
reg [15:0] mult_r_for_u_16b = 16'd0;
reg [15:0] mult_r_for_v_16b = 16'd0;
reg [15:0] mult_g_for_y_16b = 16'd0;
reg [15:0] mult_g_for_u_16b = 16'd0;
reg [15:0] mult_g_for_v_16b = 16'd0;
reg [15:0] mult_b_for_y_16b = 16'd0;
reg [15:0] mult_b_for_u_16b = 16'd0;
reg [15:0] mult_b_for_v_16b = 16'd0;

//----------------------------
// 2nd stage: add/sub terms
//----------------------------
reg [15:0] add_y_16b = 16'd0;
reg [15:0] add_u_16b = 16'd0;
reg [15:0] add_v_16b = 16'd0;

//----------------------------
// 3rd stage: rounding
//----------------------------
reg [15:0] y_tmp = 16'd0 /* synthesis PAP_MARK_DEBUG="1" */;
reg [7:0]  u_tmp = 8'd0;
reg [7:0]  v_tmp = 8'd0;

// sync delay (3 cycles)
reg vs_r  /* synthesis PAP_MARK_DEBUG="1" */;
reg hs_r  /* synthesis PAP_MARK_DEBUG="1" */;
reg de_r  /* synthesis PAP_MARK_DEBUG="1" */;
reg vs_r2 /* synthesis PAP_MARK_DEBUG="1" */;
reg hs_r2 /* synthesis PAP_MARK_DEBUG="1" */;
reg de_r2 /* synthesis PAP_MARK_DEBUG="1" */;
reg vs_r3 /* synthesis PAP_MARK_DEBUG="1" */;
reg hs_r3 /* synthesis PAP_MARK_DEBUG="1" */;
reg de_r3 /* synthesis PAP_MARK_DEBUG="1" */;

// enhance control
wire [4:0] add /* synthesis PAP_MARK_DEBUG="1" */;
wire [4:0] sub /* synthesis PAP_MARK_DEBUG="1" */;

// saturated outputs internal
reg [7:0] y_sat;
reg [7:0] u_sat;
reg [7:0] v_sat;

// wider intermediate for saturation
wire signed [10:0] y_calc_signed;
wire [8:0] u_calc_ext;
wire [8:0] v_calc_ext;

/*----------------一级流水-乘法--------------*/
always @(posedge clk) begin
    mult_r_for_y_16b <= ((r_in<<6) + (r_in<<3) + (r_in<<2) + (r_in));       // 77R
    mult_r_for_u_16b <= ((r_in<<5) + (r_in<<3) + (r_in<<1) + (r_in));       // 43R
    mult_r_for_v_16b <= ((r_in<<7));                                         // 128R
end

always @(posedge clk) begin
    mult_g_for_y_16b <= ((g_in<<7) + (g_in<<4) + (g_in<<2) + (g_in<<1));    // 150G
    mult_g_for_u_16b <= ((g_in<<6) + (g_in<<4) + (g_in<<2) + (g_in));        // 85G
    mult_g_for_v_16b <= ((g_in<<6) + (g_in<<5) + (g_in<<3) + (g_in<<1) + (g_in)); //107G
end

always @(posedge clk) begin
    mult_b_for_y_16b <= ((b_in<<4) + (b_in<<3) + (b_in<<2) + (b_in));        // 29B
    mult_b_for_u_16b <= ((b_in<<7));                                          // 128B
    mult_b_for_v_16b <= ((b_in<<4) + (b_in<<2) + (b_in));                     // 21B
end

always @(posedge clk) begin
    vs_r  <= vs_in;
    hs_r  <= hs_in;
    de_r  <= de_in;
    vs_r2 <= vs_r;
    hs_r2 <= hs_r;
    de_r2 <= de_r;
    vs_r3 <= vs_r2;
    hs_r3 <= hs_r2;
    de_r3 <= de_r2;
end

/*---------------二级流水-分正负项加--------------*/
always @(posedge clk) begin
    add_y_16b <= mult_r_for_y_16b + mult_g_for_y_16b + mult_b_for_y_16b;
end

always @(posedge clk) begin
    add_u_16b <= -mult_r_for_u_16b - mult_g_for_u_16b + mult_b_for_u_16b + 16'd32768;
end

always @(posedge clk) begin
    add_v_16b <=  mult_r_for_v_16b - mult_g_for_v_16b - mult_b_for_v_16b + 16'd32768;
end

/*---------------三级流水-四舍五入--------------*/
always @(posedge clk) begin
    y_tmp <= add_y_16b[15:8] + {7'd0, add_y_16b[7]};
    u_tmp <= add_u_16b[15:8] + {7'd0, add_u_16b[7]};
    v_tmp <= add_v_16b[15:8] + {7'd0, add_v_16b[7]};
end

/*---------------增强量计算--------------*/
assign add = video_enhance_darkup_sw
           ? ((y_tmp[7:0] > video_enhance_darkup_num) ? 5'd0
              : ((video_enhance_darkup_num - y_tmp[7:0]) >> 3))
           : 5'd0;

assign sub = video_enhance_lightdown_sw
           ? ((y_tmp[7:0] < video_enhance_lightdown_num) ? 5'd0
              : ((y_tmp[7:0] - video_enhance_lightdown_num) >> 3))
           : 5'd0;

/*---------------饱和裁剪--------------*/
// y: signed domain to avoid underflow/overflow wrap
assign y_calc_signed = $signed({3'b000, y_tmp[7:0]}) + $signed({6'b000000, add}) - $signed({6'b000000, sub});

// u/v: rounded result already 8-bit reg, extend for uniform clamp style
assign u_calc_ext = {1'b0, u_tmp};
assign v_calc_ext = {1'b0, v_tmp};

always @(*) begin
    // Y clamp [0,255]
    if (y_calc_signed < 0)
        y_sat = 8'd0;
    else if (y_calc_signed > 11'sd255)
        y_sat = 8'd255;
    else
        y_sat = y_calc_signed[7:0];

    // U clamp [0,255]
    if (u_calc_ext[8] == 1'b1)
        u_sat = 8'd255;
    else
        u_sat = u_calc_ext[7:0];

    // V clamp [0,255]
    if (v_calc_ext[8] == 1'b1)
        v_sat = 8'd255;
    else
        v_sat = v_calc_ext[7:0];
end

/*---------------输出--------------*/
assign y_out  = y_sat;
assign u_out  = u_sat;
assign v_out  = v_sat;
assign vs_out = vs_r3;
assign hs_out = hs_r3;
assign de_out = de_r3;

endmodule
