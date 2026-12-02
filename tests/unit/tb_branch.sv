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

module tb_branch;
    import rvxi_types_pkg::*;
    id_ex_t in; logic taken,mis; logic [31:0] target;
    rvxi_branch_management_unit #(.XLEN(32)) dut(.id_ex_i(in),.taken_o(taken),.misaligned_o(mis),.target_o(target));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.pc=32'h20; in.imm=8; in.rs1_data=5; in.rs2_data=5; in.branch=BR_EQ; #1;
        `RVXI_EQ(taken,1'b1,"BEQ taken") `RVXI_EQ(target,32'h28,"PC relative") `RVXI_EQ(mis,1'b0,"aligned")
        in.branch=BR_NE; #1; `RVXI_EQ(taken,1'b0,"BNE not taken")
        in.rs1_data=32'hffffffff; in.rs2_data=1; in.branch=BR_LT; #1; `RVXI_EQ(taken,1'b1,"signed LT")
        in.branch=BR_LTU; #1; `RVXI_EQ(taken,1'b0,"unsigned LT")
        in.branch=BR_GE; #1; `RVXI_EQ(taken,1'b0,"signed GE")
        in.branch=BR_GEU; #1; `RVXI_EQ(taken,1'b1,"unsigned GE")
        in.branch=BR_JAL; in.imm=32'hfffffffc; #1; `RVXI_EQ(taken,1'b1,"JAL") `RVXI_EQ(target,32'h1c,"negative offset")
        in.branch=BR_JALR; in.rs1_data=32'h41; in.imm=0; #1; `RVXI_EQ(target,32'h40,"JALR bit0 cleared")
        in.imm=2; #1; `RVXI_EQ(mis,1'b1,"misaligned target")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
