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

module tb_regfile;
    logic clk=0; logic [31:0] rst='1, we='0;
    logic [31:0][31:0] wd='0,rd;
    always #5 clk=~clk;
    rvxi_register_file #(.XLEN(32)) dut(.clk_i(clk),.en_i(1'b1),.rst_n_i(rst),.wr_en_i(we),.wr_data_i(wd),.rd_data_o(rd));
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst='0; #1; `RVXI_EQ(rd,'0,"reset all")
        @(negedge clk); rst='1; we=32'h80000002; wd[1]=32'h1234; wd[31]=32'h9876;
        @(posedge clk); #1; `RVXI_EQ(rd[1],32'h1234,"x1") `RVXI_EQ(rd[31],32'h9876,"x31")
        @(negedge clk); we=0; wd='0;
        @(posedge clk); #1; `RVXI_EQ(rd[1],32'h1234,"hold") `RVXI_EQ(rd[0],32'h0,"x0 untouched")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
