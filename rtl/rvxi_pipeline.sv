// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file                                                  

module rvxi_pipeline #(
    parameter int unsigned IMEM_DEPTH = rvxi_config_pkg::IMEM_DEPTH,
    parameter int unsigned DMEM_DEPTH = rvxi_config_pkg::DMEM_DEPTH,
    parameter logic [rvxi_config_pkg::XLEN-1:0] RESET_PC = rvxi_config_pkg::RESET_PC
) (
  	input logic clk_i,
   	input logic rst_n_i
);
  
    localparam int unsigned XLEN = rvxi_config_pkg::XLEN;
    localparam int unsigned INSTR_WIDTH = rvxi_config_pkg::INSTR_WIDTH; 
    localparam int unsigned NUM_REGS = rvxi_config_pkg::NUM_REGS;
    localparam int unsigned REG_ADDR_WIDTH = rvxi_config_pkg::REG_ADDR_WIDTH;
  
  
  	localparam int unsigned IMEM_DATA_WIDTH = 32;
    localparam int unsigned DMEM_DATA_WIDTH = XLEN;


  /**************************** PIPELINE SIGNALS ****************************/
  
    rvxi_types_pkg::pipe_reg_en_t 		pipe_reg_en;
  	rvxi_types_pkg::pipe_instr_valid_t  pipe_instr_valid;
  
  /********************************************/
  
  	rvxi_types_pkg::pipe_stall_ctrl_t  pipe_stall_ctrl_c0;
    rvxi_types_pkg::pipe_stall_ctrl_t  pipe_stall_ctrl_c1;
    rvxi_types_pkg::pipe_stall_ctrl_t  pipe_stall_ctrl_c2;
  
  	rvxi_types_pkg::pipe_flush_ctrl_t  pipe_flush_ctrl_c0;
  	rvxi_types_pkg::pipe_flush_ctrl_t  pipe_flush_ctrl_c1;
  
  /********************************************/
  
 	  rvxi_types_pkg::dmem_ctrl_t  dmem_ctrl_c0;
  
  /********************************************/
 
  	rvxi_types_pkg::pc_in_t  pc_in_d;
  	rvxi_types_pkg::pc_in_t  pc_in_q;
  
  /********************************************/
  
   	rvxi_types_pkg::pc_if_t  pc_if_d;
  	rvxi_types_pkg::pc_if_t  pc_if_c0;  
  	rvxi_types_pkg::pc_if_t  pc_if_q;
  
  /********************************************/
     
    rvxi_types_pkg::if_id_t  if_id_d0;
  	rvxi_types_pkg::if_id_t  if_id_d;
  	rvxi_types_pkg::if_id_t  if_id_c0;
  	rvxi_types_pkg::if_id_t  if_id_q;
  
  /********************************************/
    
    rvxi_types_pkg::id_ex_t  id_ex_x;
    rvxi_types_pkg::id_ex_t  id_ex_d;
  
    rvxi_types_pkg::id_ex_t  id_ex_c0;
  	rvxi_types_pkg::id_ex_t  id_ex_c1;
  	rvxi_types_pkg::id_ex_t  id_ex_c2;
    rvxi_types_pkg::id_ex_t  id_ex_c3;
    //rvxi_types_pkg::id_ex_t  id_ex_c4;
  
    rvxi_types_pkg::id_ex_t  id_ex_q;
  
  /********************************************/
  
    rvxi_types_pkg::ex_mem_t  ex_mem_d;
  	rvxi_types_pkg::ex_mem_t  ex_mem_c0;
  	rvxi_types_pkg::ex_mem_t  ex_mem_q;
  
  /********************************************/
  
    rvxi_types_pkg::mem_wb_t  mem_wb_x;
    rvxi_types_pkg::mem_wb_t  mem_wb_d;
  	rvxi_types_pkg::mem_wb_t  mem_wb_c0;
  	rvxi_types_pkg::mem_wb_t  mem_wb_q;
  
  /********************************************/
  
  	rvxi_types_pkg::wb_out_t  wb_out_c0;
  
  /****************************** CPU STATE *********************************/

 
    rvxi_types_pkg::cpu_state_e cpu_state_q;

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i)
            cpu_state_q <= rvxi_types_pkg::CPU_RUNNING;
        else if (halt_req)
            cpu_state_q <= rvxi_types_pkg::CPU_HALTED;
    end

  
    logic halt_req;

    assign halt_req = resolution_directive.source_valid
                    & wb_out_c0.exception.valid
                    & (resolution_directive.resolution == rvxi_types_pkg::EXC_RES_HALT);

  
  /**************************** PIPELINE CONTROL ****************************/

  
    rvxi_pipeline_stall_unit u_pipeline_stall_unit (
        .pipe_stall_ctrl_i (pipe_stall_ctrl_c2),

        .pc_if_en_o        (pipe_reg_en.pc_if_en),
        .if_id_en_o        (pipe_reg_en.if_id_en),
        .id_ex_en_o        (pipe_reg_en.id_ex_en),
        .ex_mem_en_o       (pipe_reg_en.ex_mem_en),
        .mem_wb_en_o       (pipe_reg_en.mem_wb_en)
    );
  
  
  	rvxi_pipeline_flush_unit u_pipeline_flush_unit (
      	.pipe_flush_ctrl_i (pipe_flush_ctrl_c1),

        .if_id_valid_i     (if_id_d.valid),
        .id_ex_valid_i     (id_ex_d.valid),
        .ex_mem_valid_i    (ex_mem_d.valid),
        .mem_wb_valid_i    (mem_wb_d.valid),

        .pipe_instr_valid_o(pipe_instr_valid)
    );

  
  /****************************** PC STAGE **********************************/


	  always_comb begin
        pc_in_d.curr_pc   = pc_if_q.pc;
        pc_in_d.pc_sel    = rvxi_types_pkg::PC_NEXT;
        pc_in_d.target_pc = rvxi_config_pkg::RESET_PC;
    end
  
  
    rvxi_pc_stage #(
    	  .XLEN(XLEN)
    ) u_pc_stage (
      	.pc_in_i(pc_in_q),
      	.pc_if_o(pc_if_d)
    );

  
  /******************************** PC/IF ***********************************/

  
    always_comb begin
    	  pc_if_c0 = pc_if_d;
    end
  
  
    always_ff @(posedge clk_i or negedge rst_n_i) begin
    	if (!rst_n_i) begin
        	  pc_if_q <= '{
            	  valid:     1'b1,
                pc:        rvxi_config_pkg::RESET_PC,
                exception: '0
            };
        end
        else if (pipe_reg_en.pc_if_en) begin
            pc_if_q <= pc_if_d;
     	end
    end
  
  
  	rvxi_if_stage #(
      	.XLEN(XLEN)
    ) u_if_stage (
      	.pc_if_i(pc_if_q),
    	  .if_id_o(if_id_d)
	);

  
  	logic [IMEM_DATA_WIDTH-1:0] imem_instr;

    single_port_ram #(
      	.DATA_WIDTH(IMEM_DATA_WIDTH),
      	.DEPTH(IMEM_DEPTH)
    ) u_imem (
        .clk_i(clk_i),

        .rst_n_i(rst_n_i),
      	.en_i('1),
      
      	.addr_i(if_id_d.pc),
      	.wdata_i('0),
      	.wstrb_i('0),
      
      	.rdata_o(imem_instr)
    );
  
  
  /******************************** IF/ID ***********************************/

  
    always_comb begin
        if_id_c0 = if_id_d;
        if_id_c0.valid = pipe_instr_valid.if_id_valid;
      
      	if_id_c0.instr = imem_instr; 
    end
  
  
    register #(
      	.WIDTH($bits(if_id_c0))
    ) u_if_id_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.if_id_en),
      	.data_i  (if_id_c0),
      	.data_o  (if_id_q)
    );
  
  
  	rv32i_id_stage u_id_stage (
      	.if_id_i (if_id_q),
      	.id_ex_o (id_ex_x)
	);
  
  
  	rvxi_types_pkg::opcode_e instr_opcode;
  	assign instr_opcode = rvxi_types_pkg::opcode_e'(id_ex_x.instr[6:0]);
  
    logic [2:0] imm_src;

    assign imm_src[2] = (instr_opcode[2] & instr_opcode[4])
                      | (instr_opcode[3] & instr_opcode[6]);

    assign imm_src[1] = instr_opcode[5] & ~instr_opcode[2] & ~instr_opcode[4];

    assign imm_src[0] = instr_opcode[6]
                      | (~instr_opcode[2] & ~instr_opcode[5])
                      | (~instr_opcode[4] & ~instr_opcode[5]);

  
  	logic [XLEN-1:0] generated_imm;
  
  	rvxi_imm_gen #(
      	.XLEN(XLEN)
    ) u_imm_gen (
        .inst_i(id_ex_x.instr),
        .imm_src_i(imm_src),
        .imm_o(generated_imm)
    );
 
  	
  	always_comb begin
      	id_ex_d = id_ex_x;
      	id_ex_d.imm = generated_imm;
    end
  
  
  
  /******************************** ID/EX ***********************************/

  	
    always_comb begin
        id_ex_c0 = id_ex_d;
        id_ex_c0.valid = pipe_instr_valid.id_ex_valid;
    end
  
    
    register #(
      	.WIDTH($bits(id_ex_c1))
    ) u_id_ex_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.id_ex_en),
      	.data_i  (id_ex_c1),
      	.data_o  (id_ex_c2)
    );
  


  	// load-use hazard detection et management unit
    rvxi_interlock_management_unit #(
      	.XLEN(XLEN)
    ) u_interlock_mu (
      	.id_instr_i(id_ex_c0),
      	.ex_instr_i(id_ex_c2),
      	.pc_if_stall_o(pipe_stall_ctrl_c0.pc_if_stall),
      	.if_id_stall_o(pipe_stall_ctrl_c0.if_id_stall),
      	.id_ex_flush_o(pipe_flush_ctrl_c0.id_ex_flush)
    );
  
  
  
    // forwarding logic
  	logic [XLEN-1:0] rs1_fwd;
  	logic [XLEN-1:0] rs2_fwd;
  
    rvxi_bypass_management_unit #(
      	.XLEN(XLEN)
    ) u_bypass_mu (
      	.id_ex_i(id_ex_c2),
     	  .ex_mem_i(ex_mem_q),
      	.mem_wb_i(mem_wb_q),
        .fwd_rs1_data_o(rs1_fwd),
        .fwd_rs2_data_o(rs2_fwd)
    );
  
  
    always_comb begin
    	  id_ex_c3 = id_ex_c2;

        id_ex_c3.rs1_data = rs1_fwd;
        id_ex_c3.rs2_data = rs2_fwd;
 	  end
  
  
  	// branch logic
  	logic br_taken, br_misaligned;
  	logic [XLEN-1:0] br_target;
  
    rvxi_branch_management_unit #(
      	.XLEN(XLEN)
    ) u_branch_mu (
      	.id_ex_i(id_ex_c3),
        .taken_o(br_taken),
        .misaligned_o(br_misaligned),
        .target_o(br_target)
    );
  
  
    always_comb begin
      	id_ex_q = id_ex_c3;
        pc_in_q = pc_in_d;

        if (br_taken) begin
            if (br_misaligned) begin
              	if (id_ex_q.valid && !id_ex_q.exception.valid) begin
                  	id_ex_q.exception.valid = '1;
                  	id_ex_q.exception.cause = rvxi_types_pkg::EXC_INSTR_ADDR_MISALIGNED;
              		  id_ex_q.exception.tval  = br_target;
              	end
            end
            else begin
                pc_in_q.pc_sel    = rvxi_types_pkg::PC_TARGET;
                pc_in_q.target_pc = br_target;
            end
        end
    end
  
  
    rvxi_ex_stage #(
      	.XLEN(XLEN)
    ) u_ex_stage (
      	.id_ex_i  (id_ex_q),
      	.ex_mem_o (ex_mem_d)
	  );

  
	/******************************** EX/MEM **********************************/

  
    always_comb begin
        ex_mem_c0 = ex_mem_d;
        ex_mem_c0.valid = pipe_instr_valid.ex_mem_valid;
    end
  
  
    register #(
      	.WIDTH($bits(ex_mem_c0))
    ) u_ex_mem_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.ex_mem_en),
      	.data_i  (ex_mem_c0),
      	.data_o  (ex_mem_q)
    );


  
    rvxi_mem_stage #( 
      	.XLEN(XLEN)
    ) u_mem_stage (
      	.ex_mem_i    (ex_mem_q),
      	.dmem_ctrl_o (dmem_ctrl_c0),
      	.mem_wb_o 	 (mem_wb_x)
    );
  
  
  
  	logic [XLEN-1:0] dmem_rdata;
  
    single_port_ram #(
        .DATA_WIDTH(DMEM_DATA_WIDTH),
    	.DEPTH(DMEM_DEPTH)
    ) u_dmem (
        .clk_i	 (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (~(halt_req | (cpu_state_q == rvxi_types_pkg::CPU_HALTED))),

      	.addr_i  (dmem_ctrl_c0.addr),
      	.wdata_i (dmem_ctrl_c0.wdata),
      	.wstrb_i (dmem_ctrl_c0.wstrb),

        .rdata_o (dmem_rdata)
    );
  
  
  
  	logic [XLEN-1:0] dmem_fmt_rdata;
  
  	rvxi_load_formatter #( 
      	.XLEN(XLEN)
    ) u_load_formatter_stage (
        .addr_i(dmem_ctrl_c0.addr),
        .rdata_i(dmem_rdata),
        .funct3_i(ex_mem_q.mem_funct3),
      	.load_data_o(dmem_fmt_rdata)
    );
  
  
    
  	logic [XLEN-1:0] wb_none_data;
  	assign wb_none_data = '0;
  
    
  	logic [XLEN-1:0] wb_data_mux_bus [4];

    assign wb_data_mux_bus = '{
        wb_none_data,        // WB_NONE
        ex_mem_q.alu_result, // WB_ALU
        dmem_fmt_rdata, 	   // WB_MEM
      	ex_mem_q.pc_plus4    // WB_PC4
    };
  
  
  	logic [XLEN-1:0] wb_data_mux_out;
  
   	mux_nto1 #(
      	.NB_IN($size(wb_data_mux_bus)),
      	.DATA_WIDTH(XLEN)
    ) u_wb_data_dispatch_mux (
      	.sel_i(ex_mem_q.wb_sel),
        .data_i(wb_data_mux_bus),
      	.data_o(wb_data_mux_out)
    );
  
 
	  always_comb begin
    	  mem_wb_d = mem_wb_x;
		    mem_wb_d.wb_data = wb_data_mux_out; 
    end

  
	/******************************** MEM/WB *********************************/  

  
    always_comb begin
        mem_wb_c0 = mem_wb_d;
        mem_wb_c0.valid = pipe_instr_valid.mem_wb_valid;
    end
  

    register #(
      	.WIDTH($bits(mem_wb_c0))
    ) u_mem_wb_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.mem_wb_en),
      	.data_i  (mem_wb_c0),
      	.data_o  (mem_wb_q)
    );


  	rvxi_wb_stage #(
      	.XLEN(XLEN)
    ) u_wb_stage (
      	.mem_wb_i (mem_wb_q),
      	.wb_out_o (wb_out_c0)
    );
  
  
  /************************** EXCEPTION MANAGEMENT **************************/

  
  	rvxi_types_pkg::exception_directive_t resolution_directive;
  
  
  	rvxi_exception_dispatch_unit #(
    	  .XLEN(XLEN)
    ) u_exception_du (
      	.dispatch_en_i		   (wb_out_c0.valid),
      	.exception_info_i	   (wb_out_c0.exception),
      
      	.exception_directive_o (resolution_directive)
    );
  
  
  	rvxi_exception_resolution_unit #(
    	  .XLEN(XLEN)
    ) u_exception_ru (
        .exception_info_i	   (wb_out_c0.exception),
        .exception_directive_i (resolution_directive),

        .pipe_flush_ctrl_i 	   (pipe_flush_ctrl_c0),
        .pipe_stall_ctrl_i     (pipe_stall_ctrl_c0),

        .pipe_flush_ctrl_o 	   (pipe_flush_ctrl_c1),
        .pipe_stall_ctrl_o 	   (pipe_stall_ctrl_c1)
    );
  
  
    always_comb begin
      	pipe_stall_ctrl_c2 = pipe_stall_ctrl_c1;
      	pipe_stall_ctrl_c2.stall_all = pipe_stall_ctrl_c1.stall_all
                                  	 | (cpu_state_q == rvxi_types_pkg::CPU_HALTED);
    end


  /**************************** REGISTER FILE *******************************/

  
  	logic [XLEN-1:0] regf_wr_en;
  
    binary_to_onehot #(
      	.NB_OUTPUTS(XLEN),
      	.INPUT_WIDTH($clog2(XLEN))
    ) u_rd_decoder (
      	.binary_i(wb_out_c0.rd),
      	.onehot_o(regf_wr_en)
    );
  
  
  	logic [NUM_REGS-1:0][XLEN-1:0] regf_rd_data;

    rvxi_register_file #(
      	.XLEN(XLEN)
    ) u_register_file (
        .clk_i    (clk_i),
      	.en_i     (wb_out_c0.wr_en & ~(halt_req | (cpu_state_q == rvxi_types_pkg::CPU_HALTED))),
      	.rst_n_i  ({NUM_REGS{rst_n_i}}),
      	.wr_en_i  (regf_wr_en & {NUM_REGS{wb_out_c0.wr_en}}),
      	.wr_data_i({NUM_REGS{wb_out_c0.data}}),
        .rd_data_o(regf_rd_data)
    );
  

    always_comb begin
        id_ex_c1 = id_ex_c0;

        id_ex_c1.rs1_data = id_ex_c1.uses_rs1
      					          ? regf_rd_data[id_ex_c1.rs1] : '0;

        id_ex_c1.rs1_data = id_ex_c1.uses_rs2
      					          ? regf_rd_data[id_ex_c1.rs2] : '0;
    end
  
endmodule