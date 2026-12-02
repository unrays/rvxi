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

module tb_execute;
    import rvxi_types_pkg::*;
    id_ex_t in; ex_mem_t out;
    rvxi_ex_stage #(.XLEN(32)) dut(.id_ex_i(in),.ex_mem_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.pc=32'h20; in.rd=5; in.reg_write=1; in.wb_sel=WB_ALU;
        in.alu_op=ALU_ADD; in.alu_a_sel=ALU_A_RS1; in.alu_b_sel=ALU_B_IMM; in.rs1_data=10; in.imm=7; #1;
        `RVXI_EQ(out.alu_result,32'd17,"ADD immediate") `RVXI_EQ(out.pc_plus4,32'h24,"PC+4") `RVXI_EQ(out.rd,5'd5,"rd") `RVXI_EQ(out.valid,1'b1,"valid")
        in.alu_a_sel=ALU_A_PC; #1; `RVXI_EQ(out.alu_result,32'h27,"PC operand")
        in.alu_a_sel=ALU_A_RS1; in.alu_b_sel=ALU_B_RS2; in.rs2_data=3; in.alu_op=ALU_SUB; #1; `RVXI_EQ(out.alu_result,32'd7,"SUB")
        in.mem_op=MEM_STORE; in.rs2_data=32'hdeadbeef; #1; `RVXI_EQ(out.store_data,32'hdeadbeef,"store payload")
        in.valid=0; #1; `RVXI_EQ(out.valid,1'b0,"bubble")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
