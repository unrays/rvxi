// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_branch_management_unit #(
	  parameter int unsigned XLEN
) ( 
    
  	input rvxi_types_pkg::id_ex_t id_ex_i,
  
    output logic taken_o,
    output logic misaligned_o,
    output logic [XLEN-1:0] target_o

);

  	initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
  	// branch condition evaluation
  
  	logic beq_branch_en;
    logic bne_branch_en;
    logic blt_branch_en;
    logic bge_branch_en;
    logic bltu_branch_en;
    logic bgeu_branch_en;
    logic jal_branch_en;
    logic jalr_branch_en;
  

  	assign beq_branch_en  = id_ex_i.rs1_data == id_ex_i.rs2_data;
  	assign bne_branch_en  = id_ex_i.rs1_data != id_ex_i.rs2_data;;
  
  	assign blt_branch_en  = $signed(id_ex_i.rs1_data) < $signed(id_ex_i.rs2_data);
  	assign bge_branch_en  = $signed(id_ex_i.rs1_data) >= $signed(id_ex_i.rs2_data);
    assign bltu_branch_en = id_ex_i.rs1_data < id_ex_i.rs2_data;
    assign bgeu_branch_en = id_ex_i.rs1_data >= id_ex_i.rs2_data;
  
    assign jal_branch_en  = '1;
    assign jalr_branch_en = '1;
  
  
 
  	logic branch_en_mux_bus [9];

    assign branch_en_mux_bus = '{
        1'b0,           // BR_NONE [0]
        beq_branch_en,  // BR_EQ   [1]
        bne_branch_en,  // BR_NE   [2]
        blt_branch_en,  // BR_LT   [3]
        bge_branch_en,  // BR_GE   [4]
        bltu_branch_en, // BR_LTU  [5]
        bgeu_branch_en, // BR_GEU  [6]
        jal_branch_en,  // BR_JAL  [7]
        jalr_branch_en  // BR_JALR [8]
    };
  	

	mux_nto1 #(
        .NB_IN($size(branch_en_mux_bus)),
     	  .DATA_WIDTH($bits(branch_en_mux_bus[0]))
    ) u_branch_en_mux (
      	.sel_i(id_ex_i.branch),
        .data_i(branch_en_mux_bus),
        .data_o(taken_o)
    );
  	
  
  
  	// branch target generation
  
    logic [XLEN-1:0] pc_rel_target;
    logic [XLEN-1:0] reg_rel_target;

    assign pc_rel_target = id_ex_i.pc + id_ex_i.imm;
    assign reg_rel_target = (id_ex_i.rs1_data + id_ex_i.imm) & ~1;
  
  
  	logic [XLEN-1:0] branch_target_mux_bus [2];

    assign branch_target_mux_bus = '{
        pc_rel_target,
        reg_rel_target
    };
  
    logic branch_target_sel;
  	assign branch_target_sel = id_ex_i.branch == rvxi_types_pkg::BR_JALR;
  
 
  	mux_nto1 #(
        .NB_IN($size(branch_target_mux_bus)),
     	.DATA_WIDTH($bits(branch_target_mux_bus[0]))
    ) u_branch_target_mux (
      	.sel_i(branch_target_sel),
        .data_i(branch_target_mux_bus),
        .data_o(target_o)
    );
  
  	

  	// target alignment validation
  
  	assign misaligned_o = target_o[1:0] != 2'b00;
  
  
endmodule                                     