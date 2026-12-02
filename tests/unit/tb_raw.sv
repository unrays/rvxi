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

module tb_raw;
    logic [4:0] a,b,rd; logic ea,eb,we,ha,hb;
    rvxi_raw_detection_unit #(.XLEN(32)) dut(.rs1_i(a),.rs2_i(b),.rs1_en_i(ea),.rs2_en_i(eb),.rd_i(rd),.rd_we_i(we),.rs1_raw_hazard_o(ha),.rs2_raw_hazard_o(hb));
    initial begin
        `RVXI_BEGIN_TEST
        a=3; b=4; rd=3; ea=1; eb=1; we=1; #1; `RVXI_EQ({ha,hb},2'b10,"rs1")
        rd=4; #1; `RVXI_EQ({ha,hb},2'b01,"rs2")
        eb=0; #1; `RVXI_EQ({ha,hb},2'b00,"unused source")
        ea=1; rd=3; we=0; #1; `RVXI_EQ({ha,hb},2'b00,"no write")
        we=1; a=0; rd=0; #1; `RVXI_EQ({ha,hb},2'b00,"x0")
        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
