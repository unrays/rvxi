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

module tb_interlock;
    import rvxi_types_pkg::*;

    id_ex_t id, ex;
    logic ps, fs, fl;

    rvxi_interlock_management_unit #(.XLEN(32)) dut(
        .id_instr_i(id),
        .ex_instr_i(ex),
        .pc_if_stall_o(ps),
        .if_id_stall_o(fs),
        .id_ex_flush_o(fl)
    );

    initial begin
        `RVXI_BEGIN_TEST

        id='0; ex='0;

        // ID: addi x6,x5,1
        id.valid=1;
        id.instr=32'h00128313;
        id.rs1=5;
        id.rd=6;
        id.uses_rs1=1;
        id.uses_rs2=0;
        id.reg_write=1;
        id.mem_op=MEM_NONE;

        // EX: load into x5
        ex.valid=1;
        ex.reg_write=1;
        ex.rd=5;
        ex.mem_op=MEM_LOAD;

        #1; `RVXI_EQ({ps,fs,fl},3'b111,"load-use rs1")

        ex.mem_op=MEM_NONE;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"ALU dependency is forwarded")

        ex.mem_op=MEM_LOAD; ex.rd=7;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"independent")

        ex.rd=5; id.valid=0;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"ID bubble")

        id.valid=1; ex.valid=0;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"EX bubble")

        ex.valid=1; id.uses_rs1=0;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"unused rs1")

        id.rs1=3; id.uses_rs1=1;
        id.rs2=5; id.uses_rs2=1;
        #1; `RVXI_EQ({ps,fs,fl},3'b111,"load-use rs2")

        id.uses_rs2=0;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"unused rs2")

        id.rs1=5; ex.reg_write=0;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"no register write")

        ex.reg_write=1; ex.rd=0; id.rs1=0;
        #1; `RVXI_EQ({ps,fs,fl},3'b000,"x0 dependency ignored")

        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
