`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 14:24:13
// Design Name:
// Module Name: image_rom_gamma_square_para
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


module image_rom_gamma_square_para
(
    input               clka,
    input       [7:0]   addra,
    input               ena,
    output reg  [7:0]   douta
);

reg [7:0] DATA;

// 组合查表
always @(*) begin
    case (addra)
        8'd0   : DATA = 8'd0;
        8'd1   : DATA = 8'd0;
        8'd2   : DATA = 8'd0;
        8'd3   : DATA = 8'd0;
        8'd4   : DATA = 8'd0;
        8'd5   : DATA = 8'd0;
        8'd6   : DATA = 8'd0;
        8'd7   : DATA = 8'd0;
        8'd8   : DATA = 8'd0;
        8'd9   : DATA = 8'd0;
        8'd10  : DATA = 8'd0;
        8'd11  : DATA = 8'd0;
        8'd12  : DATA = 8'd1;
        8'd13  : DATA = 8'd1;
        8'd14  : DATA = 8'd1;
        8'd15  : DATA = 8'd1;
        8'd16  : DATA = 8'd1;
        8'd17  : DATA = 8'd1;
        8'd18  : DATA = 8'd1;
        8'd19  : DATA = 8'd1;
        8'd20  : DATA = 8'd2;
        8'd21  : DATA = 8'd2;
        8'd22  : DATA = 8'd2;
        8'd23  : DATA = 8'd2;
        8'd24  : DATA = 8'd2;
        8'd25  : DATA = 8'd2;
        8'd26  : DATA = 8'd3;
        8'd27  : DATA = 8'd3;
        8'd28  : DATA = 8'd3;
        8'd29  : DATA = 8'd3;
        8'd30  : DATA = 8'd4;
        8'd31  : DATA = 8'd4;
        8'd32  : DATA = 8'd4;
        8'd33  : DATA = 8'd4;
        8'd34  : DATA = 8'd5;
        8'd35  : DATA = 8'd5;
        8'd36  : DATA = 8'd5;
        8'd37  : DATA = 8'd5;
        8'd38  : DATA = 8'd6;
        8'd39  : DATA = 8'd6;
        8'd40  : DATA = 8'd6;
        8'd41  : DATA = 8'd7;
        8'd42  : DATA = 8'd7;
        8'd43  : DATA = 8'd7;
        8'd44  : DATA = 8'd8;
        8'd45  : DATA = 8'd8;
        8'd46  : DATA = 8'd8;
        8'd47  : DATA = 8'd9;
        8'd48  : DATA = 8'd9;
        8'd49  : DATA = 8'd9;
        8'd50  : DATA = 8'd10;
        8'd51  : DATA = 8'd10;
        8'd52  : DATA = 8'd11;
        8'd53  : DATA = 8'd11;
        8'd54  : DATA = 8'd11;
        8'd55  : DATA = 8'd12;
        8'd56  : DATA = 8'd12;
        8'd57  : DATA = 8'd13;
        8'd58  : DATA = 8'd13;
        8'd59  : DATA = 8'd14;
        8'd60  : DATA = 8'd14;
        8'd61  : DATA = 8'd15;
        8'd62  : DATA = 8'd15;
        8'd63  : DATA = 8'd16;
        8'd64  : DATA = 8'd16;
        8'd65  : DATA = 8'd17;
        8'd66  : DATA = 8'd17;
        8'd67  : DATA = 8'd18;
        8'd68  : DATA = 8'd18;
        8'd69  : DATA = 8'd19;
        8'd70  : DATA = 8'd19;
        8'd71  : DATA = 8'd20;
        8'd72  : DATA = 8'd20;
        8'd73  : DATA = 8'd21;
        8'd74  : DATA = 8'd21;
        8'd75  : DATA = 8'd22;
        8'd76  : DATA = 8'd23;
        8'd77  : DATA = 8'd23;
        8'd78  : DATA = 8'd24;
        8'd79  : DATA = 8'd24;
        8'd80  : DATA = 8'd25;
        8'd81  : DATA = 8'd26;
        8'd82  : DATA = 8'd26;
        8'd83  : DATA = 8'd27;
        8'd84  : DATA = 8'd28;
        8'd85  : DATA = 8'd28;
        8'd86  : DATA = 8'd29;
        8'd87  : DATA = 8'd30;
        8'd88  : DATA = 8'd30;
        8'd89  : DATA = 8'd31;
        8'd90  : DATA = 8'd32;
        8'd91  : DATA = 8'd32;
        8'd92  : DATA = 8'd33;
        8'd93  : DATA = 8'd34;
        8'd94  : DATA = 8'd35;
        8'd95  : DATA = 8'd35;
        8'd96  : DATA = 8'd36;
        8'd97  : DATA = 8'd37;
        8'd98  : DATA = 8'd38;
        8'd99  : DATA = 8'd38;
        8'd100 : DATA = 8'd39;
        8'd101 : DATA = 8'd40;
        8'd102 : DATA = 8'd41;
        8'd103 : DATA = 8'd42;
        8'd104 : DATA = 8'd42;
        8'd105 : DATA = 8'd43;
        8'd106 : DATA = 8'd44;
        8'd107 : DATA = 8'd45;
        8'd108 : DATA = 8'd46;
        8'd109 : DATA = 8'd47;
        8'd110 : DATA = 8'd47;
        8'd111 : DATA = 8'd48;
        8'd112 : DATA = 8'd49;
        8'd113 : DATA = 8'd50;
        8'd114 : DATA = 8'd51;
        8'd115 : DATA = 8'd52;
        8'd116 : DATA = 8'd53;
        8'd117 : DATA = 8'd54;
        8'd118 : DATA = 8'd55;
        8'd119 : DATA = 8'd56;
        8'd120 : DATA = 8'd56;
        8'd121 : DATA = 8'd57;
        8'd122 : DATA = 8'd58;
        8'd123 : DATA = 8'd59;
        8'd124 : DATA = 8'd60;
        8'd125 : DATA = 8'd61;
        8'd126 : DATA = 8'd62;
        8'd127 : DATA = 8'd63;
        8'd128 : DATA = 8'd64;
        8'd129 : DATA = 8'd65;
        8'd130 : DATA = 8'd66;
        8'd131 : DATA = 8'd67;
        8'd132 : DATA = 8'd68;
        8'd133 : DATA = 8'd69;
        8'd134 : DATA = 8'd70;
        8'd135 : DATA = 8'd71;
        8'd136 : DATA = 8'd73;
        8'd137 : DATA = 8'd74;
        8'd138 : DATA = 8'd75;
        8'd139 : DATA = 8'd76;
        8'd140 : DATA = 8'd77;
        8'd141 : DATA = 8'd78;
        8'd142 : DATA = 8'd79;
        8'd143 : DATA = 8'd80;
        8'd144 : DATA = 8'd81;
        8'd145 : DATA = 8'd82;
        8'd146 : DATA = 8'd84;
        8'd147 : DATA = 8'd85;
        8'd148 : DATA = 8'd86;
        8'd149 : DATA = 8'd87;
        8'd150 : DATA = 8'd88;
        8'd151 : DATA = 8'd89;
        8'd152 : DATA = 8'd91;
        8'd153 : DATA = 8'd92;
        8'd154 : DATA = 8'd93;
        8'd155 : DATA = 8'd94;
        8'd156 : DATA = 8'd95;
        8'd157 : DATA = 8'd97;
        8'd158 : DATA = 8'd98;
        8'd159 : DATA = 8'd99;
        8'd160 : DATA = 8'd100;
        8'd161 : DATA = 8'd102;
        8'd162 : DATA = 8'd103;
        8'd163 : DATA = 8'd104;
        8'd164 : DATA = 8'd105;
        8'd165 : DATA = 8'd107;
        8'd166 : DATA = 8'd108;
        8'd167 : DATA = 8'd109;
        8'd168 : DATA = 8'd111;
        8'd169 : DATA = 8'd112;
        8'd170 : DATA = 8'd113;
        8'd171 : DATA = 8'd115;
        8'd172 : DATA = 8'd116;
        8'd173 : DATA = 8'd117;
        8'd174 : DATA = 8'd119;
        8'd175 : DATA = 8'd120;
        8'd176 : DATA = 8'd121;
        8'd177 : DATA = 8'd123;
        8'd178 : DATA = 8'd124;
        8'd179 : DATA = 8'd126;
        8'd180 : DATA = 8'd127;
        8'd181 : DATA = 8'd128;
        8'd182 : DATA = 8'd130;
        8'd183 : DATA = 8'd131;
        8'd184 : DATA = 8'd133;
        8'd185 : DATA = 8'd134;
        8'd186 : DATA = 8'd136;
        8'd187 : DATA = 8'd137;
        8'd188 : DATA = 8'd139;
        8'd189 : DATA = 8'd140;
        8'd190 : DATA = 8'd142;
        8'd191 : DATA = 8'd143;
        8'd192 : DATA = 8'd145;
        8'd193 : DATA = 8'd146;
        8'd194 : DATA = 8'd148;
        8'd195 : DATA = 8'd149;
        8'd196 : DATA = 8'd151;
        8'd197 : DATA = 8'd152;
        8'd198 : DATA = 8'd154;
        8'd199 : DATA = 8'd155;
        8'd200 : DATA = 8'd157;
        8'd201 : DATA = 8'd158;
        8'd202 : DATA = 8'd160;
        8'd203 : DATA = 8'd162;
        8'd204 : DATA = 8'd163;
        8'd205 : DATA = 8'd165;
        8'd206 : DATA = 8'd166;
        8'd207 : DATA = 8'd168;
        8'd208 : DATA = 8'd170;
        8'd209 : DATA = 8'd171;
        8'd210 : DATA = 8'd173;
        8'd211 : DATA = 8'd175;
        8'd212 : DATA = 8'd176;
        8'd213 : DATA = 8'd178;
        8'd214 : DATA = 8'd180;
        8'd215 : DATA = 8'd181;
        8'd216 : DATA = 8'd183;
        8'd217 : DATA = 8'd185;
        8'd218 : DATA = 8'd186;
        8'd219 : DATA = 8'd188;
        8'd220 : DATA = 8'd190;
        8'd221 : DATA = 8'd192;
        8'd222 : DATA = 8'd193;
        8'd223 : DATA = 8'd195;
        8'd224 : DATA = 8'd197;
        8'd225 : DATA = 8'd199;
        8'd226 : DATA = 8'd200;
        8'd227 : DATA = 8'd202;
        8'd228 : DATA = 8'd204;
        8'd229 : DATA = 8'd206;
        8'd230 : DATA = 8'd207;
        8'd231 : DATA = 8'd209;
        8'd232 : DATA = 8'd211;
        8'd233 : DATA = 8'd213;
        8'd234 : DATA = 8'd215;
        8'd235 : DATA = 8'd217;
        8'd236 : DATA = 8'd218;
        8'd237 : DATA = 8'd220;
        8'd238 : DATA = 8'd222;
        8'd239 : DATA = 8'd224;
        8'd240 : DATA = 8'd226;
        8'd241 : DATA = 8'd228;
        8'd242 : DATA = 8'd230;
        8'd243 : DATA = 8'd232;
        8'd244 : DATA = 8'd233;
        8'd245 : DATA = 8'd235;
        8'd246 : DATA = 8'd237;
        8'd247 : DATA = 8'd239;
        8'd248 : DATA = 8'd241;
        8'd249 : DATA = 8'd243;
        8'd250 : DATA = 8'd245;
        8'd251 : DATA = 8'd247;
        8'd252 : DATA = 8'd249;
        8'd253 : DATA = 8'd251;
        8'd254 : DATA = 8'd253;
        8'd255 : DATA = 8'd255;
        default: DATA = 8'd0;
    endcase
end

// 同步输出（1拍）
always @(posedge clka) begin
    if (ena)
        douta <= DATA;
end

endmodule