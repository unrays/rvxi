// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module mux_2to1 (
	input  logic d0_i,
  	input  logic d1_i,
  	input  logic sel_i,
  	output logic y_o
);
  
  always_comb begin
    if (sel)
  
  
  
  
endmodule







module d_flip_flop (
	input  logic en_i,
  	input  logic rst_n_i,
  
	input  logic clk_i,
  
  	input  logic d_i,
  	output logic q_o
);
  
    always_ff @(posedge clk_i or negedge rst_n_i) begin
      if (!rst_n_i) q_o <= '0;
      else if (en_i) q_o <= d_i;
    end
  
endmodule


// ok on fait des registres qui prennent N taille data
// et pas plus. 

// ensuite, on fait une facade, une stratégie ou quoi que ce 
// soit pour permettre par exemple d'acceptre des N bits qui 
// ne sont pas N du registre initial, par exepmle écrire 7 
// bits, la facade le transforme en 32 bit avec des zeros

// le faire avec des masques de bits



module register #(
  	parameter int unsigned WIDTH
) (
  	input  logic clk_i,

  	input  logic rst_n_i,
  	input  logic en_i,

  	input  logic [WIDTH-1:0] data_i,
  	output logic [WIDTH-1:0] data_o
);
  	initial
      	if (WIDTH <= 0) $fatal(1, "WIDTH must be greater than 0");
      	
  	for (genvar i = 0; i < WIDTH; i++) begin : gen_dffs
    	d_flip_flop u_dff (
            .clk_i(clk_i),
          
          	.rst_n_i(rst_n_i),
          	.en_i(en_i),
          
        	.d_i(data_i[i]),
          	.q_o(data_o[i])
      	);
	end
    
endmodule

// FAIRE ENSUITE UNE STRUCTURE GENRE DE FACADE
// OU MÊME UN CLOSURE QUI PRENDS UN REGISTRE ET 
// PERMET SA LECTURE ET SON ÉCRITURE

// format: PERMS_WIDTH_reg

module rdwr_full_reg_policy (
  
  // ce sont des connexions, pas des objets ou whatever, 
  // bro, tu peux pas faire ca, faut s'aranger autrement

);
  
  // contient les méthodes pour accéder a un bit
  // pour ajouter data[N] depuis un bit spécifique
  // etc...
  
endmodule




// ok dans rv32i, le premier registre x0, celui de [7:0]
// reste toujours 0x00000000 peu importe lecture ou écriture

// donc je dois faire un wrapper autours de notre register_file générique

module register_file #(
    parameter int unsigned REG_WIDTH,
	parameter int unsigned NUM_REGS
) (
  	input  logic clk_i,
  
  	input  logic [NUM_REGS-1:0] rst_n_i,
    input  logic [NUM_REGS-1:0] en_i,
  
  	input  logic [NUM_REGS-1:0][REG_WIDTH-1:0] wr_data_i,
  	output logic [NUM_REGS-1:0][REG_WIDTH-1:0] rd_data_o
);
    
  	for (genvar i = 0; i < NUM_REGS; i++) begin : gen_regs
      	registry#(REG_WIDTH) u_reg (
          	.clk_i(clk_i),
          	.rst_n_i(rst_n_i[i]),
          	.en_i(en_i[i]),
          	.data_i(wr_data_i[i]),
          	.data_o(rd_data_o[i])
      	);
	end
  
endmodule


// genre rv32i_register_file

// genre juste disable reg0



localparam int unsigned RV32I_REGF_WIDTH = 32;
localparam int unsigned RV32I_REGF_NUM = 32;

module rv32i_register_file (
	input  logic clk_i,
  
  	input  logic [NUM_REGS-1:0] rst_n_i,
  
  	input  logic [RV32I_REGF_NUM-1:0][RV32I_REGF_WIDTH-1:0] wr_data_i,
  	output logic [RV32I_REGF_NUM-1:0][RV32I_REGF_WIDTH-1:0] rd_data_o
);
  
  localparam logic [RV32I_REGF_NUM-1:0] INIT_EN_LP = {{(RV32I_REGF_NUM-1){1'b1}}, 1'b0};
  
  register_file#(RV32I_REGF_WIDTH, RV32I_REGF_NUM) u_underlying_regf (
    	.clk_i(clk_i),
    	.rst_n_i(rst_n_i),
    	.en_i(INIT_EN_LP),
    	.wr_data_i(wr_data_i),
    	.rd_data_o(rd_data_o)
  );
  
endmodule




// A LA FIN, REGISTER FILE QUI EST LES 32 REG DE NOTRE RV32I



module tb_d_flip_flop;
    logic clk_i;
    logic rst_n_i;
    logic en_i;
    logic d_i;
    logic q_o;
  
    d_flip_flop dut (
      .en_i(en_i),
      .rst_n_i(rst_n_i),
      .clk_i(clk_i),
      .d_i(d_i),
      .q_o(q_o)
    );

    always #5 clk_i = ~clk_i;
  
    /*************************************************/
  
    initial begin
        $dumpfile("dump.vcd");
    	$dumpvars(0, tb_d_flip_flop);
      
      	clk_i   = 0;
        rst_n_i = 0;
        en_i    = 1;
        d_i     = 1;
      
      
      	#12 rst_n_i = 1;
      
      	#10 d_i = d_i;
      	#20;
      
      $display("Elapsed=%0t | q_o=%b", $time, q_o);
      
      	#10 d_i = 0;
      	#20;
      
        $display("Elapsed=%0t | q_o=%b", $time, q_o);

        #20 $finish;
    end
  
endmodule
