// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

localparam int unsigned RVXI_REG_NUM = 32;

module rvxi_register_file #(
  	parameter int unsigned XLEN
) (
	input  logic clk_i,
  	input  logic en_i,
  
  	input  logic [RVXI_REG_NUM-1:0] rst_n_i,
      input  logic [RVXI_REG_NUM-1:0] wr_en_i,
  
  	input  logic [RVXI_REG_NUM-1:0][XLEN-1:0] wr_data_i,
  	output logic [RVXI_REG_NUM-1:0][XLEN-1:0] rd_data_o
);
  
      initial begin
            assert (XLEN == 32 || XLEN == 64)
                  else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
      end
    
      register_file #(
            .REG_WIDTH(XLEN),
            .NUM_REGS(RVXI_REG_NUM)
      ) u_underlying_regf (
            .clk_i(clk_i),
            .en_i(en_i),
            .rst_n_i(rst_n_i),
            .wr_en_i(wr_en_i),
            .wr_data_i(wr_data_i),
            .rd_data_o(rd_data_o)
      );
  
endmodule