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

module tb_register;
    logic clk=0, rst=1, en=0; logic [31:0] d=0,q;
    always #5 clk=~clk;
    register #(.WIDTH(32)) dut(.clk_i(clk),.rst_n_i(rst),.en_i(en),.data_i(d),.data_o(q));
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst=0; #1; `RVXI_EQ(q,32'h0,"reset")
        @(negedge clk); rst=1; en=1; d=32'hdeadbeef;
        @(posedge clk); #1; `RVXI_EQ(q,32'hdeadbeef,"capture")
        @(negedge clk); en=0; d=32'h12345678;
        @(posedge clk); #1; `RVXI_EQ(q,32'hdeadbeef,"hold")
        @(negedge clk); en=1;
        @(posedge clk); #1; `RVXI_EQ(q,32'h12345678,"capture again")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
