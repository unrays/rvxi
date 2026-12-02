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

module tb_pc;
    import rvxi_types_pkg::*;
    pc_in_t in; pc_if_t out;
    rvxi_pc_stage #(.XLEN(32)) dut(.pc_in_i(in),.pc_if_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.curr_pc=32'h20; in.pc_sel=PC_NEXT; #1;
        `RVXI_EQ(out.pc,32'h24,"sequential") `RVXI_EQ(out.valid,1'b1,"valid")
        in.pc_sel=PC_TARGET; in.target_pc=32'h100; #1; `RVXI_EQ(out.pc,32'h100,"redirect")
        in.pc_sel=PC_NEXT; in.curr_pc=32'hfffffffc; #1; `RVXI_EQ(out.pc,32'h0,"wrap")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
