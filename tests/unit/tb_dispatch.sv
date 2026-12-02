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

module tb_dispatch;
    import rvxi_types_pkg::*;
    exception_info_t in; exception_directive_t out; logic en;
    rvxi_exception_dispatch_unit #(.XLEN(32)) dut(.dispatch_en_i(en),.exception_info_i(in),.exception_directive_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; en=1; in.cause=EXC_BREAKPOINT; #1; `RVXI_EQ(out.source_valid,1'b1,"dispatch valid") `RVXI_EQ(out.resolution,EXC_RES_HALT,"breakpoint halt")
        in.cause=EXC_ECALL_M_MODE; #1; `RVXI_EQ(out.resolution,EXC_RES_HALT,"ecall halt")
        in.cause=EXC_LOAD_ADDR_MISALIGNED; #1; `RVXI_EQ(out.resolution,EXC_RES_HALT,"bad load halt")
        en=0; #1; `RVXI_EQ(out.source_valid,1'b0,"disabled")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
