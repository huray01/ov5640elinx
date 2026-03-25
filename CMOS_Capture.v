module CMOS_Capture
(
	// Global Clock
	input				iCLK,			// camera xclk source (e.g. 25MHz)
	input				iRST_N,

	// I2C Initialize Done
	input				Init_Done,		// must be stable in CMOS_PCLK domain (sync outside or inside)

	// Sensor Interface
	output				CMOS_XCLK,		// output to sensor xclk
	input				CMOS_PCLK,		// sensor pixel clock
	input	[7:0]		CMOS_iDATA,		// sensor data
	input				CMOS_VSYNC,		// L: valid frame period (per your original comment)
	input				CMOS_HREF,		// H: valid line period

	// Output Sensor Data
	output	reg			CMOS_oCLK,		// 1/2 PCLK style write clock
	output	reg	[15:0]	CMOS_oDATA,		// 16-bit RGB565
	output	reg			CMOS_VALID,		// data enable
	output	reg	[7:0]	CMOS_FPS_DATA	// fps
);

assign CMOS_XCLK = iCLK;

// -----------------------------------------------------------------------------
// Optional local sync for Init_Done into CMOS_PCLK domain (recommended)
// -----------------------------------------------------------------------------
(* ASYNC_REG = "TRUE" *) reg [1:0] init_done_sync;
wire Init_Done_pclk;

always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N)
		init_done_sync <= 2'b00;
	else
		init_done_sync <= {init_done_sync[0], Init_Done};
end

assign Init_Done_pclk = init_done_sync[1];

// -----------------------------------------------------------------------------
// VSYNC edge detect in CMOS_PCLK domain
// -----------------------------------------------------------------------------
reg mCMOS_VSYNC;
always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N)
		mCMOS_VSYNC <= 1'b1;
	else
		mCMOS_VSYNC <= CMOS_VSYNC;
end

wire CMOS_VSYNC_over = ({mCMOS_VSYNC, CMOS_VSYNC} == 2'b01); // rising edge detect

// -----------------------------------------------------------------------------
// Pack 8-bit sensor bus to 16-bit RGB565
// -----------------------------------------------------------------------------
reg       byte_state;
reg [7:0] Pre_CMOS_iDATA;

always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N) begin
		byte_state      <= 1'b0;
		Pre_CMOS_iDATA  <= 8'd0;
		CMOS_oDATA      <= 16'd0;
	end else begin
		if((~CMOS_VSYNC) && CMOS_HREF) begin
			byte_state <= byte_state + 1'b1;
			case(byte_state)
				1'b0: Pre_CMOS_iDATA <= CMOS_iDATA;
				1'b1: CMOS_oDATA     <= {Pre_CMOS_iDATA, CMOS_iDATA};
			endcase
		end else begin
			byte_state     <= 1'b0;
			Pre_CMOS_iDATA <= 8'd0;
			CMOS_oDATA     <= CMOS_oDATA;
		end
	end
end

// -----------------------------------------------------------------------------
// Wait several frames after init, then assert Frame_valid
// -----------------------------------------------------------------------------
reg [3:0] Frame_Cont;
reg       Frame_valid;

always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N) begin
		Frame_Cont  <= 4'd0;
		Frame_valid <= 1'b0;
	end else if(Init_Done_pclk) begin
		if(CMOS_VSYNC_over) begin
			if(Frame_Cont < 4'd12) begin
				Frame_Cont  <= Frame_Cont + 1'b1;
				Frame_valid <= 1'b0;
			end else begin
				Frame_Cont  <= Frame_Cont;
				Frame_valid <= 1'b1;
			end
		end
	end else begin
		Frame_Cont  <= 4'd0;
		Frame_valid <= 1'b0;
	end
end

// -----------------------------------------------------------------------------
// Output write clock enable logic
// -----------------------------------------------------------------------------
always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N)
		CMOS_oCLK <= 1'b0;
	else if(Frame_valid && byte_state)
		CMOS_oCLK <= ~CMOS_oCLK;
	else
		CMOS_oCLK <= 1'b0;
end

// -----------------------------------------------------------------------------
// Output valid logic
// -----------------------------------------------------------------------------
always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N)
		CMOS_VALID <= 1'b0;
	else if(Frame_valid)
		CMOS_VALID <= ~CMOS_VSYNC;
	else
		CMOS_VALID <= 1'b0;
end

// -----------------------------------------------------------------------------
// FPS calculation MOVED FULLY INTO CMOS_PCLK DOMAIN (remove CDC hazards)
// -----------------------------------------------------------------------------
reg [25:0] delay_cnt;   // count 50_000_000 PCLK cycles window (same as your original)
reg [7:0]  fps_data;

wire delay_2s = (delay_cnt == 26'd50_000_000);

always @(posedge CMOS_PCLK or negedge iRST_N) begin
	if(!iRST_N) begin
		delay_cnt      <= 26'd0;
		fps_data       <= 8'd0;
		CMOS_FPS_DATA  <= 8'd0;
	end else if(Frame_valid) begin
		if(!delay_2s) begin
			delay_cnt <= delay_cnt + 1'b1;
			if(CMOS_VSYNC_over)
				fps_data <= fps_data + 1'b1;
		end else begin
			delay_cnt     <= 26'd0;
			CMOS_FPS_DATA <= (fps_data >> 1); // keep your original behavior
			fps_data      <= 8'd0;
		end
	end else begin
		delay_cnt      <= 26'd0;
		fps_data       <= 8'd0;
		CMOS_FPS_DATA  <= 8'd0;
	end
end

endmodule