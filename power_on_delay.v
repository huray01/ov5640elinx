`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-24-2025 15:59:21
// Design Name:
// Module Name: power_on_delay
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


//module power_on_delay(
//    input  wire clk_50M,
//    input  wire reset_n,       // async low-active reset
//    output wire camera_rstn,
//    output wire camera_pwnd,
//    output reg  initial_en
//);
//
//reg [18:0] cnt1;
//reg [15:0] cnt2;
//reg [19:0] cnt3;
//reg        camera_rstn_reg;
//reg        camera_pwnd_reg;
//
//assign camera_rstn = camera_rstn_reg;
//assign camera_pwnd = camera_pwnd_reg;
//
//// 5ms: power-up stable -> PWDN pull down
//always @(posedge clk_50M or negedge reset_n) begin
//    if(!reset_n) begin
//        cnt1            <= 19'd0;
//        camera_pwnd_reg <= 1'b1;
//    end else if(cnt1 < 19'h40000) begin
//        cnt1            <= cnt1 + 1'b1;
//        camera_pwnd_reg <= 1'b1;
//    end else begin
//        camera_pwnd_reg <= 1'b0;
//    end
//end
//
//// 1.3ms: PWDN low -> RESETB pull up
//always @(posedge clk_50M or negedge reset_n) begin
//    if(!reset_n) begin
//        cnt2            <= 16'd0;
//        camera_rstn_reg <= 1'b0;
//    end else if(camera_pwnd_reg) begin
//        cnt2            <= 16'd0;
//        camera_rstn_reg <= 1'b0;
//    end else if(cnt2 < 16'hffff) begin
//        cnt2            <= cnt2 + 1'b1;
//        camera_rstn_reg <= 1'b0;
//    end else begin
//        camera_rstn_reg <= 1'b1;
//    end
//end
//
//// 21ms: RESETB high -> SCCB init enable
//always @(posedge clk_50M or negedge reset_n) begin
//    if(!reset_n) begin
//        cnt3       <= 20'd0;
//        initial_en <= 1'b0;
//    end else if(!camera_rstn_reg) begin
//        cnt3       <= 20'd0;
//        initial_en <= 1'b0;
//    end else if(cnt3 < 20'hfffff) begin
//        cnt3       <= cnt3 + 1'b1;
//        initial_en <= 1'b0;
//    end else begin
//        initial_en <= 1'b1;
//    end
//end
//
//endmodule
module power_on_delay(
    input  wire clk_50M,
    input  wire reset_n,       // external async low-active reset
    output wire camera_rstn,
    output wire camera_pwnd,
    output reg  initial_en
);

// --------------------------------------------------
// 1) reset synchronizer: async assert, sync deassert
// --------------------------------------------------
reg [1:0] rst_sync;
always @(posedge clk_50M or negedge reset_n) begin
    if(!reset_n)
        rst_sync <= 2'b00;
    else
        rst_sync <= {rst_sync[0], 1'b1};
end
wire rst_n_sync = rst_sync[1];

// --------------------------------------------------
// 2) main logic (synchronous reset style)
// --------------------------------------------------
reg [18:0] cnt1;
reg [15:0] cnt2;
reg [19:0] cnt3;
reg        camera_rstn_reg;
reg        camera_pwnd_reg;

assign camera_rstn = camera_rstn_reg;
assign camera_pwnd = camera_pwnd_reg;

// 5ms: power-up stable -> PWDN pull down
always @(posedge clk_50M) begin
    if(!rst_n_sync) begin
        cnt1            <= 19'd0;
        camera_pwnd_reg <= 1'b1;
    end else if(cnt1 < 19'h40000) begin
        cnt1            <= cnt1 + 1'b1;
        camera_pwnd_reg <= 1'b1;
    end else begin
        camera_pwnd_reg <= 1'b0;
    end
end

// 1.3ms: PWDN low -> RESETB pull up
always @(posedge clk_50M) begin
    if(!rst_n_sync) begin
        cnt2            <= 16'd0;
        camera_rstn_reg <= 1'b0;
    end else if(camera_pwnd_reg) begin
        cnt2            <= 16'd0;
        camera_rstn_reg <= 1'b0;
    end else if(cnt2 < 16'hffff) begin
        cnt2            <= cnt2 + 1'b1;
        camera_rstn_reg <= 1'b0;
    end else begin
        camera_rstn_reg <= 1'b1;
    end
end

// 21ms: RESETB high -> SCCB init enable
always @(posedge clk_50M) begin
    if(!rst_n_sync) begin
        cnt3       <= 20'd0;
        initial_en <= 1'b0;
    end else if(!camera_rstn_reg) begin
        cnt3       <= 20'd0;
        initial_en <= 1'b0;
    end else if(cnt3 < 20'hfffff) begin
        cnt3       <= cnt3 + 1'b1;
        initial_en <= 1'b0;
    end else begin
        initial_en <= 1'b1;
    end
end

endmodule