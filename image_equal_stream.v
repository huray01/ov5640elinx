`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 15:44:39
// Design Name:
// Module Name: image_equal_stream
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


//module image_equal_stream #(
//    parameter integer H_ACTIVE = 1280,
//    parameter integer V_ACTIVE = 960
//)(
//    input  wire        i_clk,
//    input  wire        i_rst_n,
//
//    input  wire        i_hsyn,
//    input  wire        i_vsyn,
//    input  wire        i_en,
//    input  wire [7:0]  i_r,
//    input  wire [7:0]  i_g,
//    input  wire [7:0]  i_b,
//
//    output wire        o_hs,
//    output wire        o_vs,
//    output wire        o_en,
//    output wire [7:0]  o_r,
//    output wire [7:0]  o_g,
//    output wire [7:0]  o_b
//);
//
//localparam integer PIXELS = H_ACTIVE * V_ACTIVE; // 1280*960=1228800
//localparam [1:0] ST_CLEAR = 2'd0;
//localparam [1:0] ST_ACC   = 2'd1;
//localparam [1:0] ST_BUILD = 2'd2;
//
//// -----------------------------
//// 输入时序/数据流水线（4拍）
//// -----------------------------
//reg hs_d0, hs_d1, hs_d2, hs_d3;
//reg vs_d0, vs_d1, vs_d2, vs_d3;
//reg en_d0, en_d1, en_d2, en_d3;
//
//reg [7:0] r_d0, r_d1;
//reg [7:0] g_d0, g_d1;
//reg [7:0] b_d0, b_d1;
//reg [15:0] y_r, y_g, y_b;
//reg [15:0] gray_sum;
//reg [7:0] gray_d2, gray_d3;
//
//always @(posedge i_clk or negedge i_rst_n) begin
//    if(!i_rst_n) begin
//        hs_d0 <= 1'b0; hs_d1 <= 1'b0; hs_d2 <= 1'b0; hs_d3 <= 1'b0;
//        vs_d0 <= 1'b0; vs_d1 <= 1'b0; vs_d2 <= 1'b0; vs_d3 <= 1'b0;
//        en_d0 <= 1'b0; en_d1 <= 1'b0; en_d2 <= 1'b0; en_d3 <= 1'b0;
//        r_d0 <= 8'd0; r_d1 <= 8'd0;
//        g_d0 <= 8'd0; g_d1 <= 8'd0;
//        b_d0 <= 8'd0; b_d1 <= 8'd0;
//        y_r <= 16'd0; y_g <= 16'd0; y_b <= 16'd0;
//        gray_sum <= 16'd0;
//        gray_d2 <= 8'd0;
//        gray_d3 <= 8'd0;
//    end else begin
//        // sync delay
//        hs_d0 <= i_hsyn; hs_d1 <= hs_d0; hs_d2 <= hs_d1; hs_d3 <= hs_d2;
//        vs_d0 <= i_vsyn; vs_d1 <= vs_d0; vs_d2 <= vs_d1; vs_d3 <= vs_d2;
//        en_d0 <= i_en;   en_d1 <= en_d0; en_d2 <= en_d1; en_d3 <= en_d2;
//
//        // data pipe
//        r_d0 <= i_r; r_d1 <= r_d0;
//        g_d0 <= i_g; g_d1 <= g_d0;
//        b_d0 <= i_b; b_d1 <= b_d0;
//
//        // Y ~= (77R + 150G + 29B) >> 8
//        y_r <= 16'd77  * r_d1;
//        y_g <= 16'd150 * g_d1;
//        y_b <= 16'd29  * b_d1;
//
//        gray_sum <= y_r + y_g + y_b;
//        gray_d2  <= gray_sum[15:8];
//        gray_d3  <= gray_d2;
//    end
//end
//
//assign o_hs = hs_d3;
//assign o_vs = vs_d3;
//assign o_en = en_d3;
//
//// -----------------------------
//// 帧沿检测（基于输入原始vsync）
//// -----------------------------
//reg vs_in_d;
//always @(posedge i_clk or negedge i_rst_n) begin
//    if(!i_rst_n) vs_in_d <= 1'b0;
//    else         vs_in_d <= i_vsyn;
//end
//
//wire frame_start = (~vs_in_d) & i_vsyn; // 上升沿
//wire frame_end   = vs_in_d & (~i_vsyn); // 下降沿
//
//// -----------------------------
//// Histogram / LUT RAM
//// -----------------------------
//reg [21:0] hist_ram [0:255]; // >=1228800
//reg [7:0]  lut_ram  [0:255];
//
//// 控制
//reg [1:0] state;
//reg [7:0] clr_idx;
//reg [7:0] build_idx;
//reg [22:0] cdf_sum;
//
//// 读 LUT（用于像素映射）
//reg [7:0] lut_q;
//always @(posedge i_clk or negedge i_rst_n) begin
//    if(!i_rst_n) begin
//        lut_q <= 8'd0;
//    end else begin
//        lut_q <= lut_ram[gray_d3];
//    end
//end
//
//// 输出：灰度均衡结果
//assign o_r = o_en ? lut_q : 8'h00;
//assign o_g = o_en ? lut_q : 8'h00;
//assign o_b = o_en ? lut_q : 8'h00;
//
//integer k;
//always @(posedge i_clk or negedge i_rst_n) begin
//    if(!i_rst_n) begin
//        state    <= ST_CLEAR;
//        clr_idx  <= 8'd0;
//        build_idx<= 8'd0;
//        cdf_sum  <= 23'd0;
//        // 上电初始化（仿真友好）
//        for(k=0;k<256;k=k+1) begin
//            hist_ram[k] <= 22'd0;
//            lut_ram[k]  <= k[7:0];
//        end
//    end else begin
//        case(state)
//            // 逐地址清零直方图
//            ST_CLEAR: begin
//                hist_ram[clr_idx] <= 22'd0;
//                if(clr_idx == 8'hFF) begin
//                    clr_idx <= 8'd0;
//                    state   <= ST_ACC;
//                end else begin
//                    clr_idx <= clr_idx + 8'd1;
//                end
//            end
//
//            // 统计当前帧直方图，帧结束后转去构建LUT
//            ST_ACC: begin
//                if(en_d3) begin
//                    hist_ram[gray_d3] <= hist_ram[gray_d3] + 22'd1;
//                end
//
//                if(frame_end) begin
//                    state     <= ST_BUILD;
//                    build_idx <= 8'd0;
//                    cdf_sum   <= 23'd0;
//                end
//            end
//
//            // 构建LUT：cdf*255/PIXELS
//            // 每拍处理一个bin，总共256拍
//            ST_BUILD: begin
//                cdf_sum <= cdf_sum + hist_ram[build_idx];
//
//                // 使用“新cdf”计算，避免少加当前bin
//                // (cdf_sum + hist_ram[build_idx]) * 255 / PIXELS
//                lut_ram[build_idx] <= (((cdf_sum + hist_ram[build_idx]) * 16'd255) / PIXELS);
//
//                if(build_idx == 8'hFF) begin
//                    build_idx <= 8'd0;
//                    clr_idx   <= 8'd0;
//                    state     <= ST_CLEAR; // 清零后统计下一帧
//                end else begin
//                    build_idx <= build_idx + 8'd1;
//                end
//            end
//
//            default: state <= ST_CLEAR;
//        endcase
//    end
//end
//
//endmodule

module image_equal_stream
(
    input   wire                i_clk,
    input   wire                i_rst_n,

    input   wire                i_hsyn,
    input   wire                i_vsyn,
    input   wire                i_en,
    input   wire [7:0]          i_r,
    input   wire [7:0]          i_g,
    input   wire [7:0]          i_b,

    output  wire                o_hs,
    output  wire                o_vs,
    output  wire                o_en,
    output  wire [7:0]          o_r,
    output  wire [7:0]          o_g,
    output  wire [7:0]          o_b
);

parameter H_ACTIVE = 1280;
parameter V_ACTIVE = 960;

// -------------------------
// pipe
// -------------------------
reg hsyn_d0, hsyn_d1, hsyn_d2, hsyn_d3, hsyn_d4;
reg vsyn_d0, vsyn_d1, vsyn_d2, vsyn_d3, vsyn_d4;
reg en_d0,   en_d1,   en_d2,   en_d3,   en_d4;
reg [4:0] out_en;

reg [15:0] r_d1, g_d1, b_d1;
reg [15:0] gray_d0;
reg [7:0]  gray_d1, gray_d2, gray_d3;

// -------------------------
// hist / cdf / lut
// -------------------------
reg [31:0] hist_ram[255:0];
reg [7:0]  rd_addr_cnt;
reg [31:0] sum_hist;
reg        sum_hist_flag;
reg        sum_hist_flag_d1, sum_hist_flag_d2, sum_hist_flag_d3, sum_hist_flag_d4;
reg [55:0] image_equal_0;
reg [7:0]  image_equal;
reg [7:0]  wr_addr_cnt;
reg        hist_rst;

// clear control
reg [7:0] hist_clr_cnt;
reg       hist_clr_busy;

// lut read align
reg [7:0] lut_rd_addr_d0;
wire [7:0] hist_out;

// -------------------------
// edge detect (all sync regs)
// -------------------------
reg i_vsyn_d;
reg frame_start_pulse_r;
reg frame_end_pulse_r;

always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        i_vsyn_d          <= 1'b0;
        frame_start_pulse_r <= 1'b0;
        frame_end_pulse_r   <= 1'b0;
    end else begin
        i_vsyn_d            <= i_vsyn;
        frame_start_pulse_r <= (~i_vsyn_d) & i_vsyn;
        frame_end_pulse_r   <= i_vsyn_d & (~i_vsyn);
    end
end

// -------------------------
// sync/data pipeline
// -------------------------
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        hsyn_d0 <= 1'b0; hsyn_d1 <= 1'b0; hsyn_d2 <= 1'b0; hsyn_d3 <= 1'b0; hsyn_d4 <= 1'b0;
        vsyn_d0 <= 1'b0; vsyn_d1 <= 1'b0; vsyn_d2 <= 1'b0; vsyn_d3 <= 1'b0; vsyn_d4 <= 1'b0;
        en_d0   <= 1'b0; en_d1   <= 1'b0; en_d2   <= 1'b0; en_d3   <= 1'b0; en_d4   <= 1'b0;
        out_en  <= 5'd0;

        r_d1 <= 16'd0; g_d1 <= 16'd0; b_d1 <= 16'd0;
        gray_d0 <= 16'd0;
        gray_d1 <= 8'd0; gray_d2 <= 8'd0; gray_d3 <= 8'd0;
        lut_rd_addr_d0 <= 8'd0;
    end else begin
        hsyn_d0 <= i_hsyn; hsyn_d1 <= hsyn_d0; hsyn_d2 <= hsyn_d1; hsyn_d3 <= hsyn_d2; hsyn_d4 <= hsyn_d3;
        vsyn_d0 <= i_vsyn; vsyn_d1 <= vsyn_d0; vsyn_d2 <= vsyn_d1; vsyn_d3 <= vsyn_d2; vsyn_d4 <= vsyn_d3;
        en_d0   <= i_en;   en_d1   <= en_d0;   en_d2   <= en_d1;   en_d3   <= en_d2;   en_d4   <= en_d3;

        out_en <= {out_en[3:0], i_en};

        r_d1 <= 16'd77  * i_r;
        g_d1 <= 16'd150 * i_g;
        b_d1 <= 16'd29  * i_b;

        gray_d0 <= r_d1 + g_d1 + b_d1;
        gray_d1 <= gray_d0[15:8];
        gray_d2 <= gray_d1;
        gray_d3 <= gray_d2;

        lut_rd_addr_d0 <= gray_d3;
    end
end

assign o_hs = hsyn_d4;
assign o_vs = vsyn_d4;
assign o_en = en_d4;
assign o_r  = out_en[4] ? hist_out : 8'h00;
assign o_g  = out_en[4] ? hist_out : 8'h00;
assign o_b  = out_en[4] ? hist_out : 8'h00;

// -------------------------
// clear histogram
// -------------------------
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n) begin
        hist_clr_busy <= 1'b1;
        hist_clr_cnt  <= 8'd0;
    end else begin
        if(frame_start_pulse_r) begin
            hist_clr_busy <= 1'b1;
            hist_clr_cnt  <= 8'd0;
        end else if(hist_rst) begin
            hist_clr_busy <= 1'b1;
            hist_clr_cnt  <= 8'd0;
        end else if(hist_clr_busy) begin
            if(hist_clr_cnt == 8'hFF) begin
                hist_clr_busy <= 1'b0;
                hist_clr_cnt  <= 8'd0;
            end else begin
                hist_clr_cnt <= hist_clr_cnt + 8'd1;
            end
        end
    end
end

// hist write
always @(posedge i_clk or negedge i_rst_n) begin : HIST_WR
    integer i;
    if(!i_rst_n) begin
        for(i=0;i<256;i=i+1) hist_ram[i] <= 32'd0;
    end else begin
        if(hist_clr_busy) begin
            hist_ram[hist_clr_cnt] <= 32'd0;
        end else if(out_en[3]) begin
            hist_ram[gray_d3] <= hist_ram[gray_d3] + 32'd1;
        end
    end
end

// start/stop cdf scan
// start/stop cdf scan
always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst) begin
        sum_hist_flag <= 1'b0;
    end else begin
        if(frame_end_pulse_r && !hist_clr_busy)
            sum_hist_flag <= 1'b1;
        else if(rd_addr_cnt == 8'hFF)
            sum_hist_flag <= 1'b0;
    end
end

always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst)
        rd_addr_cnt <= 8'd0;
    else if(sum_hist_flag)
        rd_addr_cnt <= rd_addr_cnt + 8'd1;
    else
        rd_addr_cnt <= 8'd0;
end

always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst) begin
        sum_hist_flag_d1 <= 1'b0;
        sum_hist_flag_d2 <= 1'b0;
        sum_hist_flag_d3 <= 1'b0;
        sum_hist_flag_d4 <= 1'b0;
    end else begin
        sum_hist_flag_d1 <= sum_hist_flag;
        sum_hist_flag_d2 <= sum_hist_flag_d1;
        sum_hist_flag_d3 <= sum_hist_flag_d2;
        sum_hist_flag_d4 <= sum_hist_flag_d3;
    end
end

always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst)
        sum_hist <= 32'd0;
    else if(sum_hist_flag_d1)
        sum_hist <= sum_hist + hist_ram[rd_addr_cnt];
    else
        sum_hist <= 32'd0;
end

always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst)
        image_equal_0 <= 56'd0;
    else if(sum_hist_flag_d2)
        image_equal_0 <= sum_hist * 16'd255;
    else
        image_equal_0 <= 56'd0;
end

always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst)
        image_equal <= 8'd0;
    else if(sum_hist_flag_d3)
        image_equal <= image_equal_0 / (H_ACTIVE * V_ACTIVE);
    else
        image_equal <= 8'd0;
end

always @(posedge i_clk) begin
    if(!i_rst_n || hist_rst)
        wr_addr_cnt <= 8'd0;
    else if(sum_hist_flag_d3)
        wr_addr_cnt <= wr_addr_cnt + 8'd1;
    else
        wr_addr_cnt <= 8'd0;
end

// hist_rst打一拍
always @(posedge i_clk) begin
    if(!i_rst_n)
        hist_rst <= 1'b0;
    else if((!sum_hist_flag_d3) && sum_hist_flag_d4)
        hist_rst <= 1'b1;
    else
        hist_rst <= 1'b0;
end

// LUT RAM (your ram_dp)
ram_dp #(
    .DATA_WIDTH(8),
    .ADDRESS_WIDTH(8)
) u_image_equal_ram_dp (
    .i_clk    (i_clk),
    .i_data_a (image_equal),
    .i_addr_a (wr_addr_cnt),
    .i_wea    (sum_hist_flag_d3),
    .o_qout_a (),
    .i_data_b (8'd0),
    .i_addr_b (lut_rd_addr_d0),
    .i_web    (1'b0),
    .o_qout_b (hist_out)
);

endmodule