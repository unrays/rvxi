// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file                                   
                                        
module rvxi_exception_resolution_unit #(
	parameter int unsigned XLEN                                         	
) (
  	input  rvxi_types_pkg::exception_info_t 	 exception_info_i,
  	input  rvxi_types_pkg::exception_directive_t exception_directive_i,
  
  	input  rvxi_types_pkg::pipe_flush_ctrl_t pipe_flush_ctrl_i,
  	input  rvxi_types_pkg::pipe_stall_ctrl_t pipe_stall_ctrl_i,

  	output rvxi_types_pkg::pipe_flush_ctrl_t pipe_flush_ctrl_o,
  	output rvxi_types_pkg::pipe_stall_ctrl_t pipe_stall_ctrl_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
  	// EXC_RES_HALT resolution
  
  	rvxi_types_pkg::pipe_flush_ctrl_t halt_flush_ctrl;
  	rvxi_types_pkg::pipe_stall_ctrl_t halt_stall_ctrl;
  	
    always_comb begin
      	halt_flush_ctrl = pipe_flush_ctrl_i;
        halt_stall_ctrl = pipe_stall_ctrl_i;

      	halt_flush_ctrl.flush_all = 1'b1;
      	halt_stall_ctrl.stall_all = 1'b1;
    end
  
  
  	// EXC_RES_TRAP resolution (unimplemented)

    rvxi_types_pkg::pipe_flush_ctrl_t trap_flush_ctrl;
    rvxi_types_pkg::pipe_stall_ctrl_t trap_stall_ctrl;

    assign trap_flush_ctrl = halt_flush_ctrl;
    assign trap_stall_ctrl = halt_stall_ctrl;


  	// EXC_RES_RETRY resolution (unimplemented)  

    rvxi_types_pkg::pipe_flush_ctrl_t retry_flush_ctrl;
    rvxi_types_pkg::pipe_stall_ctrl_t retry_stall_ctrl;

    assign retry_flush_ctrl = halt_flush_ctrl;
    assign retry_stall_ctrl = halt_stall_ctrl;
  
  
 	// using a mux would have been preferable for the sake of homogeneity
	// the problem is that it is not really extensible
  
    always_comb begin
        pipe_flush_ctrl_o = pipe_flush_ctrl_i;
        pipe_stall_ctrl_o = pipe_stall_ctrl_i;

        if (exception_directive_i.source_valid && exception_info_i.valid) begin

            case (exception_directive_i.resolution)

                rvxi_types_pkg::EXC_RES_HALT: begin
                    pipe_flush_ctrl_o = halt_flush_ctrl;
                    pipe_stall_ctrl_o = halt_stall_ctrl;
                end

                rvxi_types_pkg::EXC_RES_TRAP: begin
                    pipe_flush_ctrl_o = trap_flush_ctrl;
                    pipe_stall_ctrl_o = trap_stall_ctrl;
                end

                rvxi_types_pkg::EXC_RES_RETRY: begin
                    pipe_flush_ctrl_o = retry_flush_ctrl;
                    pipe_stall_ctrl_o = retry_stall_ctrl;
                end

                rvxi_types_pkg::EXC_RES_NONE: begin
                end

                default: begin
                    pipe_flush_ctrl_o = halt_flush_ctrl;
                    pipe_stall_ctrl_o = halt_stall_ctrl;
                end

            endcase
        end
    end
  
endmodule