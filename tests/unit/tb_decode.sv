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

module tb_decode;
    import rvxi_types_pkg::*;
    if_id_t in; id_ex_t out;
    rv32i_id_stage dut(.if_id_i(in),.id_ex_o(out));
    task automatic set_instr(input logic [31:0] ins);
        in='0; in.valid=1; in.pc=32'h40; in.instr=ins; #1;
        `RVXI_EQ(out.valid,1'b1,"valid") `RVXI_EQ(out.pc,in.pc,"PC") `RVXI_EQ(out.instr,ins,"instruction")
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        set_instr(32'h00500093); // addi x1,x0,5
        `RVXI_EQ(out.rd,5'd1,"rd") `RVXI_EQ(out.rs1,5'd0,"rs1") `RVXI_EQ(out.alu_op,ALU_ADD,"ADD")
        `RVXI_EQ(out.alu_b_sel,ALU_B_IMM,"immediate") `RVXI_EQ(out.reg_write,1'b1,"write") `RVXI_EQ(out.wb_sel,WB_ALU,"WB")
        set_instr(32'h403100b3); // sub x1,x2,x3
        `RVXI_EQ(out.rs1,5'd2,"rs1") `RVXI_EQ(out.rs2,5'd3,"rs2") `RVXI_EQ(out.uses_rs2,1'b1,"uses rs2") `RVXI_EQ(out.alu_op,ALU_SUB,"SUB")
        set_instr(32'h00412083); `RVXI_EQ(out.mem_op,MEM_LOAD,"LW") `RVXI_EQ(out.wb_sel,WB_MEM,"load WB")
        set_instr(32'h00312223); `RVXI_EQ(out.mem_op,MEM_STORE,"SW") `RVXI_EQ(out.reg_write,1'b0,"store no WB")
        set_instr(32'h00000463); `RVXI_EQ(out.branch,BR_EQ,"BEQ")
        set_instr(32'h123450b7); `RVXI_EQ(out.alu_op,ALU_PASS_B,"LUI")
        set_instr(32'h12345097); `RVXI_EQ(out.alu_a_sel,ALU_A_PC,"AUIPC")
        set_instr(32'h008000ef); `RVXI_EQ(out.branch,BR_JAL,"JAL") `RVXI_EQ(out.wb_sel,WB_PC4,"link")
        set_instr(32'h000100e7); `RVXI_EQ(out.branch,BR_JALR,"JALR")
        set_instr(32'h00100073); `RVXI_EQ(out.exception.valid,1'b1,"EBREAK exception") `RVXI_EQ(out.exception.cause,EXC_BREAKPOINT,"cause")
        set_instr(32'h00000073); `RVXI_EQ(out.exception.valid,1'b1,"ECALL exception") `RVXI_EQ(out.exception.cause,EXC_ECALL_M_MODE,"cause")
        in.valid=0; #1; `RVXI_EQ(out.valid,1'b0,"bubble")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
