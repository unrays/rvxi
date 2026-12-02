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

module tb_onehot;
    logic [4:0] sel; logic [31:0] out;
    binary_to_onehot #(.NB_OUTPUTS(32)) dut(.binary_i(sel),.onehot_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        for (int i=0;i<32;i++) begin
            sel=5'(i); #1; `RVXI_EQ(out,32'h1<<i,$sformatf("sel=%0d",i))
        end
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
