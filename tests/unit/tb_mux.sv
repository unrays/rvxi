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

module tb_mux;
    logic [$clog2(2)-1:0] sel2; logic [31:0] in2[2], out2;
    mux_nto1 #(.NB_IN(2),.DATA_WIDTH(32)) m2(.sel_i(sel2),.data_i(in2),.data_o(out2));
    logic [$clog2(3)-1:0] sel3; logic [31:0] in3[3], out3;
    mux_nto1 #(.NB_IN(3),.DATA_WIDTH(32)) m3(.sel_i(sel3),.data_i(in3),.data_o(out3));
    logic [$clog2(4)-1:0] sel4; logic [31:0] in4[4], out4;
    mux_nto1 #(.NB_IN(4),.DATA_WIDTH(32)) m4(.sel_i(sel4),.data_i(in4),.data_o(out4));
    logic [$clog2(6)-1:0] sel6; logic [31:0] in6[6], out6;
    mux_nto1 #(.NB_IN(6),.DATA_WIDTH(32)) m6(.sel_i(sel6),.data_i(in6),.data_o(out6));
    logic [$clog2(8)-1:0] sel8; logic [31:0] in8[8], out8;
    mux_nto1 #(.NB_IN(8),.DATA_WIDTH(32)) m8(.sel_i(sel8),.data_i(in8),.data_o(out8));
    logic [$clog2(9)-1:0] sel9; logic [31:0] in9[9], out9;
    mux_nto1 #(.NB_IN(9),.DATA_WIDTH(32)) m9(.sel_i(sel9),.data_i(in9),.data_o(out9));
    logic [$clog2(11)-1:0] sel11; logic [31:0] in11[11], out11;
    mux_nto1 #(.NB_IN(11),.DATA_WIDTH(32)) m11(.sel_i(sel11),.data_i(in11),.data_o(out11));
    logic [$clog2(16)-1:0] sel16; logic [31:0] in16[16], out16;
    mux_nto1 #(.NB_IN(16),.DATA_WIDTH(32)) m16(.sel_i(sel16),.data_i(in16),.data_o(out16));
    logic [$clog2(32)-1:0] sel32; logic [31:0] in32[32], out32;
    mux_nto1 #(.NB_IN(32),.DATA_WIDTH(32)) m32(.sel_i(sel32),.data_i(in32),.data_o(out32));

    initial begin
        `RVXI_BEGIN_TEST
        for (int i=0;i<2;i++) in2[i]=32'h1000+32'(i);
        for (int i=0;i<2;i++) begin sel2=1'(i); #1; `RVXI_EQ(out2,in2[i],$sformatf("N=2 sel=%0d",i)) end
        for (int i=0;i<3;i++) in3[i]=32'h1000+32'(i);
        for (int i=0;i<3;i++) begin sel3=2'(i); #1; `RVXI_EQ(out3,in3[i],$sformatf("N=3 sel=%0d",i)) end
        for (int i=0;i<4;i++) in4[i]=32'h1000+32'(i);
        for (int i=0;i<4;i++) begin sel4=2'(i); #1; `RVXI_EQ(out4,in4[i],$sformatf("N=4 sel=%0d",i)) end
        for (int i=0;i<6;i++) in6[i]=32'h1000+32'(i);
        for (int i=0;i<6;i++) begin sel6=3'(i); #1; `RVXI_EQ(out6,in6[i],$sformatf("N=6 sel=%0d",i)) end
        for (int i=0;i<8;i++) in8[i]=32'h1000+32'(i);
        for (int i=0;i<8;i++) begin sel8=3'(i); #1; `RVXI_EQ(out8,in8[i],$sformatf("N=8 sel=%0d",i)) end
        for (int i=0;i<9;i++) in9[i]=32'h1000+32'(i);
        for (int i=0;i<9;i++) begin sel9=4'(i); #1; `RVXI_EQ(out9,in9[i],$sformatf("N=9 sel=%0d",i)) end
        for (int i=0;i<11;i++) in11[i]=32'h1000+32'(i);
        for (int i=0;i<11;i++) begin sel11=4'(i); #1; `RVXI_EQ(out11,in11[i],$sformatf("N=11 sel=%0d",i)) end
        for (int i=0;i<16;i++) in16[i]=32'h1000+32'(i);
        for (int i=0;i<16;i++) begin sel16=4'(i); #1; `RVXI_EQ(out16,in16[i],$sformatf("N=16 sel=%0d",i)) end
        for (int i=0;i<32;i++) in32[i]=32'h1000+32'(i);
        for (int i=0;i<32;i++) begin sel32=5'(i); #1; `RVXI_EQ(out32,in32[i],$sformatf("N=32 sel=%0d",i)) end

        `RVXI_END_TEST
    end
endmodule

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
