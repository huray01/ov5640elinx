`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 11:20:04
// Design Name:
// Module Name: image_mirroring_rom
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


module image_mirroring_rom #(
    parameter DISP_W   = 1280,
    parameter DISP_H   = 960,
    parameter IMG_W    = 120,
    parameter IMG_H    = 160,
    parameter CANVAS_W = 160,
    parameter CANVAS_H = 160,
    parameter BEGIN_X  = (DISP_W - CANVAS_W)/2, // 560
    parameter BEGIN_Y  = (DISP_H - CANVAS_H)/2  // 400
)(
    input  wire        i_clk,
    input  wire        i_rst_n,
    input  wire [1:0]  i_mirror_mode, // 00:水平镜像 01:垂直镜像 10:双镜像 11:原图
    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [10:0] i_x,
    input  wire [10:0] i_y,

    output wire        o_hs,
    output wire        o_vs,
    output wire        o_de,
    output reg         o_ov_valid,   // 与 o_r/g/b 对齐
    output reg  [7:0]  o_r,
    output reg  [7:0]  o_g,
    output reg  [7:0]  o_b
);

    // data latency = 2 cycles (S0->S1->ROMq)
    reg hs_d0, hs_d1;
    reg vs_d0, vs_d1;
    reg de_d0, de_d1;

    assign o_hs = hs_d1;
    assign o_vs = vs_d1;
    assign o_de = de_d1;

    // S0
    reg        s0_in_canvas;
    reg [7:0]  s0_cx;     // 0..159
    reg [7:0]  s0_cy;     // 0..159
    reg [1:0]  s0_mode;

    // S0 -> S1 combinational
    reg [7:0] sx_w, sy_w;
    reg       s1_valid_w;

    always @(*) begin
        // 默认无效
        sx_w = 8'd0;
        sy_w = 8'd0;
        s1_valid_w = 1'b0;

        if (s0_in_canvas) begin
            // 只在图片区域(120x160)有效，画布右侧40列透明
            if ((s0_cx < IMG_W) && (s0_cy < IMG_H)) begin
                s1_valid_w = 1'b1;
                case (s0_mode)
                    2'b00: begin // 水平镜像
                        sx_w = (IMG_W - 1) - s0_cx; // 119-cx
                        sy_w = s0_cy;
                    end
                    2'b01: begin // 垂直镜像
                        sx_w = s0_cx;
                        sy_w = (IMG_H - 1) - s0_cy; // 159-cy
                    end
                    2'b10: begin // 双镜像
                        sx_w = (IMG_W - 1) - s0_cx;
                        sy_w = (IMG_H - 1) - s0_cy;
                    end
                    default: begin // 原图
                        sx_w = s0_cx;
                        sy_w = s0_cy;
                    end
                endcase
            end
        end
    end

    // addr = sy*120 + sx
    // 120 = 64 + 32 + 16 + 8
    wire [14:0] sy_mul_120_w =
        ({7'd0, sy_w} << 6) +
        ({7'd0, sy_w} << 5) +
        ({7'd0, sy_w} << 4) +
        ({7'd0, sy_w} << 3);

    wire [14:0] s1_addr_w = sy_mul_120_w + {8'd0, sx_w[6:0]};

    // S1 regs
    reg        s1_valid;
    reg [14:0] s1_addr;
    reg [14:0] rd_addr;

    // ROM
    wire [23:0] rom_rgb;
    wire [7:0] rom_r = rom_rgb[23:16];
    wire [7:0] rom_g = rom_rgb[15:8];
    wire [7:0] rom_b = rom_rgb[7:0];

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            hs_d0 <= 1'b0; hs_d1 <= 1'b0;
            vs_d0 <= 1'b0; vs_d1 <= 1'b0;
            de_d0 <= 1'b0; de_d1 <= 1'b0;

            s0_in_canvas <= 1'b0;
            s0_cx <= 8'd0;
            s0_cy <= 8'd0;
            s0_mode <= 2'b11;

            s1_valid <= 1'b0;
            s1_addr  <= 15'd0;
            rd_addr  <= 15'd0;

            o_ov_valid <= 1'b0;
            o_r <= 8'd0;
            o_g <= 8'd0;
            o_b <= 8'd0;
        end else begin
            // timing
            hs_d0 <= i_hs; hs_d1 <= hs_d0;
            vs_d0 <= i_vs; vs_d1 <= vs_d0;
            de_d0 <= i_de; de_d1 <= de_d0;

            // S0 capture
            s0_in_canvas <= i_de &&
                            (i_x >= BEGIN_X) && (i_x < BEGIN_X + CANVAS_W) &&
                            (i_y >= BEGIN_Y) && (i_y < BEGIN_Y + CANVAS_H);

            s0_cx <= (i_de && (i_x >= BEGIN_X) && (i_x < BEGIN_X + CANVAS_W)) ? (i_x - BEGIN_X) : 8'd0;
            s0_cy <= (i_de && (i_y >= BEGIN_Y) && (i_y < BEGIN_Y + CANVAS_H)) ? (i_y - BEGIN_Y) : 8'd0;
            s0_mode <= i_mirror_mode;

            // S1
            s1_valid <= s1_valid_w;
            s1_addr  <= s1_addr_w;
            rd_addr  <= s1_addr;

            // output
            o_ov_valid <= s1_valid;
            if(s1_valid) begin
                o_r <= rom_r;
                o_g <= rom_g;
                o_b <= rom_b;
            end else begin
                o_r <= 8'd0;
                o_g <= 8'd0;
                o_b <= 8'd0;
            end
        end
    end

    // depth=19200, width=24, addr=y*120+x
    image_120_160_rom u_img_rom (
        .clock   (i_clk),
        .clken   (1'b1),
        .address (rd_addr),
        .q       (rom_rgb)
    );

endmodule
