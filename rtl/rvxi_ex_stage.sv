// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_ex_stage #(
	parameter int unsigned XLEN 
) (
    input  rvxi_types_pkg::id_ex_t id_ex_i,
	output rvxi_types_pkg::ex_mem_t ex_mem_o
);
  
    initial begin
   		  assert (XLEN == 32 || XLEN == 64)
        	  else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end

 
    assign ex_mem_o.valid 	  = id_ex_i.valid;
    assign ex_mem_o.exception = id_ex_i.exception;

    assign ex_mem_o.pc 	  	  = id_ex_i.pc;
  	assign ex_mem_o.instr 	  = id_ex_i.instr;
  
  	assign ex_mem_o.rd 	      = id_ex_i.rd;
  
  
    rvxi_alu #(
      	.XLEN(XLEN)
    ) u_pc_plus4_alu (
    	.op_i(rvxi_types_pkg::ALU_ADD),
      	.operand_a_i(id_ex_i.pc),
      	.operand_b_i(4),
      	.result_o(ex_mem_o.pc_plus4)
    );


    assign ex_mem_o.mem_op 	   = id_ex_i.mem_op;
    assign ex_mem_o.mem_funct3 = id_ex_i.mem_funct3;

    assign ex_mem_o.reg_write = id_ex_i.reg_write;
    assign ex_mem_o.wb_sel    = id_ex_i.wb_sel;


    // sélection de l'opérande a 

  	logic [XLEN-1:0] alu_operand_a;

  	logic [XLEN-1:0] a_sel_mux_bus [2];
    assign a_sel_mux_bus = '{id_ex_i.rs1_data, id_ex_i.pc};

    mux_nto1 #(
    	.NB_IN(2),
      	.DATA_WIDTH(XLEN)
    ) u_a_mux (
      	.sel_i(id_ex_i.alu_a_sel),
      	.data_i(a_sel_mux_bus),
      	.data_o(alu_operand_a)
    );


    // selection de l'operande b

  	logic [XLEN-1:0] alu_operand_b;

    logic [XLEN-1:0] b_sel_mux_bus [2];
    assign b_sel_mux_bus = '{id_ex_i.rs2_data, id_ex_i.imm};

    mux_nto1 #(
    	.NB_IN(2),
      	.DATA_WIDTH(XLEN)
    ) u_b_mux (
      	.sel_i(id_ex_i.alu_b_sel),
      	.data_i(b_sel_mux_bus),
      	.data_o(alu_operand_b)
    );


  	logic st_data_mux_sel;
    assign st_data_mux_sel = id_ex_i.mem_op == rvxi_types_pkg::MEM_STORE;

  	logic [XLEN-1:0] st_data_mux_bus [2];
    assign st_data_mux_bus = '{
    	'0, 			 // [0]
      	id_ex_i.rs2_data // [1]
    };
  
    mux_nto1 #(
    	.NB_IN($size(st_data_mux_bus)),
      	.DATA_WIDTH(XLEN)
    ) u_st_sel_mux (
      	.sel_i(st_data_mux_sel),
      	.data_i(st_data_mux_bus),
      	.data_o(ex_mem_o.store_data)
    );



	// adder??
    rvxi_alu #(
    	.XLEN(XLEN)
    ) u_op_alu (
      	.op_i(id_ex_i.alu_op),
      	.operand_a_i(alu_operand_a),
      	.operand_b_i(alu_operand_b),
      	.result_o(ex_mem_o.alu_result)
    );
      
endmodule