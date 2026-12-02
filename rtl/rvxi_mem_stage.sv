// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module rvxi_mem_stage #(
	parameter int unsigned XLEN  
) (
    input  rvxi_types_pkg::ex_mem_t    ex_mem_i,
  	output rvxi_types_pkg::dmem_ctrl_t dmem_ctrl_o,
  	output rvxi_types_pkg::mem_wb_t    mem_wb_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
    assign mem_wb_o.valid = ex_mem_i.valid;

    assign mem_wb_o.pc = ex_mem_i.pc;
    assign mem_wb_o.instr = ex_mem_i.instr;
  
  	assign mem_wb_o.rd = ex_mem_i.rd;
  	assign mem_wb_o.reg_write = ex_mem_i.reg_write;
  

  
  
   	localparam int unsigned NUM_BYTE_LANES = XLEN / 8;
  
    localparam int unsigned BYTE_OFFSET_WIDTH = $clog2(XLEN / 8);
    localparam int unsigned ACCESS_SIZE_WIDTH = BYTE_OFFSET_WIDTH + 1;
  	
  
    logic [ACCESS_SIZE_WIDTH-1:0] access_size;
  	assign access_size = ACCESS_SIZE_WIDTH'(1) << ex_mem_i.mem_funct3[1:0];
  
  
  	logic [NUM_BYTE_LANES-1:0] byte_mask;
  	assign byte_mask = (1 << access_size) - 1; // low bit mask generation, 0100 vers 0011 par exemple
  
  
  	logic [BYTE_OFFSET_WIDTH-1:0] lane_offset;
  	assign lane_offset = ex_mem_i.alu_result[BYTE_OFFSET_WIDTH-1:0];
      
      
  
    
  	logic addr_aligned;
  	assign addr_aligned = (lane_offset % access_size) == 0;
  
      
    logic [NUM_BYTE_LANES-1:0] dmem_store_wstrb;
  	assign dmem_store_wstrb =  byte_mask << lane_offset;
 
  
  	logic [NUM_BYTE_LANES-1:0] dmem_wstrb_mux_bus [3];
  
    assign dmem_wstrb_mux_bus = '{
        '0,               // NONE
        '0,               // LOAD
        dmem_store_wstrb  // STORE
    };
  
  
  	logic [NUM_BYTE_LANES-1:0] dmem_wstrb;
  
    mux_nto1 #(
      	.NB_IN($size(dmem_wstrb_mux_bus)),
     	.DATA_WIDTH(NUM_BYTE_LANES)
    ) u_dmem_wstrb_mux (
      	.sel_i(ex_mem_i.mem_op),
        .data_i(dmem_wstrb_mux_bus),
      	.data_o(dmem_wstrb)
    );
  
  	assign dmem_ctrl_o.wstrb = dmem_wstrb
      						 & {NUM_BYTE_LANES{ex_mem_i.valid}}
      						 & {NUM_BYTE_LANES{addr_aligned}}
      						 & {NUM_BYTE_LANES{~ex_mem_i.exception.valid}};


  
  
  	rvxi_types_pkg::exception_info_t st_addr_misalign_exc; 
  	rvxi_types_pkg::exception_info_t ld_addr_misalign_exc;
  
  	assign st_addr_misalign_exc = '{
        valid : '1,
        cause : rvxi_types_pkg::EXC_STORE_ADDR_MISALIGNED,
      	tval  : ex_mem_i.alu_result
    };
  
    assign ld_addr_misalign_exc = '{
        valid : '1,
        cause : rvxi_types_pkg::EXC_LOAD_ADDR_MISALIGNED,
      	tval  : ex_mem_i.alu_result
    };
  
  	
  	logic [$bits(rvxi_types_pkg::exception_info_t)-1:0] addr_align_exc_mux_bus [3];
  
    assign addr_align_exc_mux_bus = '{
        ex_mem_i.exception,   // NONE
        ld_addr_misalign_exc, // LOAD
        st_addr_misalign_exc  // STORE
    };
    
  
  	logic [$bits(ex_mem_i.mem_op)-1:0] align_exc_mux_sel;
  	assign align_exc_mux_sel = ex_mem_i.mem_op
    					     & {$bits(rvxi_types_pkg::mem_op_e){~addr_aligned}}
   						     & {$bits(rvxi_types_pkg::mem_op_e){~ex_mem_i.exception.valid}};
  
    mux_nto1 #(
      	.NB_IN($size(addr_align_exc_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::exception_info_t))
    ) u_addr_align_exc_mux (
        .sel_i(align_exc_mux_sel),
        .data_i(addr_align_exc_mux_bus),
      	.data_o(mem_wb_o.exception)
    );
  	
  
  
  
    assign dmem_ctrl_o.addr = ex_mem_i.alu_result;
  	assign dmem_ctrl_o.wdata = ex_mem_i.store_data << (lane_offset * 8);
      
endmodule