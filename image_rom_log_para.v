`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 13:32:18
// Design Name:
// Module Name: image_rom_log_para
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

module image_rom_log_para
(
    input               clka,
    input       [7:0]   addra,
    input               ena,
    output reg  [7:0]   douta
);

reg [7:0] lut_q;

// 组合查表
always @(*) begin
    case(addra)
        8'd0   : lut_q = 8'd0;
        8'd1   : lut_q = 8'd28;
        8'd2   : lut_q = 8'd44;
        8'd3   : lut_q = 8'd55;
        8'd4   : lut_q = 8'd64;
        8'd5   : lut_q = 8'd72;
        8'd6   : lut_q = 8'd78;
        8'd7   : lut_q = 8'd83;
        8'd8   : lut_q = 8'd88;
        8'd9   : lut_q = 8'd92;
        8'd10  : lut_q = 8'd96;
        8'd11  : lut_q = 8'd99;
        8'd12  : lut_q = 8'd103;
        8'd13  : lut_q = 8'd106;
        8'd14  : lut_q = 8'd108;
        8'd15  : lut_q = 8'd111;
        8'd16  : lut_q = 8'd113;
        8'd17  : lut_q = 8'd116;
        8'd18  : lut_q = 8'd118;
        8'd19  : lut_q = 8'd120;
        8'd20  : lut_q = 8'd122;
        8'd21  : lut_q = 8'd124;
        8'd22  : lut_q = 8'd125;
        8'd23  : lut_q = 8'd127;
        8'd24  : lut_q = 8'd129;
        8'd25  : lut_q = 8'd130;
        8'd26  : lut_q = 8'd132;
        8'd27  : lut_q = 8'd133;
        8'd28  : lut_q = 8'd135;
        8'd29  : lut_q = 8'd136;
        8'd30  : lut_q = 8'd137;
        8'd31  : lut_q = 8'd139;
        8'd32  : lut_q = 8'd140;
        8'd33  : lut_q = 8'd141;
        8'd34  : lut_q = 8'd142;
        8'd35  : lut_q = 8'd143;
        8'd36  : lut_q = 8'd144;
        8'd37  : lut_q = 8'd146;
        8'd38  : lut_q = 8'd147;
        8'd39  : lut_q = 8'd148;
        8'd40  : lut_q = 8'd149;
        8'd41  : lut_q = 8'd150;
        8'd42  : lut_q = 8'd150;
        8'd43  : lut_q = 8'd151;
        8'd44  : lut_q = 8'd152;
        8'd45  : lut_q = 8'd153;
        8'd46  : lut_q = 8'd154;
        8'd47  : lut_q = 8'd155;
        8'd48  : lut_q = 8'd156;
        8'd49  : lut_q = 8'd156;
        8'd50  : lut_q = 8'd157;
        8'd51  : lut_q = 8'd158;
        8'd52  : lut_q = 8'd159;
        8'd53  : lut_q = 8'd160;
        8'd54  : lut_q = 8'd160;
        8'd55  : lut_q = 8'd161;
        8'd56  : lut_q = 8'd162;
        8'd57  : lut_q = 8'd162;
        8'd58  : lut_q = 8'd163;
        8'd59  : lut_q = 8'd164;
        8'd60  : lut_q = 8'd164;
        8'd61  : lut_q = 8'd165;
        8'd62  : lut_q = 8'd166;
        8'd63  : lut_q = 8'd166;
        8'd64  : lut_q = 8'd167;
        8'd65  : lut_q = 8'd168;
        8'd66  : lut_q = 8'd168;
        8'd67  : lut_q = 8'd169;
        8'd68  : lut_q = 8'd169;
        8'd69  : lut_q = 8'd170;
        8'd70  : lut_q = 8'd171;
        8'd71  : lut_q = 8'd171;
        8'd72  : lut_q = 8'd172;
        8'd73  : lut_q = 8'd172;
        8'd74  : lut_q = 8'd173;
        8'd75  : lut_q = 8'd173;
        8'd76  : lut_q = 8'd174;
        8'd77  : lut_q = 8'd174;
        8'd78  : lut_q = 8'd175;
        8'd79  : lut_q = 8'd175;
        8'd80  : lut_q = 8'd176;
        8'd81  : lut_q = 8'd176;
        8'd82  : lut_q = 8'd177;
        8'd83  : lut_q = 8'd177;
        8'd84  : lut_q = 8'd178;
        8'd85  : lut_q = 8'd178;
        8'd86  : lut_q = 8'd179;
        8'd87  : lut_q = 8'd179;
        8'd88  : lut_q = 8'd180;
        8'd89  : lut_q = 8'd180;
        8'd90  : lut_q = 8'd180;
        8'd91  : lut_q = 8'd181;
        8'd92  : lut_q = 8'd181;
        8'd93  : lut_q = 8'd182;
        8'd94  : lut_q = 8'd182;
        8'd95  : lut_q = 8'd183;
        8'd96  : lut_q = 8'd183;
        8'd97  : lut_q = 8'd183;
        8'd98  : lut_q = 8'd184;
        8'd99  : lut_q = 8'd184;
        8'd100 : lut_q = 8'd185;
        8'd101 : lut_q = 8'd185;
        8'd102 : lut_q = 8'd185;
        8'd103 : lut_q = 8'd186;
        8'd104 : lut_q = 8'd186;
        8'd105 : lut_q = 8'd187;
        8'd106 : lut_q = 8'd187;
        8'd107 : lut_q = 8'd187;
        8'd108 : lut_q = 8'd188;
        8'd109 : lut_q = 8'd188;
        8'd110 : lut_q = 8'd188;
        8'd111 : lut_q = 8'd189;
        8'd112 : lut_q = 8'd189;
        8'd113 : lut_q = 8'd189;
        8'd114 : lut_q = 8'd190;
        8'd115 : lut_q = 8'd190;
        8'd116 : lut_q = 8'd190;
        8'd117 : lut_q = 8'd191;
        8'd118 : lut_q = 8'd191;
        8'd119 : lut_q = 8'd191;
        8'd120 : lut_q = 8'd192;
        8'd121 : lut_q = 8'd192;
        8'd122 : lut_q = 8'd192;
        8'd123 : lut_q = 8'd193;
        8'd124 : lut_q = 8'd193;
        8'd125 : lut_q = 8'd193;
        8'd126 : lut_q = 8'd194;
        8'd127 : lut_q = 8'd194;
        8'd128 : lut_q = 8'd194;
        8'd129 : lut_q = 8'd195;
        8'd130 : lut_q = 8'd195;
        8'd131 : lut_q = 8'd195;
        8'd132 : lut_q = 8'd196;
        8'd133 : lut_q = 8'd196;
        8'd134 : lut_q = 8'd196;
        8'd135 : lut_q = 8'd197;
        8'd136 : lut_q = 8'd197;
        8'd137 : lut_q = 8'd197;
        8'd138 : lut_q = 8'd197;
        8'd139 : lut_q = 8'd198;
        8'd140 : lut_q = 8'd198;
        8'd141 : lut_q = 8'd198;
        8'd142 : lut_q = 8'd199;
        8'd143 : lut_q = 8'd199;
        8'd144 : lut_q = 8'd199;
        8'd145 : lut_q = 8'd199;
        8'd146 : lut_q = 8'd200;
        8'd147 : lut_q = 8'd200;
        8'd148 : lut_q = 8'd200;
        8'd149 : lut_q = 8'd200;
        8'd150 : lut_q = 8'd201;
        8'd151 : lut_q = 8'd201;
        8'd152 : lut_q = 8'd201;
        8'd153 : lut_q = 8'd201;
        8'd154 : lut_q = 8'd202;
        8'd155 : lut_q = 8'd202;
        8'd156 : lut_q = 8'd202;
        8'd157 : lut_q = 8'd203;
        8'd158 : lut_q = 8'd203;
        8'd159 : lut_q = 8'd203;
        8'd160 : lut_q = 8'd203;
        8'd161 : lut_q = 8'd204;
        8'd162 : lut_q = 8'd204;
        8'd163 : lut_q = 8'd204;
        8'd164 : lut_q = 8'd204;
        8'd165 : lut_q = 8'd204;
        8'd166 : lut_q = 8'd205;
        8'd167 : lut_q = 8'd205;
        8'd168 : lut_q = 8'd205;
        8'd169 : lut_q = 8'd205;
        8'd170 : lut_q = 8'd206;
        8'd171 : lut_q = 8'd206;
        8'd172 : lut_q = 8'd206;
        8'd173 : lut_q = 8'd206;
        8'd174 : lut_q = 8'd207;
        8'd175 : lut_q = 8'd207;
        8'd176 : lut_q = 8'd207;
        8'd177 : lut_q = 8'd207;
        8'd178 : lut_q = 8'd207;
        8'd179 : lut_q = 8'd208;
        8'd180 : lut_q = 8'd208;
        8'd181 : lut_q = 8'd208;
        8'd182 : lut_q = 8'd208;
        8'd183 : lut_q = 8'd209;
        8'd184 : lut_q = 8'd209;
        8'd185 : lut_q = 8'd209;
        8'd186 : lut_q = 8'd209;
        8'd187 : lut_q = 8'd209;
        8'd188 : lut_q = 8'd210;
        8'd189 : lut_q = 8'd210;
        8'd190 : lut_q = 8'd210;
        8'd191 : lut_q = 8'd210;
        8'd192 : lut_q = 8'd211;
        8'd193 : lut_q = 8'd211;
        8'd194 : lut_q = 8'd211;
        8'd195 : lut_q = 8'd211;
        8'd196 : lut_q = 8'd211;
        8'd197 : lut_q = 8'd212;
        8'd198 : lut_q = 8'd212;
        8'd199 : lut_q = 8'd212;
        8'd200 : lut_q = 8'd212;
        8'd201 : lut_q = 8'd212;
        8'd202 : lut_q = 8'd213;
        8'd203 : lut_q = 8'd213;
        8'd204 : lut_q = 8'd213;
        8'd205 : lut_q = 8'd213;
        8'd206 : lut_q = 8'd213;
        8'd207 : lut_q = 8'd214;
        8'd208 : lut_q = 8'd214;
        8'd209 : lut_q = 8'd214;
        8'd210 : lut_q = 8'd214;
        8'd211 : lut_q = 8'd214;
        8'd212 : lut_q = 8'd214;
        8'd213 : lut_q = 8'd215;
        8'd214 : lut_q = 8'd215;
        8'd215 : lut_q = 8'd215;
        8'd216 : lut_q = 8'd215;
        8'd217 : lut_q = 8'd215;
        8'd218 : lut_q = 8'd216;
        8'd219 : lut_q = 8'd216;
        8'd220 : lut_q = 8'd216;
        8'd221 : lut_q = 8'd216;
        8'd222 : lut_q = 8'd216;
        8'd223 : lut_q = 8'd216;
        8'd224 : lut_q = 8'd217;
        8'd225 : lut_q = 8'd217;
        8'd226 : lut_q = 8'd217;
        8'd227 : lut_q = 8'd217;
        8'd228 : lut_q = 8'd217;
        8'd229 : lut_q = 8'd218;
        8'd230 : lut_q = 8'd218;
        8'd231 : lut_q = 8'd218;
        8'd232 : lut_q = 8'd218;
        8'd233 : lut_q = 8'd218;
        8'd234 : lut_q = 8'd218;
        8'd235 : lut_q = 8'd219;
        8'd236 : lut_q = 8'd219;
        8'd237 : lut_q = 8'd219;
        8'd238 : lut_q = 8'd219;
        8'd239 : lut_q = 8'd219;
        8'd240 : lut_q = 8'd219;
        8'd241 : lut_q = 8'd220;
        8'd242 : lut_q = 8'd220;
        8'd243 : lut_q = 8'd220;
        8'd244 : lut_q = 8'd220;
        8'd245 : lut_q = 8'd220;
        8'd246 : lut_q = 8'd220;
        8'd247 : lut_q = 8'd221;
        8'd248 : lut_q = 8'd221;
        8'd249 : lut_q = 8'd221;
        8'd250 : lut_q = 8'd221;
        8'd251 : lut_q = 8'd221;
        8'd252 : lut_q = 8'd221;
        8'd253 : lut_q = 8'd221;
        8'd254 : lut_q = 8'd222;
        8'd255 : lut_q = 8'd222;
        default: lut_q = 8'd0;
    endcase
end

// 同步一拍输出
always @(posedge clka) begin
    if(ena)
        douta <= lut_q;
    else
        douta <= 8'd0;
end

endmodule
