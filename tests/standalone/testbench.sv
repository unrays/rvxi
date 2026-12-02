// AI disclosure: AI-generated code is strictly limited to the testbenches.
// All CPU architecture, design decisions, and RTL implementations are
// the original work of the author.

`timescale 1ns/1ps
// RVXI native SystemVerilog bring-up.
// SELECT EXACTLY ONE TEST below by uncommenting its `define.
// Default: D flip-flop. To test the complete CPU select RVXI_TB_PIPELINE.
// Do not compile this file together with the individual benches.


// `define RVXI_TB_DFF 		 // GOOD
// `define RVXI_TB_REGISTER  // GOOD
// `define RVXI_TB_ONEHOT 	 // GOOD
// `define RVXI_TB_MUX		 // GOOD
// `define RVXI_TB_RAM		 // GOOD
// `define RVXI_TB_IMM		 // GOOD
// `define RVXI_TB_REGFILE   // GOOD
// `define RVXI_TB_ALU		 // GOOD
// `define RVXI_TB_PC		 // GOOD
// `define RVXI_TB_FETCH	 // GOOD
// `define RVXI_TB_DECODE	 // GOOD
// `define RVXI_TB_EXECUTE	 // GOOD
// `define RVXI_TB_MEM		 // GOOD
// `define RVXI_TB_LOAD		 // GOOD
// `define RVXI_TB_WB		 // GOOD
// `define RVXI_TB_RAW		 // GOOD
// `define RVXI_TB_INTERLOCK // GOOD
// `define RVXI_TB_BYPASS	 // GOOD
// `define RVXI_TB_BRANCH	 // GOOD
// `define RVXI_TB_STALL	 // GOOD
// `define RVXI_TB_FLUSH	 // GOOD
// `define RVXI_TB_DISPATCH	 // GOOD
// `define RVXI_TB_RESOLVE	 // GOOD
 `define RVXI_TB_PIPELINE


// Optional: only enable after implementing the three loader ports (README).
// `define RVXI_IMEM_LOAD_PORTS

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

`ifdef RVXI_TB_DFF
module tb_dff;
    logic clk=0, rst=1, en=0, d=0, q;
    always #5 clk=~clk;
    d_flip_flop dut(.clk_i(clk),.rst_n_i(rst),.en_i(en),.d_i(d),.q_o(q));
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst=0; #1; `RVXI_EQ(q,1'b0,"async reset")
        @(negedge clk); rst=1; en=1; d=1;
        @(posedge clk); #1; `RVXI_EQ(q,1'b1,"capture")
        @(negedge clk); en=0; d=0;
        @(posedge clk); #1; `RVXI_EQ(q,1'b1,"hold")
        @(negedge clk); en=1;
        @(posedge clk); #1; `RVXI_EQ(q,1'b0,"capture zero")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_REGISTER
module tb_register;
    logic clk=0, rst=1, en=0; logic [31:0] d=0,q;
    always #5 clk=~clk;
    register #(.WIDTH(32)) dut(.clk_i(clk),.rst_n_i(rst),.en_i(en),.data_i(d),.data_o(q));
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst=0; #1; `RVXI_EQ(q,32'h0,"reset")
        @(negedge clk); rst=1; en=1; d=32'hdeadbeef;
        @(posedge clk); #1; `RVXI_EQ(q,32'hdeadbeef,"capture")
        @(negedge clk); en=0; d=32'h12345678;
        @(posedge clk); #1; `RVXI_EQ(q,32'hdeadbeef,"hold")
        @(negedge clk); en=1;
        @(posedge clk); #1; `RVXI_EQ(q,32'h12345678,"capture again")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_ONEHOT
module tb_onehot;
    logic [4:0] sel; logic [31:0] out;
    binary_to_onehot #(.NB_OUTPUTS(32)) dut(.binary_i(sel),.onehot_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        for (int i=0;i<32;i++) begin
            sel=5'(i); #1; `RVXI_EQ(out,32'h1<<i,$sformatf("sel=%0d",i))
        end
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_MUX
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

