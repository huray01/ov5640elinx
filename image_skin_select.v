`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-20-2026 10:36:45
// Design Name:
// Module Name: image_skin_select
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


//module image_skin_select
//(
//	input   wire				i_clk,
//	input   wire				i_rst_n,
//
//	input	wire				i_hsyn,
//	input	wire				i_vsyn,
//	input	wire				i_de,
//	input	wire [7:0]			i_r,
//	input	wire [7:0] 			i_g,
//	input	wire [7:0] 			i_b,
//	input	wire [7:0]			i_r_original,
//	input	wire [7:0] 			i_g_original,
//	input	wire [7:0] 			i_b_original,	
//	input	wire [10:0]			i_x_pos,
//	input	wire [10:0] 		i_y_pos,
//	output  reg  [7:0]			o_r,
//	output  reg  [7:0]			o_g,
//	output  reg  [7:0]			o_b	
//);
//parameter  H_ACTIVE 		= 1280; //显示区域宽度                              
//parameter  V_ACTIVE 		= 960;  //显示区域高度
//parameter  R_VALUE			= 8'h00;//显示选框颜色
//parameter  G_VALUE			= 8'h00;//显示选框颜色
//parameter  B_VALUE			= 8'h00;//显示选框颜色
//
//reg  [10:0] 	    h_cnt;
//reg  [10:0] 	    v_cnt;
//reg 				i_vsyn_d;
//
//reg  [10:0] 	    skin_h_min;
//reg  [10:0] 	    skin_h_max;
//reg  [10:0] 	    skin_v_min;
//reg  [10:0] 	    skin_v_max;
//
//reg  [10:0] 	    skin_h_min_d;
//reg  [10:0] 	    skin_h_max_d;
//reg  [10:0] 	    skin_v_min_d;
//reg  [10:0] 	    skin_v_max_d;
//
//
//always@(posedge i_clk ) 
//begin
//	i_vsyn_d <= i_vsyn;
//end
//
////显示区域行计数
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//        h_cnt <= 11'd0;
//    end
//    else if(i_de)
//	begin
//		if(h_cnt == H_ACTIVE - 1'b1)
//			h_cnt <= 11'd0;
//		else 
//			h_cnt <= h_cnt + 11'd1;
//    end
//end
//
////显示区域场计数
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//        v_cnt <= 11'd0;
//    end
//    else if(h_cnt == H_ACTIVE - 1'b1)
//	begin
//		if(v_cnt == V_ACTIVE - 1'b1)
//			v_cnt <= 11'd0;
//		else 
//			v_cnt <= v_cnt + 11'd1;
//    end
//end
//
////查找face H最小值
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//		skin_h_min  <= H_ACTIVE;
//    end
//    else if(~i_vsyn_d & i_vsyn)
//	begin
//    	skin_h_min  <= H_ACTIVE;
//    end	
//    else if(i_r == 8'hff && i_g == 8'hff && i_b == 8'hff && skin_h_min > h_cnt) 
//	begin
//    	skin_h_min  <= h_cnt;
//    end
//end
//
////查找face H最大值
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//		skin_h_max  <= 8'h00;
//    end
//    else if(~i_vsyn_d & i_vsyn)
//	begin
//    	skin_h_max  <= 8'h00;
//    end	
//    else if(i_r == 8'hff && i_g == 8'hff && i_b == 8'hff && skin_h_max < h_cnt) 
//	begin
//    	skin_h_max  <= h_cnt;
//    end
//end
//
////查找face V最小值
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//		skin_v_min  <= V_ACTIVE;
//    end
//    else if(~i_vsyn_d & i_vsyn)
//	begin
//    	skin_v_min  <= V_ACTIVE;
//    end	
//    else if(i_r == 8'hff && i_g == 8'hff && i_b == 8'hff && skin_v_min > v_cnt) 
//	begin
//    	skin_v_min  <= v_cnt;
//    end
//end
//
////查找face V最大值
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//		skin_v_max  <= 8'h00;
//    end
//    else if(~i_vsyn_d & i_vsyn)
//	begin
//    	skin_v_max  <= 8'h00;
//    end	
//    else if(i_r == 8'hff && i_g == 8'hff && i_b == 8'hff && skin_v_max < v_cnt) 
//	begin
//    	skin_v_max  <= v_cnt;
//    end
//end
//
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//		skin_h_min_d <= 'd0;
//		skin_h_max_d <= 'd0;
//		skin_v_min_d <= 'd0;
//		skin_v_max_d <= 'd0;
//    end
//    else if(~i_vsyn & i_vsyn_d)
//	begin
//		skin_h_min_d <= skin_h_min;
//		skin_h_max_d <= skin_h_max;
//		skin_v_min_d <= skin_v_min;
//		skin_v_max_d <= skin_v_max;   	
//    end
//end
//
//always@(posedge i_clk or negedge i_rst_n) 
//begin
//    if(!i_rst_n)
//	begin
//		o_r <= 'd0;
//		o_g <= 'd0;
//		o_b <= 'd0;
//    end
//    // else if((i_x_pos == skin_h_min_d && i_y_pos >= skin_v_min_d && i_y_pos <= skin_v_max_d)||
//			// (i_x_pos == skin_h_max_d && i_y_pos >= skin_v_min_d && i_y_pos <= skin_v_max_d)||
//			// (i_y_pos == skin_v_min_d && i_x_pos >= skin_h_min_d && i_x_pos <= skin_h_max_d)||
//			// (i_y_pos == skin_v_max_d && i_x_pos >= skin_h_min_d && i_x_pos <= skin_h_max_d))
//    else if(((i_x_pos == skin_h_min_d || i_x_pos == skin_h_max_d ) && i_y_pos >= skin_v_min_d && i_y_pos <= skin_v_max_d)||
//			((i_y_pos == skin_v_min_d || i_y_pos == skin_v_max_d ) && i_x_pos >= skin_h_min_d && i_x_pos <= skin_h_max_d))			
//	begin
//		o_r <= R_VALUE;
//		o_g <= G_VALUE;
//		o_b <= B_VALUE;	
//    end
//    else 
//	begin
//		o_r <= i_r_original;
//		o_g <= i_g_original;
//		o_b <= i_b_original;	
//    end	
//end
//
//endmodule

module image_skin_select #(
    parameter H_ACTIVE  = 1280,
    parameter V_ACTIVE  = 960,

    // number of tracked runs per row (resource/perf tradeoff)
    parameter MAX_RUNS  = 128,

    // output box color
    parameter R_VALUE   = 8'h00,
    parameter G_VALUE   = 8'hFF,
    parameter B_VALUE   = 8'h00,

    // candidate filter
    parameter AREA_MIN  = 32'd3000,
    parameter AREA_MAX  = 32'd250000,
    parameter W_MIN     = 11'd30,
    parameter H_MIN     = 11'd30
)(
    input  wire         i_clk,
    input  wire         i_rst_n,

    input  wire         i_hsyn,
    input  wire         i_vsyn,
    input  wire         i_de,

    // binary mask: 8'hFF means foreground(skin)
    input  wire [7:0]   i_mask,

    // original pixel
    input  wire [7:0]   i_r_original,
    input  wire [7:0]   i_g_original,
    input  wire [7:0]   i_b_original,

    // optional external coord (not used internally, kept for compatibility)
    input  wire [10:0]  i_x_pos,
    input  wire [10:0]  i_y_pos,

    output reg          o_hs,
    output reg          o_vs,
    output reg          o_de,
    output reg  [7:0]   o_r,
    output reg  [7:0]   o_g,
    output reg  [7:0]   o_b
);

    // =========================================================
    // 0) Local coordinate generator (timing-friendly, no cross-domain align risk)
    // =========================================================
    reg [10:0] x_cnt, y_cnt;
    reg        de_d;

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            de_d  <= 1'b0;
            x_cnt <= 11'd0;
            y_cnt <= 11'd0;
        end else begin
            de_d <= i_de;

            if(i_de) begin
                if(!de_d) begin
                    // line start
                    x_cnt <= 11'd0;
                end else if(x_cnt == H_ACTIVE-1) begin
                    x_cnt <= 11'd0;
                end else begin
                    x_cnt <= x_cnt + 11'd1;
                end
            end

            // line end detect by de falling edge
            if(de_d && !i_de) begin
                if(y_cnt == V_ACTIVE-1) y_cnt <= 11'd0;
                else                    y_cnt <= y_cnt + 11'd1;
            end

            // frame sync reset (optional strong sync)
            if(i_vsyn) begin
                x_cnt <= 11'd0;
                y_cnt <= 11'd0;
            end
        end
    end

    // =========================================================
    // 1) VS edge detect
    // =========================================================
    reg vs_d;
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) vs_d <= 1'b0;
        else         vs_d <= i_vsyn;
    end
    wire vs_rise = (~vs_d) & i_vsyn; // frame clear
    wire vs_fall = vs_d & (~i_vsyn); // frame latch

    // =========================================================
    // 2) Run extraction (current row)
    // =========================================================
    reg        in_run;
    reg [10:0] run_x_start;
    reg [10:0] run_x_end;
    reg [10:0] run_y;

    reg [7:0]  cur_run_cnt;  // up to MAX_RUNS<=255 recommended

    // current row runs
    reg [10:0] cur_s [0:MAX_RUNS-1];
    reg [10:0] cur_e [0:MAX_RUNS-1];
    reg [10:0] cur_y [0:MAX_RUNS-1];

    // previous row runs
    reg [10:0] prv_s [0:MAX_RUNS-1];
    reg [10:0] prv_e [0:MAX_RUNS-1];
    reg [10:0] prv_y [0:MAX_RUNS-1];
    reg [7:0]  prv_run_cnt;

    // =========================================================
    // 3) Blob table (approx CCL by row overlap)
    //    fixed small table, first overlapped blob wins
    // =========================================================
    localparam MAX_BLOBS = MAX_RUNS;

    reg        blob_valid [0:MAX_BLOBS-1];
    reg [31:0] blob_area  [0:MAX_BLOBS-1];
    reg [10:0] blob_xmin  [0:MAX_BLOBS-1];
    reg [10:0] blob_xmax  [0:MAX_BLOBS-1];
    reg [10:0] blob_ymin  [0:MAX_BLOBS-1];
    reg [10:0] blob_ymax  [0:MAX_BLOBS-1];

    reg [7:0]  blob_cnt;

    integer i;
    integer j;

    // helpers for control
    reg line_end_d;
    wire line_end = de_d && !i_de;

    // temporary vars in sequential process
    reg found_overlap;
    reg [7:0] sel_blob;
    reg [10:0] rs, re, ry;
    reg [10:0] len_run;

    // =========================================================
    // 4) Frame process: build runs + overlap assign to blobs
    // =========================================================
    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            in_run      <= 1'b0;
            run_x_start <= 11'd0;
            run_x_end   <= 11'd0;
            run_y       <= 11'd0;
            cur_run_cnt <= 8'd0;
            prv_run_cnt <= 8'd0;
            blob_cnt    <= 8'd0;
            line_end_d  <= 1'b0;

            for(i=0;i<MAX_RUNS;i=i+1) begin
                cur_s[i] <= 11'd0; cur_e[i] <= 11'd0; cur_y[i] <= 11'd0;
                prv_s[i] <= 11'd0; prv_e[i] <= 11'd0; prv_y[i] <= 11'd0;
            end
            for(i=0;i<MAX_BLOBS;i=i+1) begin
                blob_valid[i] <= 1'b0;
                blob_area[i]  <= 32'd0;
                blob_xmin[i]  <= 11'd0;
                blob_xmax[i]  <= 11'd0;
                blob_ymin[i]  <= 11'd0;
                blob_ymax[i]  <= 11'd0;
            end
        end else begin
            line_end_d <= line_end;

            // frame clear
            if(vs_rise) begin
                in_run      <= 1'b0;
                cur_run_cnt <= 8'd0;
                prv_run_cnt <= 8'd0;
                blob_cnt    <= 8'd0;

                for(i=0;i<MAX_BLOBS;i=i+1) begin
                    blob_valid[i] <= 1'b0;
                    blob_area[i]  <= 32'd0;
                    blob_xmin[i]  <= 11'd0;
                    blob_xmax[i]  <= 11'd0;
                    blob_ymin[i]  <= 11'd0;
                    blob_ymax[i]  <= 11'd0;
                end
            end

            // collect runs during active video
            if(i_de) begin
                if(i_mask == 8'hFF) begin
                    if(!in_run) begin
                        in_run      <= 1'b1;
                        run_x_start <= x_cnt;
                        run_y       <= y_cnt;
                    end
                    run_x_end <= x_cnt;
                end else begin
                    // close run
                    if(in_run) begin
                        in_run <= 1'b0;
                        if(cur_run_cnt < MAX_RUNS) begin
                            cur_s[cur_run_cnt] <= run_x_start;
                            cur_e[cur_run_cnt] <= run_x_end;
                            cur_y[cur_run_cnt] <= run_y;
                            cur_run_cnt        <= cur_run_cnt + 8'd1;
                        end
                    end
                end
            end

            // if line ends while in run -> close it
            if(line_end) begin
                if(in_run) begin
                    in_run <= 1'b0;
                    if(cur_run_cnt < MAX_RUNS) begin
                        cur_s[cur_run_cnt] <= run_x_start;
                        cur_e[cur_run_cnt] <= run_x_end;
                        cur_y[cur_run_cnt] <= run_y;
                        cur_run_cnt        <= cur_run_cnt + 8'd1;
                    end
                end
            end

            // one cycle after line_end: process current runs against previous row
            if(line_end_d) begin
                for(i=0;i<MAX_RUNS;i=i+1) begin
                    if(i < cur_run_cnt) begin
                        rs = cur_s[i];
                        re = cur_e[i];
                        ry = cur_y[i];
                        len_run = (re - rs + 11'd1);

                        found_overlap = 1'b0;
                        sel_blob      = 8'd0;

                        // find overlap with prev row runs, pick first matched blob
                        for(j=0;j<MAX_RUNS;j=j+1) begin
                            if((j < prv_run_cnt) && (prv_y[j] + 11'd1 == ry)) begin
                                // interval overlap: !(re < ps || rs > pe)
                                if(!(re < prv_s[j] || rs > prv_e[j])) begin
                                    // find blob by prev run's owning bbox match (approx):
                                    // choose first blob whose y-range includes prev row and x-range overlaps prev run
                                    integer k;
                                    for(k=0;k<MAX_BLOBS;k=k+1) begin
                                        if(blob_valid[k]) begin
                                            if((prv_y[j] >= blob_ymin[k]) && (prv_y[j] <= blob_ymax[k]) &&
                                               !(prv_e[j] < blob_xmin[k] || prv_s[j] > blob_xmax[k])) begin
                                                if(!found_overlap) begin
                                                    found_overlap = 1'b1;
                                                    sel_blob      = k[7:0];
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end

                        if(found_overlap) begin
                            // update selected blob
                            blob_area[sel_blob] <= blob_area[sel_blob] + len_run;
                            if(rs < blob_xmin[sel_blob]) blob_xmin[sel_blob] <= rs;
                            if(re > blob_xmax[sel_blob]) blob_xmax[sel_blob] <= re;
                            if(ry < blob_ymin[sel_blob]) blob_ymin[sel_blob] <= ry;
                            if(ry > blob_ymax[sel_blob]) blob_ymax[sel_blob] <= ry;
                        end else begin
                            // create new blob if space
                            if(blob_cnt < MAX_BLOBS) begin
                                blob_valid[blob_cnt] <= 1'b1;
                                blob_area [blob_cnt] <= len_run;
                                blob_xmin [blob_cnt] <= rs;
                                blob_xmax [blob_cnt] <= re;
                                blob_ymin [blob_cnt] <= ry;
                                blob_ymax [blob_cnt] <= ry;
                                blob_cnt             <= blob_cnt + 8'd1;
                            end
                        end
                    end
                end

                // current row -> previous row
                prv_run_cnt <= cur_run_cnt;
                for(i=0;i<MAX_RUNS;i=i+1) begin
                    if(i < cur_run_cnt) begin
                        prv_s[i] <= cur_s[i];
                        prv_e[i] <= cur_e[i];
                        prv_y[i] <= cur_y[i];
                    end else begin
                        prv_s[i] <= 11'd0;
                        prv_e[i] <= 11'd0;
                        prv_y[i] <= 11'd0;
                    end
                end

                // clear current row runs
                cur_run_cnt <= 8'd0;
                for(i=0;i<MAX_RUNS;i=i+1) begin
                    cur_s[i] <= 11'd0;
                    cur_e[i] <= 11'd0;
                    cur_y[i] <= 11'd0;
                end
            end
        end
    end

    // =========================================================
    // 5) Select max blob at frame end + filter + low-pass
    // =========================================================
    reg [7:0]  best_id;
    reg [31:0] best_area;

    reg [10:0] cand_xmin, cand_xmax, cand_ymin, cand_ymax;
    reg [10:0] cand_w, cand_h;
    reg        cand_valid;

    reg [10:0] box_xmin, box_xmax, box_ymin, box_ymax;
    reg        box_valid;

    reg ratio_ok;
    always @(*) begin
        // ratio in [0.75,1.6]
        ratio_ok = ( ( {1'b0,cand_w} << 2 ) >= ( {1'b0,cand_h} + ({1'b0,cand_h}<<1) ) ) &&
                   ( ( {1'b0,cand_w} + ({1'b0,cand_w}<<2) ) <= ( {1'b0,cand_h}<<3 ) );
    end

    function [10:0] lp4;
        input [10:0] oldv;
        input [10:0] newv;
        begin
            lp4 = ((oldv<<1) + oldv + newv) >> 2; // 3/4 old + 1/4 new
        end
    endfunction

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            best_id    <= 8'd0;
            best_area  <= 32'd0;

            cand_xmin  <= 11'd0; cand_xmax <= 11'd0;
            cand_ymin  <= 11'd0; cand_ymax <= 11'd0;
            cand_w     <= 11'd0; cand_h    <= 11'd0;
            cand_valid <= 1'b0;

            box_xmin   <= 11'd0; box_xmax  <= 11'd0;
            box_ymin   <= 11'd0; box_ymax  <= 11'd0;
            box_valid  <= 1'b0;
        end else if(vs_fall) begin
            // find max blob
            best_id   <= 8'd0;
            best_area <= 32'd0;
            for(i=0;i<MAX_BLOBS;i=i+1) begin
                if(blob_valid[i] && (blob_area[i] > best_area)) begin
                    best_area <= blob_area[i];
                    best_id   <= i[7:0];
                end
            end

            // latch candidate from best_id (one-frame approximation acceptable)
            cand_xmin <= blob_xmin[best_id];
            cand_xmax <= blob_xmax[best_id];
            cand_ymin <= blob_ymin[best_id];
            cand_ymax <= blob_ymax[best_id];
            cand_w    <= blob_xmax[best_id] - blob_xmin[best_id] + 11'd1;
            cand_h    <= blob_ymax[best_id] - blob_ymin[best_id] + 11'd1;

            cand_valid <= blob_valid[best_id] &&
                          (blob_area[best_id] >= AREA_MIN) &&
                          (blob_area[best_id] <= AREA_MAX) &&
                          ((blob_xmax[best_id]-blob_xmin[best_id]+11'd1) >= W_MIN) &&
                          ((blob_ymax[best_id]-blob_ymin[best_id]+11'd1) >= H_MIN);

            if(cand_valid && ratio_ok) begin
                if(box_valid) begin
                    box_xmin <= lp4(box_xmin, cand_xmin);
                    box_xmax <= lp4(box_xmax, cand_xmax);
                    box_ymin <= lp4(box_ymin, cand_ymin);
                    box_ymax <= lp4(box_ymax, cand_ymax);
                end else begin
                    box_xmin <= cand_xmin;
                    box_xmax <= cand_xmax;
                    box_ymin <= cand_ymin;
                    box_ymax <= cand_ymax;
                end
                box_valid <= 1'b1;
            end else begin
                box_valid <= 1'b0;
            end
        end
    end

    // =========================================================
    // 6) Timing-friendly draw pipeline (2-stage compare)
    // =========================================================
    reg [10:0] x0, y0;
    reg [7:0]  r0, g0, b0;
    reg        hs0, vs0, de0;

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            x0<=0; y0<=0; r0<=0; g0<=0; b0<=0; hs0<=0; vs0<=0; de0<=0;
        end else begin
            x0  <= x_cnt;
            y0  <= y_cnt;
            r0  <= i_r_original;
            g0  <= i_g_original;
            b0  <= i_b_original;
            hs0 <= i_hsyn;
            vs0 <= i_vsyn;
            de0 <= i_de;
        end
    end

    reg in_y_s1, in_x_s1;
    reg eq_xmin_s1, eq_xmax_s1, eq_ymin_s1, eq_ymax_s1;
    reg [7:0] r1, g1, b1;
    reg hs1, vs1, de1;

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            in_y_s1<=0; in_x_s1<=0;
            eq_xmin_s1<=0; eq_xmax_s1<=0; eq_ymin_s1<=0; eq_ymax_s1<=0;
            r1<=0; g1<=0; b1<=0; hs1<=0; vs1<=0; de1<=0;
        end else begin
            in_y_s1    <= (y0 >= box_ymin) && (y0 <= box_ymax);
            in_x_s1    <= (x0 >= box_xmin) && (x0 <= box_xmax);
            eq_xmin_s1 <= (x0 == box_xmin);
            eq_xmax_s1 <= (x0 == box_xmax);
            eq_ymin_s1 <= (y0 == box_ymin);
            eq_ymax_s1 <= (y0 == box_ymax);

            r1<=r0; g1<=g0; b1<=b0;
            hs1<=hs0; vs1<=vs0; de1<=de0;
        end
    end

    wire on_box = box_valid &&
                 (((eq_xmin_s1 || eq_xmax_s1) && in_y_s1) ||
                  ((eq_ymin_s1 || eq_ymax_s1) && in_x_s1));

    always @(posedge i_clk or negedge i_rst_n) begin
        if(!i_rst_n) begin
            o_hs<=0; o_vs<=0; o_de<=0;
            o_r<=0;  o_g<=0;  o_b<=0;
        end else begin
            o_hs <= hs1;
            o_vs <= vs1;
            o_de <= de1;

            if(de1 && on_box) begin
                o_r <= R_VALUE;
                o_g <= G_VALUE;
                o_b <= B_VALUE;
            end else begin
                o_r <= r1;
                o_g <= g1;
                o_b <= b1;
            end
        end
    end

endmodule