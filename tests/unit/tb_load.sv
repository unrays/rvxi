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

module tb_load;
    logic [31:0] addr,data,out; logic [2:0] f;
    rvxi_load_formatter #(.XLEN(32)) dut(.addr_i(addr),.rdata_i(data),.funct3_i(f),.load_data_o(out));
    task automatic check(input logic [31:0] a,input logic [2:0] fn,input logic [31:0] e);
        addr=a; f=fn; #1; `RVXI_EQ(out,e,$sformatf("addr=%h funct3=%h",a,fn))
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        data=32'h80ff7f01;
        check(0,2,32'h80ff7f01); check(0,0,1); check(1,0,32'h7f);
        check(2,0,32'hffffffff); check(3,0,32'hffffff80); check(3,4,32'h80);
        check(2,1,32'hffff80ff); check(2,5,32'h000080ff);
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
