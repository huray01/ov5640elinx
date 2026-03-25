`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 14:19:10
// Design Name:
// Module Name: image_gamma_stream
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


module image_gamma_stream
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

parameter GAMMA_ALGORITHM = "GAMMA_SQRT"; // "GAMMA_SQUARE"

//====================================================
// 同步信号与 ROM 输出做 1 拍对齐（ROM 通常为同步读）
//====================================================
reg hs_d1, vs_d1, en_d1;
always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
        hs_d1 <= 1'b0;
        vs_d1 <= 1'b0;
        en_d1 <= 1'b0;
    end
    else begin
        hs_d1 <= i_hsyn;
        vs_d1 <= i_vsyn;
        en_d1 <= i_en;
    end
end

assign o_hs = hs_d1;
assign o_vs = vs_d1;
assign o_en = en_d1;

//====================================================
// Gamma LUT
//====================================================
generate
    if (GAMMA_ALGORITHM == "GAMMA_SQUARE")
    begin : GEN_GAMMA_SQUARE
        image_rom_gamma_square_para u_i_r
        (
            .clka   (i_clk),
            .addra  (i_r),
            .ena    (1'b1),
            .douta  (o_r)
        );

        image_rom_gamma_square_para u_i_g
        (
            .clka   (i_clk),
            .addra  (i_g),
            .ena    (1'b1),
            .douta  (o_g)
        );

        image_rom_gamma_square_para u_i_b
        (
            .clka   (i_clk),
            .addra  (i_b), 
            .ena    (1'b1),
            .douta  (o_b)
        );
    end
    else // 默认走 GAMMA_SQRT
    begin : GEN_GAMMA_SQRT
        image_rom_gamma_sqrt_para u_i_r
        (
            .clka   (i_clk),
            .addra  (i_r),
            .ena    (1'b1),
            .douta  (o_r)
        );

        image_rom_gamma_sqrt_para u_i_g
        (
            .clka   (i_clk),
            .addra  (i_g),
            .ena    (1'b1),
            .douta  (o_g)
        );

        image_rom_gamma_sqrt_para u_i_b
        (
            .clka   (i_clk),
            .addra  (i_b),   
            .ena    (1'b1),
            .douta  (o_b)
        );
    end
endgenerate

endmodule
