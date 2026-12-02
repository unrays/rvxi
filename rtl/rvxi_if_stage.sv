// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file   

module rvxi_if_stage #(
   	parameter int unsigned XLEN 
) (
  	input  rvxi_types_pkg::pc_if_t pc_if_i,
  	output rvxi_types_pkg::if_id_t if_id_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  	assign if_id_o.valid = pc_if_i.valid;
  	assign if_id_o.pc = pc_if_i.pc;
  
 
  	logic [1:0] pc_aligned_mux_sel;
  	assign pc_aligned_mux_sel = (pc_if_i.pc[1:0] == 2'b00)
                         	  || pc_if_i.exception.valid;
  
  
  	rvxi_types_pkg::exception_info_t misaligned_pc_exc;
  	
  	assign misaligned_pc_exc = '{
        valid : '1,
        cause : rvxi_types_pkg::EXC_INSTR_ADDR_MISALIGNED,
      	tval  : pc_if_i.pc
    };
  
  
  	logic [$bits(rvxi_types_pkg::exception_info_t)-1:0] pc_exc_mux_bus [2];

    assign pc_exc_mux_bus = '{
        misaligned_pc_exc,
        pc_if_i.exception
    };

  	mux_nto1 #(
      	.NB_IN($size(pc_exc_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::exception_info_t))
    ) u_pc_target_mux (
      	.sel_i(pc_aligned_mux_sel),
      	.data_i(pc_exc_mux_bus),
      	.data_o(if_id_o.exception)
    );
  
endmodule