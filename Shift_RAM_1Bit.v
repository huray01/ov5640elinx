`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07-04-2025 20:17:29
// Design Name:
// Module Name: Shift_RAM_1Bit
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


module Shift_RAM_1Bit(
    input clock,
    input clken,
    input pre_frame_href,
    input shiftin,              // 1位输入
    output taps0x,              // 1位输出
    output taps1x               // 1位输出
);

// reg define
reg [2:0] clken_dly;         // 时钟使能延迟寄存器（3位）
reg [9:0] ram_rd_addr;       // RAM读地址（10位，支持0-1023，适配640时最大639）
reg [9:0] ram_rd_addr_d0;    // 读地址延迟1拍
reg [9:0] ram_rd_addr_d1;    // 读地址延迟2拍
reg shiftin_d0;              // 输入数据延迟1拍（1位）
reg shiftin_d1;              // 输入数据延迟2拍（1位）
reg shiftin_d2;              // 输入数据延迟3拍（1位）

//*****************************************************
//** main code
//*****************************************************
parameter	[9:0]	RAM_Length = 10'd1024;

// RAM读地址控制（每行640个数据，地址0-639循环）
always @(posedge clock) begin
    if (pre_frame_href) begin       // 帧有效时
        if (clken) begin            // 使能有效时地址递增
            if (ram_rd_addr == 10'd1023)  // 到达639后归零（9'd639是10位地址的第640个位置）
                ram_rd_addr <= 0;
            else
                ram_rd_addr <= ram_rd_addr + 1'b1;
        end else begin              // 使能无效时地址保持
            ram_rd_addr <= ram_rd_addr;
        end
    end else begin                  // 帧无效时地址归零
        ram_rd_addr <= 0;
    end
end

// 时钟使能信号延迟3拍（移位寄存器实现）
always @(posedge clock) begin
    clken_dly <= {clken_dly[1:0], clken};  // 每次左移一位，新clken接在末尾
end

// RAM读地址延迟2拍（用于生成写地址）
always @(posedge clock) begin
    ram_rd_addr_d0 <= ram_rd_addr;  // 第1拍延迟
    ram_rd_addr_d1 <= ram_rd_addr_d0;  // 第2拍延迟
end

// 输入数据延迟3拍（匹配RAM写入时序）
always @(posedge clock) begin
    shiftin_d0 <= shiftin;          // 第1拍延迟
    shiftin_d1 <= shiftin_d0;       // 第2拍延迟
    shiftin_d2 <= shiftin_d1;       // 第3拍延迟
end

// 存储前一行数据的RAM（单端口RAM，1位宽）
blk_mem_gen u_ram_1024x1_0 (    // 注意实例名格式（原代码可能存在不可见字符）
    .data(shiftin_d2),             // 写入数据（延迟3拍的1位数据）
    .clock(clock),                 // 时钟
    .rdaddress(ram_rd_addr),       // 读地址（当前地址）
    .wraddress(ram_rd_addr_d1),    // 写地址（延迟2拍的地址）
    .wren(clken_dly[2]),           // 写使能（延迟3拍的clken）
    .q(taps0x)                     // 输出前一行数据
);

// 存储前前一行数据的RAM（单端口RAM，1位宽）
blk_mem_gen u_ram_1024x1_1 (    // 注意实例名格式（原代码可能存在不可见字符）
    .data(taps0x),                // 写入数据（前一行数据）
    .clock(clock),                 // 时钟
    .wraddress(ram_rd_addr_d0),    // 写地址（延迟1拍的地址）
    .wren(clken_dly[1]),           // 写使能（延迟2拍的clken）
    .rdaddress(ram_rd_addr),       // 读地址（当前地址）
    .q(taps1x)                     // 输出前前一行数据
);

endmodule
