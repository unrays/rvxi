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

module tb_fetch;
    import rvxi_types_pkg::*;
    pc_if_t in; if_id_t out;
    rvxi_if_stage #(.XLEN(32)) dut(.pc_if_i(in),.if_id_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.pc=32'h20; #1;
        `RVXI_EQ(out.pc,in.pc,"PC pass") `RVXI_EQ(out.valid,1'b1,"valid") `RVXI_EQ(out.exception.valid,1'b0,"aligned")
        in.pc=32'h22; #1; `RVXI_EQ(out.exception.valid,1'b1,"misaligned")
        `RVXI_EQ(out.exception.cause,EXC_INSTR_ADDR_MISALIGNED,"cause") `RVXI_EQ(out.exception.tval,32'h22,"tval")
        in.exception.valid=1; in.exception.cause=EXC_INSTR_ACCESS_FAULT; in.exception.tval=32'h99; #1;
        `RVXI_EQ(out.exception,in.exception,"preserve prior exception")
        in.valid=0; #1; `RVXI_EQ(out.valid,1'b0,"bubble")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
