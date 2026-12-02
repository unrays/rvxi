// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_wb_stage #(
	parameter int unsigned XLEN
) (
  	input  rvxi_types_pkg::mem_wb_t mem_wb_i,
  	output rvxi_types_pkg::wb_out_t wb_out_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  	assign wb_out_o.valid 	  = mem_wb_i.valid;
  	assign wb_out_o.exception = mem_wb_i.exception;
  
  	assign wb_out_o.data 	  = mem_wb_i.wb_data;
  	assign wb_out_o.rd	  	  = mem_wb_i.rd;
  
  	assign wb_out_o.wr_en 	  = mem_wb_i.valid
              	  		 	  && mem_wb_i.reg_write
              	 		 	  && (mem_wb_i.rd != '0);
      
endmodule