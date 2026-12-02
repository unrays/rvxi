// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

localparam int unsigned RVXI_ALU_OP_NUM = 11;
    
module rvxi_alu #( 
  	parameter int unsigned XLEN
) (
  	input  rvxi_types_pkg::alu_op_e op_i,

  	input  logic [XLEN-1:0] operand_a_i,
  	input  logic [XLEN-1:0] operand_b_i,
  
  	output logic [XLEN-1:0] result_o
);
  
	initial begin
      	rvxi_types_pkg::alu_op_e op;
      
      	assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
      
        assert(op.num() == RVXI_ALU_OP_NUM)
          	else $fatal(1, "Invalid number of ALU operations: got %0d, expected %0d", op.num(), RVXI_ALU_OP_NUM);
      
      	assert($bits(rvxi_types_pkg::alu_op_e) == $clog2(RVXI_ALU_OP_NUM))
          	else $fatal(1, "Invalid alu_op_e width: got %0d bits, expected %0d", $bits(rvxi_types_pkg::alu_op_e), $clog2(RVXI_ALU_OP_NUM));
    end
  
  
    logic [XLEN-1:0] add_res;
    logic [XLEN-1:0] sub_res;
    logic [XLEN-1:0] and_res;
    logic [XLEN-1:0] or_res;
    logic [XLEN-1:0] xor_res;
    logic [XLEN-1:0] sll_res;
    logic [XLEN-1:0] srl_res;
    logic [XLEN-1:0] sra_res;
    logic [XLEN-1:0] slt_res;
    logic [XLEN-1:0] sltu_res;
    logic [XLEN-1:0] passb_res;

  
    assign add_res   = operand_a_i + operand_b_i;
    assign sub_res   = operand_a_i - operand_b_i;

    assign and_res   = operand_a_i & operand_b_i;
    assign or_res    = operand_a_i | operand_b_i;
    assign xor_res   = operand_a_i ^ operand_b_i;

    assign sll_res   = operand_a_i << operand_b_i[$clog2(XLEN)-1:0];
    assign srl_res   = operand_a_i >> operand_b_i[$clog2(XLEN)-1:0];
    assign sra_res   = $signed(operand_a_i) >>> operand_b_i[$clog2(XLEN)-1:0];;

    assign slt_res   = $signed(operand_a_i) < $signed(operand_b_i);
    assign sltu_res  = operand_a_i < operand_b_i;

    assign passb_res = operand_b_i;


    logic [XLEN-1:0] alu_mux_bus [RVXI_ALU_OP_NUM]; 

    assign alu_mux_bus = '{
    	add_res,
        sub_res,
        and_res,
        or_res,
        xor_res,
        sll_res,
        srl_res,
        sra_res,
        slt_res,
        sltu_res,
        passb_res
    };

    mux_nto1 #(
        .NB_IN(RVXI_ALU_OP_NUM),
     	.DATA_WIDTH(XLEN)
    ) u_alu_res_mux (
        .sel_i(op_i),
        .data_i(alu_mux_bus),
        .data_o(result_o)
    );
      
endmodule