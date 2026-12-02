// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_interlock_management_unit #(
	parameter int unsigned XLEN
) ( 
    input rvxi_types_pkg::id_ex_t id_instr_i,
    input rvxi_types_pkg::id_ex_t ex_instr_i,
  
  	output pc_if_stall_o,
  	output if_id_stall_o,
  	output id_ex_flush_o

);
	initial begin
          assert (XLEN == 32 || XLEN == 64)
              else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
	end
  
  
  	logic id_rs1_raw, id_rs2_raw;
  	
  	rvxi_raw_detection_unit #(
    	.XLEN(XLEN)
    ) u_luh_detection_unit (
      	.rs1_i(id_instr_i.rs1),
      	.rs2_i(id_instr_i.rs2),

      	.rs1_en_i(id_instr_i.uses_rs1 & id_instr_i.valid),
      	.rs2_en_i(id_instr_i.uses_rs2 & id_instr_i.valid),

      	.rd_i(ex_instr_i.rd),
        .rd_we_i(ex_instr_i.reg_write & ex_instr_i.valid & (ex_instr_i.mem_op == rvxi_types_pkg::MEM_LOAD)),

        .rs1_raw_hazard_o(id_rs1_raw),
        .rs2_raw_hazard_o(id_rs2_raw)	
    );
  
  	assign pc_if_stall_o = id_rs1_raw | id_rs2_raw;
	assign if_id_stall_o = pc_if_stall_o;
  
  	assign id_ex_flush_o = pc_if_stall_o;
    
endmodule