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

module tb_ram;
    logic clk=0, rst=1, en=0; logic [31:0] addr=0,wd=0,rd; logic [3:0] strb=0;
    always #5 clk=~clk;
    single_port_ram #(.DATA_WIDTH(32),.DEPTH(16)) dut(.clk_i(clk),.rst_n_i(rst),.en_i(en),.addr_i(addr),.wdata_i(wd),.wstrb_i(strb),.rdata_o(rd));
    task automatic write_word(input logic [31:0] a,d,input logic [3:0] mask);
        @(negedge clk); addr=a; wd=d; strb=mask; en=1;
        @(posedge clk); #1;
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst=0; #1; `RVXI_EQ(rd,32'h0,"reset masks read")
        @(negedge clk); rst=1;
        write_word(0,32'h11223344,4'b1111); `RVXI_EQ(rd,32'h11223344,"word")
        write_word(0,32'h00aa0000,4'b0100); `RVXI_EQ(rd,32'h11aa3344,"byte lane")
        write_word(4,32'hdeadbeef,4'b1111); `RVXI_EQ(rd,32'hdeadbeef,"next word")
        @(negedge clk); en=0; addr=2; #1; `RVXI_EQ(rd,32'h11aa3344,"byte address to word index")
        @(posedge clk); #1; `RVXI_EQ(rd,32'h11aa3344,"disabled write")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
