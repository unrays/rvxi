// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_bypass_management_unit #( // forwarding
	parameter int unsigned XLEN
) ( 
  	input rvxi_types_pkg::id_ex_t  id_ex_i,
	input rvxi_types_pkg::ex_mem_t ex_mem_i,
  	input rvxi_types_pkg::mem_wb_t mem_wb_i,
  
  	output logic [XLEN-1:0] fwd_rs1_data_o,
  	output logic [XLEN-1:0] fwd_rs2_data_o
);
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end
  
  
  	logic ex_mem_rs1_raw, ex_mem_rs2_raw;
  	
  	rvxi_raw_detection_unit #(
    	.XLEN(XLEN)
    ) u_ex_mem_raw_unit (
        .rs1_i(id_ex_i.rs1),
        .rs2_i(id_ex_i.rs2),

      	.rs1_en_i(id_ex_i.uses_rs1 & id_ex_i.valid),
      	.rs2_en_i(id_ex_i.uses_rs2 & id_ex_i.valid),

      	.rd_i(ex_mem_i.rd),
        .rd_we_i(ex_mem_i.reg_write & ex_mem_i.valid),

        .rs1_raw_hazard_o(ex_mem_rs1_raw),
        .rs2_raw_hazard_o(ex_mem_rs2_raw)	
    );
  
  
	logic mem_wb_rs1_raw, mem_wb_rs2_raw;
  
    rvxi_raw_detection_unit #(
    	.XLEN(XLEN)
    ) u_mem_wb_raw_unit (
        .rs1_i(id_ex_i.rs1),
        .rs2_i(id_ex_i.rs2),

      	.rs1_en_i(id_ex_i.uses_rs1 & id_ex_i.valid),
      	.rs2_en_i(id_ex_i.uses_rs2 & id_ex_i.valid),

      	.rd_i(mem_wb_i.rd),
        .rd_we_i(mem_wb_i.reg_write & mem_wb_i.valid),

        .rs1_raw_hazard_o(mem_wb_rs1_raw),
        .rs2_raw_hazard_o(mem_wb_rs2_raw)	
    );
  
  
    always_comb begin
        fwd_rs1_data_o = id_ex_i.rs1_data;
    
      	if (mem_wb_rs1_raw) fwd_rs1_data_o = mem_wb_i.wb_data;
      
      	if (ex_mem_rs1_raw) begin 
        	unique case (ex_mem_i.wb_sel)
          		rvxi_types_pkg::WB_PC4: fwd_rs1_data_o = ex_mem_i.pc_plus4;
          		default: 				fwd_rs1_data_o = ex_mem_i.alu_result;
      		endcase
        end
    end
  
  
    always_comb begin
        fwd_rs2_data_o = id_ex_i.rs2_data;
    
      	if (mem_wb_rs2_raw) fwd_rs2_data_o = mem_wb_i.wb_data;      
   
      	if (ex_mem_rs2_raw) begin 
        	unique case (ex_mem_i.wb_sel)
            	rvxi_types_pkg::WB_PC4: fwd_rs2_data_o = ex_mem_i.pc_plus4;
                default: 				fwd_rs2_data_o = ex_mem_i.alu_result;
        	endcase
        end
    end
  
endmodule