`timescale 10 ns/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-16-2026 16:25:53
// Design Name:
// Module Name: ram_dp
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


module ram_dp#(
	parameter DATA_WIDTH 	= 8,
	parameter ADDRESS_WIDTH = 8
)(
	input wire 						i_clk,
	
	input wire [DATA_WIDTH-1:0] 	i_data_a,
	input wire [ADDRESS_WIDTH-1:0] 	i_addr_a,
	input wire 						i_wea,	
	output reg [DATA_WIDTH-1:0] 	o_qout_a,	
	
	input wire [DATA_WIDTH-1:0] 	i_data_b,	
	input wire [ADDRESS_WIDTH-1:0] 	i_addr_b,
	input wire 						i_web,
	output reg [DATA_WIDTH-1:0] 	o_qout_b	
);

reg [DATA_WIDTH-1:0] ram[2**ADDRESS_WIDTH-1:0];

//port a
always@(posedge i_clk)
begin
	if(i_wea) 
	begin
		ram[i_addr_a] 	<= i_data_a;
		o_qout_a 		<= i_data_a;
	end
	else 
	begin
		o_qout_a 		<= ram[i_addr_a];
	end 
end 

//port b
always@(posedge i_clk)
begin
	if(i_web) 
	begin
		ram[i_addr_b] 	<= i_data_b;
		o_qout_b 		<= i_data_b;
	end
	else 
	begin
		o_qout_b 		<= ram[i_addr_b];
	end 
end

initial 
begin 
	ram [0  ]='d0;
	ram [1  ]='d0;
	ram [2  ]='d0;
	ram [3  ]='d0;
	ram [4  ]='d0;
	ram [5  ]='d0;
	ram [6  ]='d0;
	ram [7  ]='d0;
	ram [8  ]='d0;
	ram [9  ]='d0;
	ram [10 ]='d0;
	ram [11 ]='d0;
	ram [12 ]='d0;
	ram [13 ]='d0;
	ram [14 ]='d0;
	ram [15 ]='d0;
	ram [16 ]='d0;
	ram [17 ]='d0;
	ram [18 ]='d0;
	ram [19 ]='d0;
	ram [20 ]='d0;
	ram [21 ]='d0;
	ram [22 ]='d0;
	ram [23 ]='d0;
	ram [24 ]='d0;
	ram [25 ]='d0;
	ram [26 ]='d0;
	ram [27 ]='d0;
	ram [28 ]='d0;
	ram [29 ]='d0;
	ram [30 ]='d0;
	ram [31 ]='d0;
	ram [32 ]='d0;
	ram [33 ]='d0;
	ram [34 ]='d0;
	ram [35 ]='d0;
	ram [36 ]='d0;
	ram [37 ]='d0;
	ram [38 ]='d0;
	ram [39 ]='d0;
	ram [40 ]='d0;
	ram [41 ]='d0;
	ram [42 ]='d0;
	ram [43 ]='d0;
	ram [44 ]='d0;
	ram [45 ]='d0;
	ram [46 ]='d0;
	ram [47 ]='d0;
	ram [48 ]='d0;
	ram [49 ]='d0;
	ram [50 ]='d0;
	ram [51 ]='d0;
	ram [52 ]='d0;
	ram [53 ]='d0;
	ram [54 ]='d0;
	ram [55 ]='d0;
	ram [56 ]='d0;
	ram [57 ]='d0;
	ram [58 ]='d0;
	ram [59 ]='d0;
	ram [60 ]='d0;
	ram [61 ]='d0;
	ram [62 ]='d0;
	ram [63 ]='d0;
	ram [64 ]='d0;
	ram [65 ]='d0;
	ram [66 ]='d0;
	ram [67 ]='d0;
	ram [68 ]='d0;
	ram [69 ]='d0;
	ram [70 ]='d0;
	ram [71 ]='d0;
	ram [72 ]='d0;
	ram [73 ]='d0;
	ram [74 ]='d0;
	ram [75 ]='d0;
	ram [76 ]='d0;
	ram [77 ]='d0;
	ram [78 ]='d0;
	ram [79 ]='d0;
	ram [80 ]='d0;
	ram [81 ]='d0;
	ram [82 ]='d0;
	ram [83 ]='d0;
	ram [84 ]='d0;
	ram [85 ]='d0;
	ram [86 ]='d0;
	ram [87 ]='d0;
	ram [88 ]='d0;
	ram [89 ]='d0;
	ram [90 ]='d0;
	ram [91 ]='d0;
	ram [92 ]='d0;
	ram [93 ]='d0;
	ram [94 ]='d0;
	ram [95 ]='d0;
	ram [96 ]='d0;
	ram [97 ]='d0;
	ram [98 ]='d0;
	ram [99 ]='d0;
	ram [100]='d0;
	ram [101]='d0;
	ram [102]='d0;
	ram [103]='d0;
	ram [104]='d0;
	ram [105]='d0;
	ram [106]='d0;
	ram [107]='d0;
	ram [108]='d0;
	ram [109]='d0;
	ram [110]='d0;
	ram [111]='d0;
	ram [112]='d0;
	ram [113]='d0;
	ram [114]='d0;
	ram [115]='d0;
	ram [116]='d0;
	ram [117]='d0;
	ram [118]='d0;
	ram [119]='d0;
	ram [120]='d0;
	ram [121]='d0;
	ram [122]='d0;
	ram [123]='d0;
	ram [124]='d0;
	ram [125]='d0;
	ram [126]='d0;
	ram [127]='d0;
	ram [128]='d0;
	ram [129]='d0;
	ram [130]='d0;
	ram [131]='d0;
	ram [132]='d0;
	ram [133]='d0;
	ram [134]='d0;
	ram [135]='d0;
	ram [136]='d0;
	ram [137]='d0;
	ram [138]='d0;
	ram [139]='d0;
	ram [140]='d0;
	ram [141]='d0;
	ram [142]='d0;
	ram [143]='d0;
	ram [144]='d0;
	ram [145]='d0;
	ram [146]='d0;
	ram [147]='d0;
	ram [148]='d0;
	ram [149]='d0;
	ram [150]='d0;
	ram [151]='d0;
	ram [152]='d0;
	ram [153]='d0;
	ram [154]='d0;
	ram [155]='d0;
	ram [156]='d0;
	ram [157]='d0;
	ram [158]='d0;
	ram [159]='d0;
	ram [160]='d0;
	ram [161]='d0;
	ram [162]='d0;
	ram [163]='d0;
	ram [164]='d0;
	ram [165]='d0;
	ram [166]='d0;
	ram [167]='d0;
	ram [168]='d0;
	ram [169]='d0;
	ram [170]='d0;
	ram [171]='d0;
	ram [172]='d0;
	ram [173]='d0;
	ram [174]='d0;
	ram [175]='d0;
	ram [176]='d0;
	ram [177]='d0;
	ram [178]='d0;
	ram [179]='d0;
	ram [180]='d0;
	ram [181]='d0;
	ram [182]='d0;
	ram [183]='d0;
	ram [184]='d0;
	ram [185]='d0;
	ram [186]='d0;
	ram [187]='d0;
	ram [188]='d0;
	ram [189]='d0;
	ram [190]='d0;
	ram [191]='d0;
	ram [192]='d0;
	ram [193]='d0;
	ram [194]='d0;
	ram [195]='d0;
	ram [196]='d0;
	ram [197]='d0;
	ram [198]='d0;
	ram [199]='d0;
	ram [200]='d0;
	ram [201]='d0;
	ram [202]='d0;
	ram [203]='d0;
	ram [204]='d0;
	ram [205]='d0;
	ram [206]='d0;
	ram [207]='d0;
	ram [208]='d0;
	ram [209]='d0;
	ram [210]='d0;
	ram [211]='d0;
	ram [212]='d0;
	ram [213]='d0;
	ram [214]='d0;
	ram [215]='d0;
	ram [216]='d0;
	ram [217]='d0;
	ram [218]='d0;
	ram [219]='d0;
	ram [220]='d0;
	ram [221]='d0;
	ram [222]='d0;
	ram [223]='d0;
	ram [224]='d0;
	ram [225]='d0;
	ram [226]='d0;
	ram [227]='d0;
	ram [228]='d0;
	ram [229]='d0;
	ram [230]='d0;
	ram [231]='d0;
	ram [232]='d0;
	ram [233]='d0;
	ram [234]='d0;
	ram [235]='d0;
	ram [236]='d0;
	ram [237]='d0;
	ram [238]='d0;
	ram [239]='d0;
	ram [240]='d0;
	ram [241]='d0;
	ram [242]='d0;
	ram [243]='d0;
	ram [244]='d0;
	ram [245]='d0;
	ram [246]='d0;
	ram [247]='d0;
	ram [248]='d0;
	ram [249]='d0;
	ram [250]='d0;
	ram [251]='d0;
	ram [252]='d0;
	ram [253]='d0;
	ram [254]='d0;
	ram [255]='d0;

end

endmodule 
