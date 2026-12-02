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

module tb_wb;
    import rvxi_types_pkg::*;
    mem_wb_t in; wb_out_t out;
    rvxi_wb_stage #(.XLEN(32)) dut(.mem_wb_i(in),.wb_out_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.reg_write=1; in.rd=5; in.wb_data=32'habcdef01; #1;
        `RVXI_EQ(out.valid,1'b1,"valid") `RVXI_EQ(out.wr_en,1'b1,"write enable") `RVXI_EQ(out.data,in.wb_data,"data") `RVXI_EQ(out.rd,5'd5,"rd")
        in.rd=0; #1; `RVXI_EQ(out.wr_en,1'b0,"x0")
        in.rd=5; in.valid=0; #1; `RVXI_EQ(out.wr_en,1'b0,"bubble")
        in.valid=1; in.reg_write=0; in.exception.valid=1; in.exception.cause=EXC_BREAKPOINT; #1;
        `RVXI_EQ(out.wr_en,1'b0,"no write") `RVXI_EQ(out.exception,in.exception,"exception pass")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