`elsif RVXI_TB_RAM
module tb_ram;
    logic clk=0, rst=1, en=0; logic [31:0] addr=0,wd=0,rd; logic [3:0] strb=0;
    always #5 clk=~clk;
    single_port_ram #(.DATA_WIDTH(32),.DEPTH(16)) dut(.clk_i(clk),.rst_n_i(rst),.en_i(en),.addr_i(addr),.wdata_i(wd),.wstrb_i(strb),.rdata_o(rd));
    task automatic write_word(input logic [31:0] a,d,input logic [3:0] mask);
        @(negedge clk); addr=a; wd=d; strb=mask; en=1;
        @(posedge clk); #1;
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst=0; #1; `RVXI_EQ(rd,32'h0,"reset masks read")
        @(negedge clk); rst=1;
        write_word(0,32'h11223344,4'b1111); `RVXI_EQ(rd,32'h11223344,"word")
        write_word(0,32'h00aa0000,4'b0100); `RVXI_EQ(rd,32'h11aa3344,"byte lane")
        write_word(4,32'hdeadbeef,4'b1111); `RVXI_EQ(rd,32'hdeadbeef,"next word")
        @(negedge clk); en=0; addr=2; #1; `RVXI_EQ(rd,32'h11aa3344,"byte address to word index")
        @(posedge clk); #1; `RVXI_EQ(rd,32'h11aa3344,"disabled write")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_IMM
module tb_imm;
    logic [31:0] ins,out; logic [2:0] sel;
    rvxi_imm_gen #(.XLEN(32)) dut(.inst_i(ins),.imm_src_i(sel),.imm_o(out));
    task automatic check(input logic [2:0] s,input logic [31:0] i,e);
        sel=s; ins=i; #1; `RVXI_EQ(out,e,$sformatf("imm type=%0d instr=%h",s,i))
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        check(0,32'h003100b3,0); // add
        check(1,32'hff900093,32'hfffffff9); // addi -7
        check(2,32'hfe312e23,32'hfffffffc); // sw -4(x2)
        check(3,32'h00000463,8); // beq +8
        check(3,32'hfe000ee3,32'hfffffffc); // beq -4
        check(4,32'habcde0b7,32'habcde000); // lui
        check(5,32'h008000ef,8); // jal +8
        check(5,32'hffdff0ef,32'hfffffffc); // jal -4
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_REGFILE
module tb_regfile;
    logic clk=0; logic [31:0] rst='1, we='0;
    logic [31:0][31:0] wd='0,rd;
    always #5 clk=~clk;
    rvxi_register_file #(.XLEN(32)) dut(.clk_i(clk),.en_i(1'b1),.rst_n_i(rst),.wr_en_i(we),.wr_data_i(wd),.rd_data_o(rd));
    initial begin
        `RVXI_BEGIN_TEST
        #1 rst='0; #1; `RVXI_EQ(rd,'0,"reset all")
        @(negedge clk); rst='1; we=32'h80000002; wd[1]=32'h1234; wd[31]=32'h9876;
        @(posedge clk); #1; `RVXI_EQ(rd[1],32'h1234,"x1") `RVXI_EQ(rd[31],32'h9876,"x31")
        @(negedge clk); we=0; wd='0;
        @(posedge clk); #1; `RVXI_EQ(rd[1],32'h1234,"hold") `RVXI_EQ(rd[0],32'h0,"x0 untouched")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_ALU
module tb_alu;
    import rvxi_types_pkg::*;
    alu_op_e op; logic [31:0] a,b,out;
    rvxi_alu #(.XLEN(32)) dut(.op_i(op),.operand_a_i(a),.operand_b_i(b),.result_o(out));
    task automatic check(input alu_op_e o,input logic [31:0] x,y,e);
        op=o; a=x; b=y; #1; `RVXI_EQ(out,e,$sformatf("op=%0d a=%h b=%h",o,x,y))
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        check(ALU_ADD,7,5,12); check(ALU_ADD,32'hffffffff,1,0);
        check(ALU_SUB,5,7,32'hfffffffe); check(ALU_AND,32'hf0,32'h3c,32'h30);
        check(ALU_OR,32'hf0,32'h3c,32'hfc); check(ALU_XOR,32'hf0,32'h3c,32'hcc);
        check(ALU_SLL,1,33,2); check(ALU_SRL,32'h80000000,1,32'h40000000);
        check(ALU_SRA,32'h80000000,1,32'hc0000000);
        check(ALU_SLT,32'hffffffff,1,1); check(ALU_SLTU,32'hffffffff,1,0);
        check(ALU_PASS_B,123,456,456);
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_PC
module tb_pc;
    import rvxi_types_pkg::*;
    pc_in_t in; pc_if_t out;
    rvxi_pc_stage #(.XLEN(32)) dut(.pc_in_i(in),.pc_if_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.curr_pc=32'h20; in.pc_sel=PC_NEXT; #1;
        `RVXI_EQ(out.pc,32'h24,"sequential") `RVXI_EQ(out.valid,1'b1,"valid")
        in.pc_sel=PC_TARGET; in.target_pc=32'h100; #1; `RVXI_EQ(out.pc,32'h100,"redirect")
        in.pc_sel=PC_NEXT; in.curr_pc=32'hfffffffc; #1; `RVXI_EQ(out.pc,32'h0,"wrap")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_FETCH
module tb_fetch;
    import rvxi_types_pkg::*;
    pc_if_t in; if_id_t out;
    rvxi_if_stage #(.XLEN(32)) dut(.pc_if_i(in),.if_id_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.pc=32'h20; #1;
        `RVXI_EQ(out.pc,in.pc,"PC pass") `RVXI_EQ(out.valid,1'b1,"valid") `RVXI_EQ(out.exception.valid,1'b0,"aligned")
        in.pc=32'h22; #1; `RVXI_EQ(out.exception.valid,1'b1,"misaligned")
        `RVXI_EQ(out.exception.cause,EXC_INSTR_ADDR_MISALIGNED,"cause") `RVXI_EQ(out.exception.tval,32'h22,"tval")
        in.exception.valid=1; in.exception.cause=EXC_INSTR_ACCESS_FAULT; in.exception.tval=32'h99; #1;
        `RVXI_EQ(out.exception,in.exception,"preserve prior exception")
        in.valid=0; #1; `RVXI_EQ(out.valid,1'b0,"bubble")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_DECODE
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

`elsif RVXI_TB_EXECUTE
module tb_execute;
    import rvxi_types_pkg::*;
    id_ex_t in; ex_mem_t out;
    rvxi_ex_stage #(.XLEN(32)) dut(.id_ex_i(in),.ex_mem_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; in.pc=32'h20; in.rd=5; in.reg_write=1; in.wb_sel=WB_ALU;
        in.alu_op=ALU_ADD; in.alu_a_sel=ALU_A_RS1; in.alu_b_sel=ALU_B_IMM; in.rs1_data=10; in.imm=7; #1;
        `RVXI_EQ(out.alu_result,32'd17,"ADD immediate") `RVXI_EQ(out.pc_plus4,32'h24,"PC+4") `RVXI_EQ(out.rd,5'd5,"rd") `RVXI_EQ(out.valid,1'b1,"valid")
        in.alu_a_sel=ALU_A_PC; #1; `RVXI_EQ(out.alu_result,32'h27,"PC operand")
        in.alu_a_sel=ALU_A_RS1; in.alu_b_sel=ALU_B_RS2; in.rs2_data=3; in.alu_op=ALU_SUB; #1; `RVXI_EQ(out.alu_result,32'd7,"SUB")
        in.mem_op=MEM_STORE; in.rs2_data=32'hdeadbeef; #1; `RVXI_EQ(out.store_data,32'hdeadbeef,"store payload")
        in.valid=0; #1; `RVXI_EQ(out.valid,1'b0,"bubble")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_MEM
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

`elsif RVXI_TB_LOAD
module tb_load;
    logic [31:0] addr,data,out; logic [2:0] f;
    rvxi_load_formatter #(.XLEN(32)) dut(.addr_i(addr),.rdata_i(data),.funct3_i(f),.load_data_o(out));
    task automatic check(input logic [31:0] a,input logic [2:0] fn,input logic [31:0] e);
        addr=a; f=fn; #1; `RVXI_EQ(out,e,$sformatf("addr=%h funct3=%h",a,fn))
    endtask
    initial begin
        `RVXI_BEGIN_TEST
        data=32'h80ff7f01;
        check(0,2,32'h80ff7f01); check(0,0,1); check(1,0,32'h7f);
        check(2,0,32'hffffffff); check(3,0,32'hffffff80); check(3,4,32'h80);
        check(2,1,32'hffff80ff); check(2,5,32'h000080ff);
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_WB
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

`elsif RVXI_TB_RAW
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

`elsif RVXI_TB_INTERLOCK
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

`elsif RVXI_TB_BYPASS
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

`elsif RVXI_TB_BRANCH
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

`elsif RVXI_TB_STALL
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

`elsif RVXI_TB_FLUSH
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

`elsif RVXI_TB_DISPATCH
module tb_dispatch;
    import rvxi_types_pkg::*;
    exception_info_t in; exception_directive_t out; logic en;
    rvxi_exception_dispatch_unit #(.XLEN(32)) dut(.dispatch_en_i(en),.exception_info_i(in),.exception_directive_o(out));
    initial begin
        `RVXI_BEGIN_TEST
        in='0; in.valid=1; en=1; in.cause=EXC_BREAKPOINT; #1; `RVXI_EQ(out.source_valid,1'b1,"dispatch valid") `RVXI_EQ(out.resolution,EXC_RES_HALT,"breakpoint halt")
        in.cause=EXC_ECALL_M_MODE; #1; `RVXI_EQ(out.resolution,EXC_RES_HALT,"ecall halt")
        in.cause=EXC_LOAD_ADDR_MISALIGNED; #1; `RVXI_EQ(out.resolution,EXC_RES_HALT,"bad load halt")
        en=0; #1; `RVXI_EQ(out.source_valid,1'b0,"disabled")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_RESOLVE
module tb_resolve;
    import rvxi_types_pkg::*;
    exception_info_t exc; exception_directive_t directive; pipe_flush_ctrl_t fi,fo; pipe_stall_ctrl_t si,so;
    rvxi_exception_resolution_unit #(.XLEN(32)) dut(.exception_info_i(exc),.exception_directive_i(directive),.pipe_flush_ctrl_i(fi),.pipe_stall_ctrl_i(si),.pipe_flush_ctrl_o(fo),.pipe_stall_ctrl_o(so));
    initial begin
        `RVXI_BEGIN_TEST
        exc='0; directive='0; fi='0; si='0; fi.id_ex_flush=1; si.pc_if_stall=1; #1;
        `RVXI_EQ(fo,fi,"preserve flush") `RVXI_EQ(so,si,"preserve stall")
        directive.source_valid=1; directive.resolution=EXC_RES_HALT; #1; `RVXI_EQ(fo,fi,"no exception")
        exc.valid=1; #1; `RVXI_EQ(fo.flush_all,1'b1,"halt flush") `RVXI_EQ(so.stall_all,1'b1,"halt stall")
        directive.source_valid=0; #1; `RVXI_EQ(fo,fi,"disabled") `RVXI_EQ(so,si,"disabled")
        `RVXI_END_TEST
    end
endmodule

`elsif RVXI_TB_PIPELINE
module tb_pipeline;
    import rvxi_types_pkg::*;
    localparam int IMEM_WORDS=rvxi_config_pkg::IMEM_DEPTH; // default DUT configuration
    localparam int DMEM_WORDS=rvxi_config_pkg::DMEM_DEPTH;
    localparam logic [31:0] NOP=32'h00000013;
    logic clk=0, rst=1;
    always #5 clk=~clk;
    // Optional physical loader: enable this define only after adding the three
    // ports and IMEM wiring described in README.md.
`ifdef RVXI_IMEM_LOAD_PORTS
    logic imem_load_en=0;
    logic [31:0] imem_load_addr=0, imem_load_data=0;
    rvxi_pipeline dut(
        .clk_i(clk), .rst_n_i(rst),
        .imem_load_en_i(imem_load_en),
        .imem_load_addr_i(imem_load_addr),
        .imem_load_data_i(imem_load_data)
    );
`else
    rvxi_pipeline dut(.clk_i(clk),.rst_n_i(rst));
`endif

    // Reference images in the testbench, separate from DUT storage.
    logic [31:0] program_image[0:IMEM_WORDS-1];
    logic [31:0] data_image[0:DMEM_WORDS-1];

    task automatic load_program();
`ifdef RVXI_IMEM_LOAD_PORTS
        // Called at a falling edge, with reset asserted. RAM writes on posedge.
        imem_load_en=1;
        for(int k=0;k<IMEM_WORDS;k++) begin
            imem_load_addr=32'(k*4);
            imem_load_data=program_image[k];
            @(negedge clk);
        end
        imem_load_en=0;
`else
        // Simulation-only initialization, with no RTL interface changes.
        for(int k=0;k<IMEM_WORDS;k++) dut.u_imem.mem[k]=program_image[k];
`endif
        // DMEM initialization remains simulation-only in either mode.
        for(int k=0;k<DMEM_WORDS;k++) dut.u_dmem.mem[k]=data_image[k];
    endtask

    typedef struct packed {logic [31:0] pc; logic [4:0] rd; logic [31:0] data;} write_event_t;
    typedef struct packed {logic [31:0] pc,addr,data; logic [3:0] mask;} store_event_t;
    write_event_t expected_writes[128];
    store_event_t expected_stores[32];
    logic [31:0] expected_regs[32];
    int nw=0, ns=0, wi=0, si=0, pos=0, cycle=0;
    int quiet=0, stalls=0, next_fetch_pc=0;
    int max_cycles=100;
    // Edit this line to choose a program in a GUI; +CASE= overrides it.
    localparam string DEFAULT_CASE="smoke";
    string test_case=DEFAULT_CASE;
    bit trace_on, expect_halt=0, saw_halt=0, expect_stall=0, check_mem=0;
    exception_code_e expected_cause;
    logic [31:0] expected_tval=0, expected_mem0=0, expected_fault_pc=0;

    // Raw RV32I encoding helpers. No assembler, ABI, runtime or extensions.
    function automatic logic [31:0] i_enc(input logic [6:0] opcode,input int rd,rs1,imm,input logic [2:0] f3);
        return {12'(imm),5'(rs1),f3,5'(rd),opcode};
    endfunction
    function automatic logic [31:0] r_enc(input int rd,rs1,rs2,input logic [2:0] f3,input logic [6:0] f7=0);
        return {f7,5'(rs2),5'(rs1),f3,5'(rd),7'h33};
    endfunction
    function automatic logic [31:0] s_enc(input int rs1,rs2,imm,input logic [2:0] f3);
        return {imm[11:5],5'(rs2),5'(rs1),f3,imm[4:0],7'h23};
    endfunction
    function automatic logic [31:0] b_enc(input int rs1,rs2,off,input logic [2:0] f3);
        return {off[12],off[10:5],5'(rs2),5'(rs1),f3,off[4:1],off[11],7'h63};
    endfunction
    function automatic logic [31:0] u_enc(input logic [6:0] opcode,input int rd,upper);
        return {20'(upper),5'(rd),opcode};
    endfunction
    function automatic logic [31:0] j_enc(input int rd,off);
        return {off[20],off[10:1],off[11],off[19:12],5'(rd),7'h6f};
    endfunction
    task automatic emit(input logic [31:0] ins);
        if(pos>=IMEM_WORDS) $fatal(1,"Program too large");
        program_image[pos]=ins;
        $display("PROGRAM pc=%08h instr=%08h",32'(pos*4),ins);
        pos++;
    endtask
    task automatic wr(input logic [31:0] ins,input int rd,input logic [31:0] data);
        expected_writes[nw]='{pc:32'(pos*4),rd:5'(rd),data:data}; nw++;
        expected_regs[rd]=data; emit(ins);
    endtask
    task automatic store(input logic [31:0] ins,addr,data,input logic [3:0] mask);
        expected_stores[ns]='{pc:32'(pos*4),addr:addr,data:data,mask:mask}; ns++;
        emit(ins);
    endtask
    task automatic pad(input int count=4);
        repeat(count) emit(NOP);
    endtask
    task automatic addi(input int rd,rs1,imm,input logic [31:0] data);
        wr(i_enc(7'h13,rd,rs1,imm,0),rd,data);
    endtask
    task automatic wrong_path();
        emit(i_enc(7'h13,29,0,99,0)); // must never commit
        emit(i_enc(7'h13,30,0,98,0));
    endtask
    task automatic fault(input logic [31:0] ins,input exception_code_e cause,input logic [31:0] tval);
        expect_halt=1; expected_cause=cause; expected_tval=tval; expected_fault_pc=32'(pos*4);
        emit(ins);
        // Younger writes must not survive halt.
        emit(s_enc(0,0,0,2)); emit(i_enc(7'h13,29,0,99,0));
        check_mem=1; expected_mem0=32'h12345678; data_image[0]=expected_mem0;
    endtask
    function automatic logic [31:0] expanded_mask(input logic [3:0] mask);
        return {{8{mask[3]}},{8{mask[2]}},{8{mask[1]}},{8{mask[0]}}};
    endfunction

    task automatic trace_cycle();
        $display("C%03d PC/IF=%b:%08h IF/ID=%b:%08h/%08h ID/EX=%b:%08h/%08h EX/MEM=%b:%08h/%08h MEM/WB=%b:%08h/%08h",
          cycle,dut.pc_if_q.valid,dut.pc_if_q.pc,dut.if_id_q.valid,dut.if_id_q.pc,dut.if_id_q.instr,
          dut.id_ex_c2.valid,dut.id_ex_c2.pc,dut.id_ex_c2.instr,dut.ex_mem_q.valid,dut.ex_mem_q.pc,dut.ex_mem_q.instr,
          dut.mem_wb_q.valid,dut.mem_wb_q.pc,dut.mem_wb_q.instr);
        $display("      EX op=%h imm=%08h fwdA=%08h fwdB=%08h ALU=%08h branch=%b/%b target=%08h",
          dut.id_ex_q.alu_op,dut.id_ex_q.imm,dut.rs1_fwd,dut.rs2_fwd,dut.ex_mem_d.alu_result,dut.br_taken,dut.br_misaligned,dut.br_target);
        $display("      CTRL en=%b stall=%b flush=%b WB v=%b we=%b rd=%0d data=%08h exc=%b/%0d/%08h halt=%b state=%b",
          dut.pipe_reg_en,dut.pipe_stall_ctrl_c2,dut.pipe_flush_ctrl_c1,dut.wb_out_c0.valid,dut.wb_out_c0.wr_en,
          dut.wb_out_c0.rd,dut.wb_out_c0.data,dut.wb_out_c0.exception.valid,dut.wb_out_c0.exception.cause,
          dut.wb_out_c0.exception.tval,dut.halt_req,dut.cpu_state_q);
    endtask

    initial begin : run_test
        logic [31:0] m;
        if($value$plusargs("CASE=%s",test_case)) begin end
        if($value$plusargs("MAX_CYCLES=%d",max_cycles)) begin end
        if(max_cycles<1 || max_cycles>=IMEM_WORDS) $fatal(1,"MAX_CYCLES outside supported test range");
        trace_on=!$test$plusargs("NO_TRACE");
        if(trace_on) begin $dumpfile("dump.vcd"); $dumpvars(0,tb_pipeline); end
        #1 rst=0;
        repeat(3) @(negedge clk);
        // Initialize after reset edges, before release, not on a write edge.
        for(int k=0;k<IMEM_WORDS;k++) program_image[k]=NOP;
        for(int k=0;k<DMEM_WORDS;k++) data_image[k]=0;
        for(int k=0;k<32;k++) expected_regs[k]=0;
        $display("CASE %s",test_case);
        case(test_case)
          "smoke": begin
            addi(1,0,5,5); pad(); addi(2,0,12,12); pad();
            addi(3,0,-7,32'hfffffff9);
          end
          "alu": begin
            addi(1,0,7,7); addi(2,0,-3,32'hfffffffd); pad();
            wr(r_enc(3,1,2,0),3,4); wr(r_enc(4,1,2,0,7'h20),4,10);
            wr(r_enc(5,1,2,7),5,5); wr(r_enc(6,1,2,6),6,32'hffffffff);
            wr(r_enc(7,1,2,4),7,32'hfffffffa); wr(r_enc(8,1,2,2),8,0);
            wr(r_enc(9,1,2,3),9,1);
            wr(r_enc(10,1,1,1),10,896); wr(r_enc(11,2,1,5),11,32'h01ffffff);
            wr(r_enc(12,2,1,5,7'h20),12,32'hffffffff);
            wr(i_enc(7'h13,13,1,3,7),13,3); wr(i_enc(7'h13,14,1,8,6),14,15);
            wr(i_enc(7'h13,15,1,-1,4),15,32'hfffffff8);
            wr(i_enc(7'h13,16,2,0,2),16,1); wr(i_enc(7'h13,17,2,0,3),17,0);
            wr(i_enc(7'h13,18,1,4,1),18,112); wr(i_enc(7'h13,19,2,4,5),19,32'h0fffffff);
            wr(i_enc(7'h13,20,2,'h404,5),20,32'hffffffff);
            emit(i_enc(7'h13,0,0,123,0)); pad(); addi(21,0,1,1);
          end
          "upper": begin
            wr(u_enc(7'h37,1,'h12345),1,32'h12345000);
            wr(u_enc(7'h17,2,'h2),2,32'h00002004); pad();
            wr(u_enc(7'h37,3,'hfffff),3,32'hfffff000);
          end
          "forward": begin
            addi(1,0,5,5); addi(1,1,2,7); // consecutive writes to same rd
            wr(r_enc(2,1,1,0),2,14); // newest producer wins for both operands
            addi(3,2,-1,13); pad(1); wr(r_enc(4,3,2,0),4,27); // MEM/WB forwarding
            pad(); addi(5,4,1,28); // register file read, not forwarding
          end
          "memory": begin
            addi(1,0,123,123); pad(); store(s_enc(0,1,0,2),0,123,4'hf); pad();
            wr(i_enc(7'h03,2,0,0,2),2,123); check_mem=1; expected_mem0=123;
          end
          "load_use": begin
            data_image[0]=40; wr(i_enc(7'h03,5,0,0,2),5,40);
            addi(6,5,2,42); wr(r_enc(7,6,5,0),7,82); expect_stall=1;
          end
          "lanes": begin
            data_image[0]=32'h11223344;
            addi(1,0,-1,32'hffffffff); pad();
            store(s_enc(0,1,1,0),1,32'h0000ff00,4'b0010); pad();
            store(s_enc(0,1,2,1),2,32'hffff0000,4'b1100); pad();
            wr(i_enc(7'h03,2,0,1,0),2,32'hffffffff); wr(i_enc(7'h03,3,0,1,4),3,255);
            wr(i_enc(7'h03,4,0,2,1),4,32'hffffffff); wr(i_enc(7'h03,5,0,2,5),5,65535);
            wr(i_enc(7'h03,6,0,0,2),6,32'hffffff44); check_mem=1; expected_mem0=32'hffffff44;
          end
          "branch": begin
            addi(1,0,5,5); pad();
            emit(b_enc(1,1,12,0)); wrong_path(); addi(2,0,7,7);
            emit(b_enc(1,1,12,1)); addi(3,0,8,8); addi(4,0,9,9);
          end
          "jump": begin
            wr(j_enc(1,12),1,4); wrong_path(); // PC=12
            addi(2,0,45,45); pad(); // JALR at PC=32, target=44 (bit 0 cleared)
            wr(i_enc(7'h67,3,2,0,0),3,36); wrong_path(); addi(4,0,77,77);
          end
          "ebreak": begin addi(1,0,5,5); pad(); fault(32'h00100073,EXC_BREAKPOINT,0); end
          "ecall": begin addi(1,0,5,5); pad(); fault(32'h00000073,EXC_ECALL_M_MODE,0); end
          "bad_load": fault(i_enc(7'h03,5,0,2,2),EXC_LOAD_ADDR_MISALIGNED,2);
          "bad_store": fault(s_enc(0,0,2,2),EXC_STORE_ADDR_MISALIGNED,2);
          "bad_jump": fault(j_enc(5,2),EXC_INSTR_ADDR_MISALIGNED,2);
          default: $fatal(1,"Unknown CASE %s",test_case);
        endcase
        // Leave NOPs after the test, no unsupported HALT instruction.
        load_program();
        #1 rst=1;
        for(cycle=1;cycle<=max_cycles;cycle++) begin
            @(posedge clk);
            // Sample PRE-edge combinational commit signals; NBA state updates follow.
            if(trace_on) trace_cycle();
            if(test_case=="smoke" && dut.if_id_q.valid && !dut.pipe_stall_ctrl_c2.if_id_stall) begin
                `RVXI_EQ(dut.if_id_q.pc,32'(next_fetch_pc),"sequential IF/ID PC")
                `RVXI_EQ(dut.if_id_q.instr,program_image[next_fetch_pc/4],"IF/ID instruction")
                next_fetch_pc+=4;
            end
            if(dut.pipe_stall_ctrl_c0.pc_if_stall && dut.pipe_stall_ctrl_c0.if_id_stall && dut.pipe_flush_ctrl_c0.id_ex_flush) begin
                stalls++; $display("C%03d INTERLOCK",cycle);
            end
            if(dut.wb_out_c0.valid && dut.wb_out_c0.exception.valid && !saw_halt) begin
                $display("C%03d EXCEPTION pc=%08h cause=%0d tval=%08h",cycle,dut.mem_wb_q.pc,dut.wb_out_c0.exception.cause,dut.wb_out_c0.exception.tval);
                if(!expect_halt) $fatal(1,"Unexpected exception");
                `RVXI_EQ(dut.mem_wb_q.pc,expected_fault_pc,"exception PC")
                `RVXI_EQ(dut.wb_out_c0.exception.cause,expected_cause,"exception cause")
                `RVXI_EQ(dut.wb_out_c0.exception.tval,expected_tval,"exception tval")
                `RVXI_EQ(dut.halt_req,1'b1,"exception must request halt")
            end
            if(dut.halt_req && !saw_halt) begin
                if(!expect_halt || wi!=nw || si!=ns) $fatal(1,"Unexpected/early halt: writes %0d/%0d stores %0d/%0d",wi,nw,si,ns);
                `RVXI_EQ(dut.wb_out_c0.valid,1'b1,"halt from valid WB")
                `RVXI_EQ(dut.wb_out_c0.exception.valid,1'b1,"halt from exception")
                `RVXI_EQ(dut.pipe_stall_ctrl_c2.stall_all,1'b1,"halt stall")
                `RVXI_EQ(dut.pipe_flush_ctrl_c1.flush_all,1'b1,"halt flush")
                saw_halt=1;
            end
            // The register file and RAM are architecturally gated by halt in this top.
            if(dut.wb_out_c0.valid && dut.wb_out_c0.wr_en && !dut.halt_req && dut.cpu_state_q!=CPU_HALTED) begin
                $display("C%03d WRITE pc=%08h x%0d=%08h",cycle,dut.mem_wb_q.pc,dut.wb_out_c0.rd,dut.wb_out_c0.data);
                if(wi>=nw) $fatal(1,"Unexpected extra register write");
                `RVXI_EQ(dut.mem_wb_q.pc,expected_writes[wi].pc,"write PC")
                `RVXI_EQ(dut.wb_out_c0.rd,expected_writes[wi].rd,"write rd")
                `RVXI_EQ(dut.wb_out_c0.data,expected_writes[wi].data,"write value")
                wi++;
            end
            if((|dut.dmem_ctrl_c0.wstrb) && !dut.halt_req && dut.cpu_state_q!=CPU_HALTED) begin
                $display("C%03d STORE pc=%08h addr=%08h mask=%b data=%08h",cycle,dut.ex_mem_q.pc,dut.dmem_ctrl_c0.addr,dut.dmem_ctrl_c0.wstrb,dut.dmem_ctrl_c0.wdata);
                if(si>=ns) $fatal(1,"Unexpected store");
                `RVXI_EQ(dut.ex_mem_q.pc,expected_stores[si].pc,"store PC")
                `RVXI_EQ(dut.dmem_ctrl_c0.addr,expected_stores[si].addr,"store address")
                `RVXI_EQ(dut.dmem_ctrl_c0.wstrb,expected_stores[si].mask,"store mask")
                m=expanded_mask(expected_stores[si].mask);
                `RVXI_EQ(dut.dmem_ctrl_c0.wdata&m,expected_stores[si].data&m,"store data lanes")
                si++;
            end
            #1; // Observe architectural state after the active edge.
            `RVXI_EQ(dut.regf_rd_data[0],32'h0,"architectural x0")
            if(saw_halt) begin
                `RVXI_EQ(dut.cpu_state_q,CPU_HALTED,"latched halt state")
                `RVXI_EQ(dut.pipe_reg_en,'0,"all pipeline registers disabled")
            end else begin
                `RVXI_EQ(dut.cpu_state_q,CPU_RUNNING,"unexpected CPU state")
            end
            if(wi==nw && si==ns && (!expect_halt || saw_halt)) quiet++; else quiet=0;
            if(quiet==8) begin
                if(expect_stall && stalls==0) $fatal(1,"Expected load-use interlock not observed");
                for(int k=0;k<32;k++) begin
                    `RVXI_EQ(dut.regf_rd_data[k],expected_regs[k],$sformatf("final x%0d",k))
                end
                if(check_mem) begin `RVXI_EQ(dut.u_dmem.mem[0],expected_mem0,"final DMEM[0]") end
                $display("PASS %s cycles=%0d writes=%0d stores=%0d interlocks=%0d",test_case,cycle,wi,si,stalls);
                $finish;
            end
        end
        $fatal(1,"TIMEOUT %s: writes %0d/%0d stores %0d/%0d halted=%b",test_case,wi,nw,si,ns,saw_halt);
    end
endmodule

`else
module tb_no_selection;
    initial $fatal(1,"Select one RVXI_TB_* macro in testbench.sv");
endmodule
`endif
`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
