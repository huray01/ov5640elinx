`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 20:24:16
// Design Name:
// Module Name: cmd_exe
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


module cmd_exe(
    //input
    input              clk       ,     //系统时钟，50MHZ
    input              rst_n     ,     //系统复位，低电平有效
    input     [2:0]    led_data  ,     //xz
    output    [2:0]    led            //xz
);

//*****************************************************
//**                    main code
//*****************************************************
assign  led = led_data  ;    //输出xz信号

endmodule