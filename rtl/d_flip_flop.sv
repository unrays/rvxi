// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module d_flip_flop (
	input  logic en_i,
  	input  logic rst_n_i,
  
	input  logic clk_i,
  
  	input  logic d_i,
  	output logic q_o
);
  
    always_ff @(posedge clk_i or negedge rst_n_i) begin
    	if (!rst_n_i) q_o <= '0;
      	else if (en_i) q_o <= d_i;
    end
  
endmodule