// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_imm_gen #( 
  	parameter int unsigned XLEN
) (
    input  logic [31:0] inst_i,
  	input  logic [2:0] imm_src_i,

    output logic [XLEN-1:0] imm_o
);
    initial begin
    	assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end


    logic [XLEN-1:0] imm_r_type, imm_i_type, imm_s_type, imm_b_type, imm_u_type, imm_j_type;
  
    assign imm_r_type = '0; 	   // imm[XLEN-1:0]

    assign imm_i_type = {
      	{(XLEN-12){inst_i[31]}},   // imm[XLEN-1:12]
      	inst_i[31:20]	 		   // imm[11:0]
    };

    assign imm_s_type = {
      	{(XLEN-12){inst_i[31]}},   // imm[XLEN-1:12]
      	inst_i[31:25],     		   // imm[11:5]
      	inst_i[11:7]       		   // imm[4:0]
    };

    assign imm_b_type = {
      	{(XLEN-13){inst_i[31]}},   // imm[XLEN-1:13]
      	inst_i[31],       		   // imm[12]
      	inst_i[7],        		   // imm[11]
      	inst_i[30:25],    		   // imm[10:5]
      	inst_i[11:8],     		   // imm[4:1]
        1'b0              		   // imm[0]
    };

    assign imm_u_type = {
        {(XLEN - 32){inst_i[31]}}, // imm[XLEN-1:32]
        inst_i[31:12],             // imm[31:12]
        12'b0                      // imm[11:0]
    };

    assign imm_j_type = {
      	{(XLEN-21){inst_i[31]}},   // imm[XLEN-1:21]
      	inst_i[31],       		   // imm[20]
      	inst_i[19:12],    		   // imm[19:12]
      	inst_i[20],       		   // imm[11]
      	inst_i[30:21],    		   // imm[10:1]
        1'b0              		   // imm[0]
    };

  
    logic [XLEN-1:0] imm_mux_bus [6]; 

    assign imm_mux_bus = '{
        imm_r_type, // imm_bus[0]
        imm_i_type, // imm_bus[1]
        imm_s_type, // imm_bus[2]
        imm_b_type, // imm_bus[3]
        imm_u_type, // imm_bus[4]
        imm_j_type  // imm_bus[5]
    };

    mux_nto1 #(
        .NB_IN(6),
        .DATA_WIDTH(XLEN)
    ) u_imm_mux (
        .sel_i(imm_src_i),
        .data_i(imm_mux_bus),
        .data_o(imm_o)
    );
  
endmodule