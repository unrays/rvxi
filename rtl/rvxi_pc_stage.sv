// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_pc_stage #(
   	parameter int unsigned XLEN 
) (
  	input  rvxi_types_pkg::pc_in_t pc_in_i,
    output rvxi_types_pkg::pc_if_t pc_if_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
  	assign pc_if_o.valid = '1;
  	assign pc_if_o.exception = '0;
  
    logic [XLEN-1:0] pc_plus_4;
    assign pc_plus_4 = pc_in_i.curr_pc + 4;  
  
  
  	logic [XLEN-1:0] pc_target_mux_bus [2];

    assign pc_target_mux_bus = '{
        pc_plus_4,
        pc_in_i.target_pc
    };
  
  	mux_nto1 #(
      	.NB_IN($size(pc_target_mux_bus)),
      	.DATA_WIDTH(XLEN)
    ) u_pc_target_mux (
      	.sel_i(pc_in_i.pc_sel),
      	.data_i(pc_target_mux_bus),
      	.data_o(pc_if_o.pc)
    );

endmodule