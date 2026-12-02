// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rv32i_id_stage (
    input  rvxi_types_pkg::if_id_t if_id_i,
	  output rvxi_types_pkg::id_ex_t id_ex_o
);

  	rvxi_types_pkg::opcode_e instr_opcode;
  	logic [2:0] 			 instr_funct3;
  	logic 					 instr_funct7_b5;
  
    assign instr_opcode    = rvxi_types_pkg::opcode_e'(if_id_i.instr[6:0]);
    assign instr_funct3    = if_id_i.instr[14:12];
  	assign instr_funct7_b5 = if_id_i.instr[30];
  
  	logic const_zero;
 	  assign const_zero = 0;
  
  

  
  	localparam logic [31:0] ECALL_ENCODING  = 32'h00000073;
	  localparam logic [31:0] EBREAK_ENCODING = 32'h00100073;
  
  	localparam rvxi_types_pkg::exception_code_e DEFAULT_EXC_ECALL_CODE = rvxi_types_pkg::EXC_ECALL_M_MODE; // m-mode by default
  
  
  	rvxi_types_pkg::exception_info_t opsys_ecall_exc;
  	rvxi_types_pkg::exception_info_t opsys_ebreak_exc; 
  
    assign opsys_ecall_exc = '{
      	valid : (if_id_i.valid && !if_id_i.exception.valid),
      	cause : DEFAULT_EXC_ECALL_CODE,
      	tval : '0
    };
  
    assign opsys_ebreak_exc = '{
		valid : (if_id_i.valid && !if_id_i.exception.valid),
      	cause : rvxi_types_pkg::EXC_BREAKPOINT,
      	tval  : '0
    };
  
  
  	logic [1:0] opsys_exc_mux_sel;
  
    assign opsys_exc_mux_sel = {
        (if_id_i.instr == EBREAK_ENCODING),
        (if_id_i.instr == ECALL_ENCODING)
    };
  
  
  	logic [$bits(rvxi_types_pkg::exception_info_t)-1:0] opsys_exc_mux_bus [3];

    assign opsys_exc_mux_bus = '{
      	if_id_i.exception,
      	opsys_ecall_exc,
        opsys_ebreak_exc
    };
  
  
  	rvxi_types_pkg::exception_info_t sys_exc_mux_out;
  
    mux_nto1 #(
      	.NB_IN($size(opsys_exc_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::exception_info_t))
    ) u_opsys_exc_mux (
      	.sel_i(opsys_exc_mux_sel & {$bits(opsys_exc_mux_sel){~if_id_i.exception.valid}}),
      	.data_i(opsys_exc_mux_bus),
      	.data_o(sys_exc_mux_out)
    );
  
  
  
 
  	logic [$bits(rvxi_types_pkg::branch_e)-1:0] branch_mux_bus [8];

    assign branch_mux_bus = '{
        rvxi_types_pkg::BR_EQ,   // 000 - BR_EQ
        rvxi_types_pkg::BR_NE,   // 001 - BR_NE
        rvxi_types_pkg::BR_NONE, // 010 - INVALID
        rvxi_types_pkg::BR_NONE, // 011 - INVALID
        rvxi_types_pkg::BR_LT,   // 100 - BR_LT
        rvxi_types_pkg::BR_GE,   // 101 - BR_GE
        rvxi_types_pkg::BR_LTU,  // 110 - BR_LTU
        rvxi_types_pkg::BR_GEU   // 111 - BR_GEU
    };
  
 	rvxi_types_pkg::branch_e branch_mux_out;
  
    mux_nto1 #(
      	.NB_IN($size(branch_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::branch_e))
    ) u_ebranch_sel_mux (
      	.sel_i(instr_funct3),
      	.data_i(branch_mux_bus),
      	.data_o(branch_mux_out)
    );
  
  
  
  
  	logic is_r_type;
  	assign is_r_type = (instr_opcode == rvxi_types_pkg::OP_R_TYPE) ||
                   	   (instr_opcode == rvxi_types_pkg::OP_R_TYPE_32);
  
  	logic [$bits(rvxi_types_pkg::alu_op_e)-1:0] alu_op_mux_bus [8];

    assign alu_op_mux_bus = '{
     	(is_r_type && instr_funct7_b5) ? rvxi_types_pkg::ALU_SUB : rvxi_types_pkg::ALU_ADD,
      	rvxi_types_pkg::ALU_SLL,
      	rvxi_types_pkg::ALU_SLT,
      	rvxi_types_pkg::ALU_SLTU,
     	  rvxi_types_pkg::ALU_XOR,
      	(instr_funct7_b5) ? rvxi_types_pkg::ALU_SRA : rvxi_types_pkg::ALU_SRL,
		    rvxi_types_pkg::ALU_OR,
      	rvxi_types_pkg::ALU_AND
    };
  
  	rvxi_types_pkg::alu_op_e alu_op_mux_out;
  
    mux_nto1 #(
      	.NB_IN($size(alu_op_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::alu_op_e))
    ) u_ealu_sel_mux (
      	.sel_i(instr_funct3),
      	.data_i(alu_op_mux_bus),
      	.data_o(alu_op_mux_out)
    );
  

  

    rvxi_types_pkg::id_ex_t decoded_load; 	   // I
    rvxi_types_pkg::id_ex_t decoded_misc_mem;  // I* FENCE
    rvxi_types_pkg::id_ex_t decoded_i_alu;	   // I
    rvxi_types_pkg::id_ex_t decoded_auipc;	   // U
    rvxi_types_pkg::id_ex_t decoded_store;	   // S
    rvxi_types_pkg::id_ex_t decoded_r_type;	   // R
    rvxi_types_pkg::id_ex_t decoded_lui;	   // U
    rvxi_types_pkg::id_ex_t decoded_branch;	   // B
    rvxi_types_pkg::id_ex_t decoded_jalr;	   // I
    rvxi_types_pkg::id_ex_t decoded_jal;	   // J
    rvxi_types_pkg::id_ex_t decoded_system;	   // I* ECALL/EBREAK

    rvxi_types_pkg::id_ex_t decoded_i_alu_32;  // I
    rvxi_types_pkg::id_ex_t decoded_r_type_32; // R


  
  
  	assign decoded_load = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op : rvxi_types_pkg::MEM_LOAD,
        mem_funct3 : if_id_i.instr[14:12],

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_MEM
    };


    assign decoded_misc_mem = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
        rd  : const_zero,

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '0,
        wb_sel : rvxi_types_pkg::WB_NONE
    };

  
  	assign decoded_i_alu = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


  	assign decoded_auipc = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
    	  rd  : if_id_i.instr[11:7],

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_PC,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
 		    mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


    assign decoded_store = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : if_id_i.instr[24:20],
        rd  : const_zero,

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_STORE,
        mem_funct3 : if_id_i.instr[14:12],

        reg_write : '0,
        wb_sel    : rvxi_types_pkg::WB_NONE
    };


    assign decoded_r_type = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : if_id_i.instr[24:20],
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


  	assign decoded_lui = '{
   		  valid	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
    	  rd  : if_id_i.instr[11:7],

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
    	  imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_PASS_B,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


    assign decoded_branch = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15]	,
        rs2 : if_id_i.instr[24:20],
        rd  : const_zero,

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
      	imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : branch_mux_out,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '0,
        wb_sel    : rvxi_types_pkg::WB_NONE
    };


  	assign decoded_jalr = '{ 
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_JALR,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_PC4
    };


  	assign decoded_jal = '{ 
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_PC,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_JAL,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_PC4
    };

  
    assign decoded_system = '{
        valid 	  : if_id_i.valid,
        exception : sys_exc_mux_out,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
        rd  : const_zero,

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm      : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '0,
        wb_sel    : rvxi_types_pkg::WB_NONE
    };


    assign decoded_i_alu_32 = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


    assign decoded_r_type_32 = '{
   		  valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : if_id_i.instr[24:20],
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };

  
  

   	logic [$bits(rvxi_types_pkg::id_ex_t)-1:0] decode_mux_bus [16];

    assign decode_mux_bus = '{
        decoded_load,       // 0  - OP_LOAD 
        '0,                 // 1  - UNUSED  
        '0,                 // 2  - UNUSED
        decoded_misc_mem,   // 3  - OP_MISC_MEM
        decoded_i_alu,      // 4  - OP_I_ALU 
        decoded_auipc,      // 5  - OP_AUIPC
        decoded_i_alu_32,   // 6  - OP_I_ALU_32
        '0,                 // 7  - UNUSED
        decoded_store,      // 8  - OP_STORE 
        decoded_jalr,       // 9  - OP_JALR
        decoded_branch,     // 10 - OP_BRANCH 
        decoded_jal,        // 11 - OP_JAL
        decoded_r_type,     // 12 - OP_R_TYPE
        decoded_lui,        // 13 - OP_LUI 
        decoded_r_type_32,  // 14 - OP_R_TYPE_32
        decoded_system      // 15 - OP_SYSTEM
    };
  
  
    logic [3:0] decode_mux_sel;

    assign decode_mux_sel[3] = instr_opcode[5];
    assign decode_mux_sel[2] = instr_opcode[4];

    assign decode_mux_sel[1] = instr_opcode[3]
                             | (instr_opcode[6] & ~instr_opcode[2]);

    assign decode_mux_sel[0] = instr_opcode[2]
                             | (instr_opcode[6] & instr_opcode[4]);
  
  
    mux_nto1 #(
      	.NB_IN($size(decode_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::id_ex_t))
    ) u_decode_sel_mux (
      	.sel_i(decode_mux_sel),
      	.data_i(decode_mux_bus),
      	.data_o(id_ex_o)
    );
 
endmodule