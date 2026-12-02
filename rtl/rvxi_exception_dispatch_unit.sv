// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file      
                                                                     
module rvxi_exception_dispatch_unit #(
	  parameter int unsigned XLEN // useless??                                        	
) (
    input  logic                 				         dispatch_en_i,
  	input  rvxi_types_pkg::exception_info_t 	   exception_info_i,
  
	  output rvxi_types_pkg::exception_directive_t exception_directive_o
);
  
    initial begin
   		  assert (XLEN == 32 || XLEN == 64)
        	  else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
 	  assign exception_directive_o.source_valid = dispatch_en_i;

    
  	localparam int unsigned NB_IN 	  = 2 ** $bits(rvxi_types_pkg::exception_code_e);
  	localparam int unsigned RES_WIDTH = $bits(rvxi_types_pkg::exception_resolution_e);
  
  	logic [$clog2(NB_IN)-1:0] dispatch_sel;
	  assign dispatch_sel = exception_info_i.cause;
  
  
  	logic [RES_WIDTH-1:0] dispatch_mux_bus [NB_IN-1:0];

    assign dispatch_mux_bus = '{
        rvxi_types_pkg::EXC_RES_HALT, //  0 - EXC_INSTR_ADDR_MISALIGNED
        rvxi_types_pkg::EXC_RES_HALT, //  1 - EXC_INSTR_ACCESS_FAULT
        rvxi_types_pkg::EXC_RES_HALT, //  2 - EXC_ILLEGAL_INSTR
        rvxi_types_pkg::EXC_RES_HALT, //  3 - EXC_BREAKPOINT
        rvxi_types_pkg::EXC_RES_HALT, //  4 - EXC_LOAD_ADDR_MISALIGNED
        rvxi_types_pkg::EXC_RES_HALT, //  5 - EXC_LOAD_ACCESS_FAULT
        rvxi_types_pkg::EXC_RES_HALT, //  6 - EXC_STORE_ADDR_MISALIGNED
        rvxi_types_pkg::EXC_RES_HALT, //  7 - EXC_STORE_ACCESS_FAULT
        rvxi_types_pkg::EXC_RES_HALT, //  8 - EXC_ECALL_U_MODE
        rvxi_types_pkg::EXC_RES_HALT, //  9 - EXC_ECALL_S_MODE
        rvxi_types_pkg::EXC_RES_NONE, // 10 - Reserved
        rvxi_types_pkg::EXC_RES_HALT, // 11 - EXC_ECALL_M_MODE
        rvxi_types_pkg::EXC_RES_HALT, // 12 - EXC_INSTR_PAGE_FAULT
        rvxi_types_pkg::EXC_RES_HALT, // 13 - EXC_LOAD_PAGE_FAULT
        rvxi_types_pkg::EXC_RES_NONE, // 14 - Reserved
        rvxi_types_pkg::EXC_RES_HALT, // 15 - EXC_STORE_PAGE_FAULT
        rvxi_types_pkg::EXC_RES_NONE, // 16 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 17 - Reserved
        rvxi_types_pkg::EXC_RES_HALT, // 18 - EXC_SOFTWARE_CHECK
        rvxi_types_pkg::EXC_RES_HALT, // 19 - EXC_HARDWARE_ERROR
        rvxi_types_pkg::EXC_RES_NONE, // 20 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 21 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 22 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 23 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 24 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 25 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 26 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 27 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 28 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 29 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 30 - Reserved
        rvxi_types_pkg::EXC_RES_NONE  // 31 - Reserved
    };
  
  	mux_nto1 #(
        .NB_IN(NB_IN),
     	  .DATA_WIDTH(RES_WIDTH)
    ) u_exc_dispatch_mux (
      	.sel_i(dispatch_sel),
        .data_i(dispatch_mux_bus),
      	.data_o(exception_directive_o.resolution)
    );
                                        
endmodule