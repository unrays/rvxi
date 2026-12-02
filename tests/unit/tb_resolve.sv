// AI disclosure: AI-generated code is strictly limited to the testbenches.
// All CPU architecture, design decisions, and RTL implementations are
// the original work of the author.

`timescale 1ns/1ps

`define RVXI_EQ(ACTUAL, EXPECTED, LABEL) \
    if ((ACTUAL) !== (EXPECTED)) begin \
        $fatal(1, "%m at %0t | %s: got %h expected %h", $time, LABEL, ACTUAL, EXPECTED); \
    end
`define RVXI_BEGIN_TEST \
    $display("START %m"); \
    if (!$test$plusargs("NO_TRACE")) begin \
        $dumpfile("dump.vcd"); $dumpvars; \
    end
`define RVXI_END_TEST $display("PASS %m"); $finish;

module tb_resolve;
    import rvxi_types_pkg::*;
    exception_info_t exc; exception_directive_t directive; pipe_flush_ctrl_t fi,fo; pipe_stall_ctrl_t si,so;
    rvxi_exception_resolution_unit #(.XLEN(32)) dut(.exception_info_i(exc),.exception_directive_i(directive),.pipe_flush_ctrl_i(fi),.pipe_stall_ctrl_i(si),.pipe_flush_ctrl_o(fo),.pipe_stall_ctrl_o(so));
    initial begin
        `RVXI_BEGIN_TEST
        exc='0; directive='0; fi='0; si='0; fi.id_ex_flush=1; si.pc_if_stall=1; #1;
        `RVXI_EQ(fo,fi,"preserve flush") `RVXI_EQ(so,si,"preserve stall")
        directive.source_valid=1; directive.resolution=EXC_RES_HALT; #1; `RVXI_EQ(fo,fi,"no exception")
        exc.valid=1; #1; `RVXI_EQ(fo.flush_all,1'b1,"halt flush") `RVXI_EQ(so.stall_all,1'b1,"halt stall")
        directive.source_valid=0; #1; `RVXI_EQ(fo,fi,"disabled") `RVXI_EQ(so,si,"disabled")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
