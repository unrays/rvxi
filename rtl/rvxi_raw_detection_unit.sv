// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_raw_detection_unit #(
	parameter int unsigned XLEN
) (
	input logic [$clog2(XLEN)-1:0] rs1_i,
	input logic [$clog2(XLEN)-1:0] rs2_i,
  
  	input logic 				   rs1_en_i,
  	input logic 				   rs2_en_i,
  
	input logic [$clog2(XLEN)-1:0] rd_i,
  	input logic        			   rd_we_i,
    
  	output logic 				   rs1_raw_hazard_o,
   	output logic 				   rs2_raw_hazard_o
);
	initial begin
    	assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end
  
  	logic rd_nonzero_we;
  	assign rd_nonzero_we = rd_we_i & (rd_i != 0);
  
  	assign rs1_raw_hazard_o = rd_nonzero_we & (rs1_en_i & (rs1_i == rd_i));
  	assign rs2_raw_hazard_o = rd_nonzero_we & (rs2_en_i & (rs2_i == rd_i));
                                        
endmodule