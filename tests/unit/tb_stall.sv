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

module tb_stall;
    import rvxi_types_pkg::*;
    pipe_stall_ctrl_t in; logic a,b,c,d,e;
    rvxi_pipeline_stall_unit dut(.pipe_stall_ctrl_i(in),.pc_if_en_o(a),.if_id_en_o(b),.id_ex_en_o(c),.ex_mem_en_o(d),.mem_wb_en_o(e));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; #1; `RVXI_EQ({a,b,c,d,e},5'b11111,"run")
        in.pc_if_stall=1; in.if_id_stall=1; #1; `RVXI_EQ({a,b,c,d,e},5'b00111,"load-use hold")
        in.stall_all=1; #1; `RVXI_EQ({a,b,c,d,e},5'b00000,"halt")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
