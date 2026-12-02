// AI disclosure: AI-generated code is strictly limited to the testbenches.
// All CPU architecture, design decisions, and RTL implementations are
// the original work of the author.

`timescale 1ns/1ps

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

`undef RVXI_EQ
`undef RVXI_BEGIN_TEST
`undef RVXI_END_TEST
