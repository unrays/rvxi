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

module tb_bypass;
    import rvxi_types_pkg::*;
    id_ex_t id; ex_mem_t ex; mem_wb_t wb; logic [31:0] a,b;
    rvxi_bypass_management_unit #(.XLEN(32)) dut(.id_ex_i(id),.ex_mem_i(ex),.mem_wb_i(wb),.fwd_rs1_data_o(a),.fwd_rs2_data_o(b));
    initial begin
        `RVXI_BEGIN_TEST
        id='0; ex='0; wb='0; id.valid=1; id.uses_rs1=1; id.uses_rs2=1; id.rs1=3; id.rs2=4; id.rs1_data=10; id.rs2_data=20; #1;
        `RVXI_EQ(a,32'd10,"base rs1") `RVXI_EQ(b,32'd20,"base rs2")
        wb.valid=1; wb.reg_write=1; wb.rd=3; wb.wb_data=30; #1; `RVXI_EQ(a,32'd30,"MEM/WB")
        ex.valid=1; ex.reg_write=1; ex.rd=3; ex.wb_sel=WB_ALU; ex.alu_result=40; #1; `RVXI_EQ(a,32'd40,"EX/MEM priority")
        ex.rd=4; ex.wb_sel=WB_PC4; ex.pc_plus4=44; #1; `RVXI_EQ(a,32'd30,"rs1 MEM/WB") `RVXI_EQ(b,32'd44,"rs2 link")
        ex.valid=0; #1; `RVXI_EQ(b,32'd20,"invalid producer")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
