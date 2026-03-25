`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-14-2026 15:25:29
// Design Name:
// Module Name: image_rotating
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

module image_rotating #(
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
    input  wire [1:0]  i_rot_mode,  // 00:-90, 01:+90, 10:180, 11:0
    input  wire        i_hs,
    input  wire        i_vs,
    input  wire        i_de,
    input  wire [10:0] i_x,
    input  wire [10:0] i_y,

    output wire        o_hs,
    output wire        o_vs,
    output wire        o_de,
    output reg         o_ov_valid,  // aligned with o_r/g/b
    output reg  [7:0]  o_r,
    output reg  [7:0]  o_g,
    output reg  [7:0]  o_b
);

    // -----------------------------
    // Sync pass-through delay
    // data latency = 3 cycles
    // -----------------------------
    reg hs_d0, hs_d1, hs_d2;
    reg vs_d0, vs_d1, vs_d2;
    reg de_d0, de_d1, de_d2;

    assign o_hs = hs_d2;
    assign o_vs = vs_d2;
    assign o_de = de_d2;

    // -----------------------------
    // S0 registers
    // -----------------------------
    reg        s0_in_canvas;
    reg [7:0]  s0_cx;     // 0..159
    reg [7:0]  s0_cy;     // 0..159
    reg [1:0]  s0_rot;

    // -----------------------------
    // Combinational mapping from S0 -> S1
    // -----------------------------
    wire signed [9:0] u_w = $signed({1'b0,s0_cx}) - 10'sd80;  // [-80,79]
    wire signed [9:0] v_w = $signed({1'b0,s0_cy}) - 10'sd80;  // [-80,79]

    reg signed [9:0] x0_w, y0_w;
    always @(*) begin
        case (s0_rot)
            2'b11: begin // 0бу
                x0_w =  u_w;
                y0_w =  v_w;
            end
            2'b10: begin // 180бу
                x0_w = -u_w;
                y0_w = -v_w;
            end
            2'b01: begin // +90бу (cw)
                x0_w =  v_w;
                y0_w = -u_w;
            end
            default: begin // 00: -90бу (ccw)
                x0_w = -v_w;
                y0_w =  u_w;
            end
        endcase
    end

    wire signed [9:0] sx_w = x0_w + 10'sd60;  // valid 0..119
    wire signed [9:0] sy_w = y0_w + 10'sd80;  // valid 0..159

    wire s1_valid_w = s0_in_canvas &&
                      (sx_w >= 10'sd0)   && (sx_w < 10'sd120) &&
                      (sy_w >= 10'sd0)   && (sy_w < 10'sd160);

    // addr = sy*120 + sx = sy*(64+32+16+8)+sx
    wire [14:0] sy_mul_120_w =
        ({7'd0, sy_w[7:0]} << 6) +
        ({7'd0, sy_w[7:0]} << 5) +
        ({7'd0, sy_w[7:0]} << 4) +
        ({7'd0, sy_w[7:0]} << 3);

    wire [14:0] s1_addr_w = sy_mul_120_w + {8'd0, sx_w[6:0]};

    // -----------------------------
    // S1 registers
    // -----------------------------
    reg        s1_valid;
    reg [14:0] s1_addr;

    // -----------------------------
    // ROM (1-cycle synchronous read)
    // -----------------------------
    reg  [14:0] rd_addr;
    wire [23:0] rom_rgb;
    wire [7:0]  rom_r = rom_rgb[23:16];
    wire [7:0]  rom_g = rom_rgb[15:8];
    wire [7:0]  rom_b = rom_rgb[7:0];

    // -----------------------------
    // S2 registers (align ROM output)
    // -----------------------------
    reg s2_valid;

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            // sync
            hs_d0 <= 1'b0; hs_d1 <= 1'b0; hs_d2 <= 1'b0;
            vs_d0 <= 1'b0; vs_d1 <= 1'b0; vs_d2 <= 1'b0;
            de_d0 <= 1'b0; de_d1 <= 1'b0; de_d2 <= 1'b0;

            // s0
            s0_in_canvas <= 1'b0;
            s0_cx <= 8'd0;
            s0_cy <= 8'd0;
            s0_rot <= 2'b11;

            // s1
            s1_valid <= 1'b0;
            s1_addr  <= 15'd0;

            // rom
            rd_addr <= 15'd0;

            // s2/output
            s2_valid   <= 1'b0;
            o_ov_valid <= 1'b0;
            o_r <= 8'd0;
            o_g <= 8'd0;
            o_b <= 8'd0;
        end else begin
            // timing pipeline
            hs_d0 <= i_hs; hs_d1 <= hs_d0; hs_d2 <= hs_d1;
            vs_d0 <= i_vs; vs_d1 <= vs_d0; vs_d2 <= vs_d1;
            de_d0 <= i_de; de_d1 <= de_d0; de_d2 <= de_d1;

            // -------- S0: capture current pixel info --------
            s0_in_canvas <= i_de &&
                            (i_x >= BEGIN_X) && (i_x < BEGIN_X + CANVAS_W) &&
                            (i_y >= BEGIN_Y) && (i_y < BEGIN_Y + CANVAS_H);

            s0_cx <= (i_de && (i_x >= BEGIN_X) && (i_x < BEGIN_X + CANVAS_W)) ? (i_x - BEGIN_X) : 8'd0;
            s0_cy <= (i_de && (i_y >= BEGIN_Y) && (i_y < BEGIN_Y + CANVAS_H)) ? (i_y - BEGIN_Y) : 8'd0;
            s0_rot <= i_rot_mode;

            // -------- S1: register computed mapping --------
            s1_valid <= s1_valid_w;
            s1_addr  <= s1_addr_w;

            // feed ROM address from S1 regs (stable, timing-friendly)
            rd_addr <= s1_addr;

            // -------- S2: ROM q aligned with s1_valid --------
            s2_valid   <= s1_valid;
            o_ov_valid <= s2_valid;

            if(s2_valid) begin
                o_r <= rom_r;
                o_g <= rom_g;
                o_b <= rom_b;
            end
        end
    end

    // ROM IP
    // Must be: depth=19200, width=24, addr order y*120+x
    image_120_160_rom u_img_rom (
        .clock   (i_clk),
        .clken   (1'b1),
        .address (rd_addr),
        .q       (rom_rgb)
    );

endmodule