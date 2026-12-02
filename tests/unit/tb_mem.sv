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

module tb_mem;
    import rvxi_types_pkg::*;
    ex_mem_t in; dmem_ctrl_t ctrl; mem_wb_t out;
    rvxi_mem_stage #(.XLEN(32)) dut(.ex_mem_i(in),.dmem_ctrl_o(ctrl),.mem_wb_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.mem_op=MEM_STORE; in.mem_funct3=2; in.alu_result=4; in.store_data=32'h11223344; #1;
        `RVXI_EQ(ctrl.addr,32'd4,"address") `RVXI_EQ(ctrl.wstrb,4'b1111,"SW mask") `RVXI_EQ(ctrl.wdata,32'h11223344,"SW payload")
        in.mem_funct3=0; in.alu_result=1; #1; `RVXI_EQ(ctrl.wstrb,4'b0010,"SB mask") `RVXI_EQ(ctrl.wdata[15:8],8'h44,"SB lane")
        in.mem_funct3=1; in.alu_result=2; #1; `RVXI_EQ(ctrl.wstrb,4'b1100,"SH mask") `RVXI_EQ(ctrl.wdata[31:16],16'h3344,"SH lane")
        in.mem_funct3=2; in.alu_result=2; #1; `RVXI_EQ(ctrl.wstrb,4'b0,"misaligned store blocked") `RVXI_EQ(out.exception.valid,1'b1,"exception") `RVXI_EQ(out.exception.cause,EXC_STORE_ADDR_MISALIGNED,"cause") `RVXI_EQ(out.exception.tval,32'd2,"tval")
        in.mem_op=MEM_LOAD; #1; `RVXI_EQ(ctrl.wstrb,4'b0,"load no write") `RVXI_EQ(out.exception.cause,EXC_LOAD_ADDR_MISALIGNED,"load cause")
        in.mem_op=MEM_STORE; in.alu_result=4; in.valid=0; #1; `RVXI_EQ(ctrl.wstrb,4'b0,"bubble no write")
        in.valid=1; in.exception.valid=1; in.exception.cause=EXC_BREAKPOINT; #1; `RVXI_EQ(ctrl.wstrb,4'b0,"prior exception blocks write") `RVXI_EQ(out.exception,in.exception,"prior exception")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
