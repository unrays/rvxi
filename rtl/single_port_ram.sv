// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file
    
module single_port_ram #(
    parameter int DATA_WIDTH,
    parameter int DEPTH = 1024
) (
    input  logic        clk_i,
  
  	input  logic 		rst_n_i,
  	input  logic 		en_i,

  	input  logic [DATA_WIDTH-1:0]      addr_i,
  	input  logic [DATA_WIDTH-1:0] 	   wdata_i,
  	input  logic [(DATA_WIDTH/8)-1:0]  wstrb_i, // Write Strobe Input

    output logic [DATA_WIDTH-1:0] rdata_o
);
  	localparam int unsigned ADDR_SHIFT = $clog2(DATA_WIDTH/8);
  
  
  	logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
  	assign rdata_o = mem[addr_i >> ADDR_SHIFT] & {DATA_WIDTH{rst_n_i}};

  
  	logic [DATA_WIDTH-1:0] wstrb_expanded;
  
    for (genvar i = 0; i < $bits(wstrb_i); i++) begin
    	assign wstrb_expanded[i*8 +: 8] = {8{wstrb_i[i]}};
	end
  
    always_ff @(posedge clk_i) begin
      	if (en_i) mem[addr_i >> ADDR_SHIFT] <= (mem[addr_i >> ADDR_SHIFT] & ~wstrb_expanded)
          								 	 | (wdata_i & wstrb_expanded);      
    end
  
endmodule