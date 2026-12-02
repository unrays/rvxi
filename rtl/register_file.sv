// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module register_file #(
    parameter int unsigned REG_WIDTH,
	parameter int unsigned NUM_REGS
) (
  	input  logic clk_i,
    input  logic en_i,
  
  	input  logic [NUM_REGS-1:0] rst_n_i,
  	input  logic [NUM_REGS-1:0] wr_en_i,
  
  	input  logic [NUM_REGS-1:0][REG_WIDTH-1:0] wr_data_i,
  	output logic [NUM_REGS-1:0][REG_WIDTH-1:0] rd_data_o
);
    
  	for (genvar i = 0; i < NUM_REGS; i++) begin : gen_regs
      	register #(
          	.WIDTH(REG_WIDTH)
        ) u_reg (
          	.clk_i(clk_i),
          	.rst_n_i(rst_n_i[i]),
          	.en_i(en_i && wr_en_i[i]),
          	.data_i(wr_data_i[i]),
          	.data_o(rd_data_o[i])
      	);
	end
  
endmodule