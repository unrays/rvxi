// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file
    
package rvxi_types_pkg;

    // CONTROL TYPES
    
    typedef enum logic [4:0] {
        EXC_INSTR_ADDR_MISALIGNED = 5'd0,
        EXC_INSTR_ACCESS_FAULT    = 5'd1,
        EXC_ILLEGAL_INSTR         = 5'd2,
        EXC_BREAKPOINT            = 5'd3,
        EXC_LOAD_ADDR_MISALIGNED  = 5'd4,
        EXC_LOAD_ACCESS_FAULT     = 5'd5,
        EXC_STORE_ADDR_MISALIGNED = 5'd6,
        EXC_STORE_ACCESS_FAULT    = 5'd7,
        EXC_ECALL_U_MODE          = 5'd8,
        EXC_ECALL_S_MODE          = 5'd9,
        EXC_ECALL_M_MODE          = 5'd11,
        EXC_INSTR_PAGE_FAULT      = 5'd12,
        EXC_LOAD_PAGE_FAULT       = 5'd13,
        EXC_STORE_PAGE_FAULT      = 5'd15,
        EXC_SOFTWARE_CHECK        = 5'd18,
        EXC_HARDWARE_ERROR        = 5'd19
    } exception_code_e;

    
    typedef enum logic [1:0] {
        EXC_RES_NONE,
      	EXC_RES_HALT, // stop complet du cpu, attends un reset
        EXC_RES_TRAP, // redirige l'execution vers le trap manager
        EXC_RES_RETRY
    } exception_resolution_e;

    
    
    typedef enum logic {
      	CPU_RUNNING = 1'b0,
        CPU_HALTED  = 1'b1
    } cpu_state_e;
    
    typedef enum logic [1:0] {
        PC_NEXT   = 2'd0, // PC + 4
        PC_TARGET = 2'd1 // choisir le target_pc
    } pc_sel_e;

    

    typedef enum logic {
        ALU_A_RS1 = 1'b0,
        ALU_A_PC  = 1'b1
    } alu_a_sel_e;

    typedef enum logic {
        ALU_B_RS2 = 1'b0,
        ALU_B_IMM = 1'b1
    } alu_b_sel_e;
    
    
    typedef enum logic [6:0] {
        OP_LOAD     = 7'b0000011,
        OP_MISC_MEM = 7'b0001111,
        OP_I_ALU    = 7'b0010011,
        OP_AUIPC    = 7'b0010111,
        OP_STORE    = 7'b0100011,
        OP_R_TYPE   = 7'b0110011,
        OP_LUI      = 7'b0110111,
        OP_BRANCH   = 7'b1100011,
        OP_JALR     = 7'b1100111,
        OP_JAL      = 7'b1101111,
        OP_SYSTEM   = 7'b1110011,
      
      	OP_I_ALU_32  = 7'b0011011, // pour rv64i, même encodage que I
		OP_R_TYPE_32 = 7'b0111011  // rv64i, même encodage que R
    } opcode_e;


    typedef enum logic [3:0] {
        ALU_ADD    = 4'd0,
        ALU_SUB    = 4'd1,
        ALU_AND    = 4'd2,
        ALU_OR     = 4'd3,
        ALU_XOR    = 4'd4,
        ALU_SLL    = 4'd5,
        ALU_SRL    = 4'd6,
        ALU_SRA    = 4'd7,
        ALU_SLT    = 4'd8,
        ALU_SLTU   = 4'd9,
        ALU_PASS_B = 4'd10
    } alu_op_e;

    typedef enum logic [3:0] {
        BR_NONE = 4'd0,
        BR_EQ   = 4'd1,
        BR_NE   = 4'd2,
        BR_LT   = 4'd3,
        BR_GE   = 4'd4,
        BR_LTU  = 4'd5,
        BR_GEU  = 4'd6,
        BR_JAL  = 4'd7,
        BR_JALR = 4'd8
    } branch_e;

    typedef enum logic [1:0] {
        MEM_NONE  = 2'd0,
        MEM_LOAD  = 2'd1,
        MEM_STORE = 2'd2
    } mem_op_e;

    typedef enum logic [1:0] {
      	WB_NONE = 2'd0,
        WB_ALU  = 2'd1,
        WB_MEM  = 2'd2,
        WB_PC4  = 2'd3
    } wb_sel_e;
    
    
    /********/
    
    
    typedef struct packed {
        logic            				  valid;
        exception_code_e 				  cause;
      	logic [rvxi_config_pkg::XLEN-1:0] tval;
    } exception_info_t;
    

    typedef struct packed {
        logic                  source_valid;
        exception_resolution_e resolution;
    } exception_directive_t; 


    /********/
    
    
    
    typedef struct packed {
        logic stall_all;

        logic pc_if_stall;
        logic if_id_stall;
        logic id_ex_stall;
        logic ex_mem_stall;
        logic mem_wb_stall;
    } pipe_stall_ctrl_t;


    typedef struct packed {
        logic flush_all;
        logic flush_frontend;

        // logic pc_if_flush;
        logic if_id_flush;
        logic id_ex_flush;
        logic ex_mem_flush;
        logic mem_wb_flush;
    } pipe_flush_ctrl_t;
    
    /********/
    
    
    typedef struct packed {
      	logic [rvxi_config_pkg::XLEN-1:0] 	  addr;
      	logic [rvxi_config_pkg::XLEN-1:0] 	  wdata;
        logic [(rvxi_config_pkg::XLEN/8)-1:0] wstrb;
    } dmem_ctrl_t;
    
    
    /********/
    
    
    typedef struct packed {
        logic pc_if_en;
        logic if_id_en;
        logic id_ex_en;
        logic ex_mem_en;
        logic mem_wb_en;
    } pipe_reg_en_t;
    
    
    typedef struct packed {
        logic if_id_valid;
        logic id_ex_valid;
        logic ex_mem_valid;
        logic mem_wb_valid;
    } pipe_instr_valid_t;
    
    
    
    // à refactoriser pour faire EXACTEMENT COMME dmem_ctrl_t 
    typedef struct packed {
      	logic [rvxi_config_pkg::XLEN-1:0] 	     addr;
        logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr;
    } imem_bus_t;

    
	/********/



    // PC IN
    
 
    typedef struct packed {
        pc_sel_e     					  pc_sel; // sel pour le mux, est NEXT PAR DÉFAUT
      	logic [rvxi_config_pkg::XLEN-1:0] curr_pc; // c'est le pc courant du registre
        logic [rvxi_config_pkg::XLEN-1:0] target_pc;  // l'adresse calculée par EX (pc_ex + imm ou rs1 + imm)
    } pc_in_t;
    
    
    // PC -> IF
    
    typedef struct packed {
        logic        	 valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] pc;
    } pc_if_t;
    
    
    // IF -> ID

    typedef struct packed {
        logic            valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] 		 pc;
        logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr;
    } if_id_t;


    // ID -> EX

    typedef struct packed {
        logic        	  valid;
         exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] 		 pc;
        logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr;

      	logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rs1;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rs2;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rd;

        logic        uses_rs1;
        logic        uses_rs2;

        logic [rvxi_config_pkg::XLEN-1:0] rs1_data;
      	logic [rvxi_config_pkg::XLEN-1:0] rs2_data; // lu dans register file
        logic [rvxi_config_pkg::XLEN-1:0] imm;

        alu_a_sel_e  alu_a_sel;
        alu_b_sel_e  alu_b_sel;
        alu_op_e     alu_op;

        branch_e     branch;

        mem_op_e     mem_op;
        logic [2:0]  mem_funct3;

        logic        reg_write;
        wb_sel_e     wb_sel;
    } id_ex_t;


    // EX -> MEM


	typedef struct packed {
        logic        	 valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] pc;
      	logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr; // maybe redondant encore

        logic [rvxi_config_pkg::XLEN-1:0] alu_result;
        logic [rvxi_config_pkg::XLEN-1:0] store_data;
        logic [rvxi_config_pkg::XLEN-1:0] pc_plus4;

        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0]  rd;

        mem_op_e     mem_op;
        logic [2:0]  mem_funct3;

        logic        reg_write;
        wb_sel_e     wb_sel;
    } ex_mem_t;


    // MEM -> WB

	typedef struct packed {
        logic       	 valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] pc;
      	logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr; // maybe redondant

        logic [rvxi_config_pkg::XLEN-1:0] wb_data;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0]  rd;

        logic        reg_write;
    } mem_wb_t;
    
    
    // WB -> OUT
    

    typedef struct packed {
        logic            valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] 			data;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rd;
        logic wr_en;
    } wb_out_t;
    
    
endpackage