// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module register #(
  	parameter int unsigned WIDTH
) (
  	input  logic clk_i,

  	input  logic rst_n_i,
  	input  logic en_i,
  
  	input  logic [WIDTH-1:0] data_i,
  	output logic [WIDTH-1:0] data_o
);
  	initial
      	if (WIDTH <= 0) $fatal(1, "WIDTH must be greater than 0");
      	
  	for (genvar i = 0; i < WIDTH; i++) begin : gen_dffs
    	d_flip_flop u_dff (
            .clk_i(clk_i),
          
          	.rst_n_i(rst_n_i),
          	.en_i(en_i),
          
        	.d_i(data_i[i]),
          	.q_o(data_o[i])
      	);
	end
    
endmodule