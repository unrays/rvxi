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

module tb_imm;
    logic [31:0] ins,out; logic [2:0] sel;
    rvxi_imm_gen #(.XLEN(32)) dut(.inst_i(ins),.imm_src_i(sel),.imm_o(out));
    task automatic check(input logic [2:0] s,input logic [31:0] i,e);
        sel=s; ins=i; #1; `RVXI_EQ(out,e,$sformatf("imm type=%0d instr=%h",s,i))
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        check(0,32'h003100b3,0); // add
        check(1,32'hff900093,32'hfffffff9); // addi -7
        check(2,32'hfe312e23,32'hfffffffc); // sw -4(x2)
        check(3,32'h00000463,8); // beq +8
        check(3,32'hfe000ee3,32'hfffffffc); // beq -4
        check(4,32'habcde0b7,32'habcde000); // lui
        check(5,32'h008000ef,8); // jal +8
        check(5,32'hffdff0ef,32'hfffffffc); // jal -4
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
