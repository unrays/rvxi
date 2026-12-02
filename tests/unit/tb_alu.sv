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

module tb_alu;
    import rvxi_types_pkg::*;
    alu_op_e op; logic [31:0] a,b,out;
    rvxi_alu #(.XLEN(32)) dut(.op_i(op),.operand_a_i(a),.operand_b_i(b),.result_o(out));
    task automatic check(input alu_op_e o,input logic [31:0] x,y,e);
        op=o; a=x; b=y; #1; `RVXI_EQ(out,e,$sformatf("op=%0d a=%h b=%h",o,x,y))
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        check(ALU_ADD,7,5,12); check(ALU_ADD,32'hffffffff,1,0);
        check(ALU_SUB,5,7,32'hfffffffe); check(ALU_AND,32'hf0,32'h3c,32'h30);
        check(ALU_OR,32'hf0,32'h3c,32'hfc); check(ALU_XOR,32'hf0,32'h3c,32'hcc);
        check(ALU_SLL,1,33,2); check(ALU_SRL,32'h80000000,1,32'h40000000);
        check(ALU_SRA,32'h80000000,1,32'hc0000000);
        check(ALU_SLT,32'hffffffff,1,1); check(ALU_SLTU,32'hffffffff,1,0);
        check(ALU_PASS_B,123,456,456);
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
