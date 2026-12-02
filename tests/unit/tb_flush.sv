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

module tb_flush;
    import rvxi_types_pkg::*;
    pipe_flush_ctrl_t in; pipe_instr_valid_t out; logic [3:0] v;
    rvxi_pipeline_flush_unit dut(.pipe_flush_ctrl_i(in),.if_id_valid_i(v[3]),.id_ex_valid_i(v[2]),.ex_mem_valid_i(v[1]),.mem_wb_valid_i(v[0]),.pipe_instr_valid_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; v=4'b1111; #1; `RVXI_EQ(out,4'b1111,"pass")
        in.id_ex_flush=1; #1; `RVXI_EQ(out,4'b1011,"bubble ID/EX")
        in='0; in.flush_frontend=1; #1; `RVXI_EQ(out,4'b0011,"frontend flush")
        in.flush_all=1; #1; `RVXI_EQ(out,4'b0000,"flush all")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
