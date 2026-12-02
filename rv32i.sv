// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

`default_nettype none

// ÉCRIRE UN ARTICLE CONCERNANT MON APPRENTISSAGE ET CONSTRUCTION DU CPU





// PC → Next-PC Logic (calculs + MUX) → PC
// parce que le calcul nécessite l'addresse du pc

// littéralement, on fais tous les path de calcul pour tous les cases et ensuite, on passe ca dans le 		multiplexer qui lui détermine quel path utiliser

/*
	Action          Next PC               Description
  ---------------------------------------------------------
  SEQUENTIAL      PC + 4                Normal execution
  BRANCH          PC + offset / PC + 4  Conditional branch
  JAL             PC + offset           Direct jump
  JALR            (rs1 + imm) & ~1      Indirect jump
  
  TRAP            Trap vector           Exception / interrupt
  TRAP_RETURN     Saved PC              Return from trap
  RESET           Reset vector          Hardware reset
  HOLD            PC                    Pipeline stall

*/


// DE PLUS, JE NE SUIS PAS CERTAIN SI REGISTRER EST VRAIMENT ASSEZ GRANULAIRE
// EN THÉOEIR, REGISTER DEVRAIT INDEXER DES CASES DANS UNE PLAGE, ET NON ÊTRE LA PLAGE, A VOIR...













/*****************************************************************************************************/



package rvxi_config_pkg;

	parameter int unsigned XLEN = 32;
	parameter int unsigned INSTR_WIDTH = 32;

	parameter int unsigned NUM_REGS = 32;
	parameter int unsigned REG_ADDR_WIDTH = $clog2(NUM_REGS);

	parameter int unsigned IMEM_DEPTH = 1024;
	parameter int unsigned DMEM_DEPTH = 1024;

	parameter logic [XLEN-1:0] RESET_PC = '0;

endpackage



// NE PAS UTILISER IMPORT, PRIVILÉGIER 
//		- rvxi_config_pkg::XLEN
//		- rvxi_config_pkg::DMEM_DATA_WIDTH
//		- rvxi_config_pkg::NUM_BYTE_LANES




/*****************************************************************************************************/

// le imm est stocké un peu partout dans l'instruction
// L'Immediate Generator (ImmGen) doit reconstruire la valeur en réorganisant les bits.

// pt un sel generator ou qqch du genre idk



module binary_to_onehot #(
    parameter int NB_OUTPUTS,
  	parameter int INPUT_WIDTH = $clog2(NB_OUTPUTS) // pas 100% certain du param par defaut
) (
    input  logic [INPUT_WIDTH-1:0] binary_i,
    output logic [NB_OUTPUTS-1:0]  onehot_o
);

    assign onehot_o = {{(NB_OUTPUTS-1){1'b0}}, 1'b1} << binary_i;

endmodule



/*
module mux_2to1 (
	input  logic d0_i,
  	input  logic d1_i,
  	input  logic sel_i,
  	output logic y_o
);
  
  always_comb begin
    if (sel)
  
  
  
  
endmodule
 */
      
// donc imagine on recoit 8 entrées dans le mux 8:1, l'algorithme structurel est le suivant:
      
      // en gros, le 8:1 met sa value dans un 4:1(2:1(e0, e1), 2:1(e2, e3), 2:1(e4, e5), 2:1(e6, e7))

      
      
      
      
      
// À REVOIR, IL Y A ÉNORMÉMENT D'ENDROITS DANS LE CODE OU JE MET LE MUX BUS DANS UN ORDRE OU DANS L'AUTRE, IL FAUT ÉCLAIRER ÇA.

// FUN FACT: c'est littéralement une suite définie par récurrence
module mux_nto1 #(
    parameter int unsigned NB_IN,
    parameter int unsigned DATA_WIDTH
) (
    input  logic [$clog2(NB_IN)-1:0] sel_i,

    input  logic [DATA_WIDTH-1:0] data_i [NB_IN],
    output logic [DATA_WIDTH-1:0] data_o
);  
    localparam int unsigned UL_SIZE_LP = (NB_IN >> 1) + NB_IN[0]; 
    localparam int unsigned SEL_WIDTH_LP = $clog2(NB_IN);
  
  
  	initial begin
      	if (NB_IN < 2 || DATA_WIDTH < 1)
      		$fatal(1, "Invalid parameters: NB_IN must be >= 2 and DATA_WIDTH must be >= 1.");
    end
      
    logic [DATA_WIDTH-1:0] stage_res_w [UL_SIZE_LP];
  
  
  	if (NB_IN == 2) begin : gen_base
    	assign data_o = sel_i[0] ? data_i[1] : data_i[0];
	end else begin : gen_recursive

        for (genvar i = 0; i < (NB_IN >> 1); i++) begin : gen_pairs
            mux_nto1 #(
                .NB_IN     (2),
                .DATA_WIDTH(DATA_WIDTH)
            ) u_mux_2to1 (
                .sel_i(sel_i[0]),
                .data_i( '{data_i[2*i], data_i[2*i + 1]} ),
                .data_o(stage_res_w[i])
            );
        end

        if (NB_IN[0] == 1'b1) begin : gen_odd
        	assign stage_res_w[UL_SIZE_LP-1] = data_i[NB_IN-1];
        end


        mux_nto1 #(
            .NB_IN(UL_SIZE_LP),
            .DATA_WIDTH(DATA_WIDTH)
        ) u_underlying_mux (
            .sel_i(sel_i[SEL_WIDTH_LP-1:1]),
            .data_i(stage_res_w),
            .data_o(data_o)
        );
      
    end
  
endmodule
      
      


    
    
    
  //spram
module single_port_ram #(
    parameter int DATA_WIDTH,
    parameter int DEPTH = 1024
) (
    input  logic        clk_i,
  
  	input  logic 		rst_n_i,
  	input  logic 		en_i,

  	input  logic [DATA_WIDTH-1:0]      addr_i,
  	input  logic [DATA_WIDTH-1:0] 	   wdata_i,
  	input  logic [(DATA_WIDTH/8)-1:0]  wstrb_i, // Write Strobe Input

    output logic [DATA_WIDTH-1:0] rdata_o
);
  // genre check pour qu'il soit puissance 
  
  
  	localparam int unsigned ADDR_SHIFT = $clog2(DATA_WIDTH/8);
  
  
  	logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
  	assign rdata_o = mem[addr_i >> ADDR_SHIFT] & {DATA_WIDTH{rst_n_i}};

  
  	logic [DATA_WIDTH-1:0] wstrb_expanded;
  
    for (genvar i = 0; i < $bits(wstrb_i); i++) begin
    	assign wstrb_expanded[i*8 +: 8] = {8{wstrb_i[i]}};
	end
  
    always_ff @(posedge clk_i) begin
      	if (en_i) mem[addr_i >> ADDR_SHIFT] <= (mem[addr_i >> ADDR_SHIFT] & ~wstrb_expanded)
          								 	 | (wdata_i & wstrb_expanded);      
    end
  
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
  	parameter int unsigned WIDTH // XLEN?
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
    
    
    
    
    
    
// ensuite, par dessus, on a un(s) modules
// qui choisissent le flux en condition d'évènements

/*
 Priorité	Événement	Action
   1	Reset	Initialiser le PC
   2	Redirection valide	Charger la cible et invalider les mauvaises instructions
   3	Stall	Conserver le PC
   4	Aucun événement	Charger PC + 4
*/
    
    
    
    // DEPRECATED, JE NE M'EN SUIS JAMAIS RÉELLEMENT SERVI ;-;
module riscv_nc_pc_reg #(
	parameter int unsigned XLEN
) (
	input  logic clk_i,
  
  	input  logic rst_n_i,
    input  logic en_i,
  
  	input  logic [XLEN-1:0] next_pc_i,
  	output logic [XLEN-1:0] cur_pc_o
);
    initial begin
    	assert (XLEN == 32 || XLEN == 64)
          	else $fatal(1, "Unsupported XLEN");
    end
  
  	register #(
    	.WIDTH(XLEN)
  	) u_raw_storage (
      	.clk_i(clk_i),
      	.rst_n_i(rst_n_i),
      	.en_i(en_i),
      	.data_i(next_pc_i),
      	.data_o(cur_pc_o)
  	);
  
endmodule
    
    
    // DEPRECATED, MÊME RAISON ;-;
    
module rv32i_pc_reg (
  	input  logic clk_i,
  
  	input  logic rst_n_i,
    input  logic en_i,
  
  	input  logic [31:0] next_pc_i,
  	output logic [31:0] cur_pc_o
);

    riscv_nc_pc_reg #(
    	.XLEN(32)
    ) u_pc_reg (
    	.clk_i(clk_i),
      	.rst_n_i(rst_n_i),
      	.en_i(en_i),
      	.next_pc_i(next_pc_i),
      	.cur_pc_o(cur_pc_o)
    );
  
endmodule
    
    
    
    
    
    
    
    
    
    
    
    
  
    
// RV32I — Special instruction handling
//
// SLLI, SRLI, SRAI
//   Decoder : Identify the shift operation and validate its encoding.
//   Shifter : Use imm[4:0] as the shift amount (shamt).
//
// FENCE
//   Decoder      : Identify FENCE and decode fm, pred, and succ.
//   Memory logic : Enforce the required memory ordering.
//
// ECALL
//   Decoder    : Identify ECALL.
//   Trap logic : Raise an environment-call exception.
//
// EBREAK
//   Decoder    : Identify EBREAK.
//   Trap logic : Raise a breakpoint exception.
//
// ImmGen requires no modifications.
    

    
    
module rvxi_imm_gen #( 
  	parameter int unsigned XLEN
) (
    input  logic [31:0] inst_i,
  	input  logic [2:0] imm_src_i,

    output logic [XLEN-1:0] imm_o
);
    initial begin
    	assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end


    logic [XLEN-1:0] imm_r_type, imm_i_type, imm_s_type, imm_b_type, imm_u_type, imm_j_type;
  
    assign imm_r_type = '0; 	   // imm[XLEN-1:0]

    assign imm_i_type = {
      	{(XLEN-12){inst_i[31]}},   // imm[XLEN-1:12]
      	inst_i[31:20]	 		   // imm[11:0]
    };

    assign imm_s_type = {
      	{(XLEN-12){inst_i[31]}},   // imm[XLEN-1:12]
      	inst_i[31:25],     		   // imm[11:5]
      	inst_i[11:7]       		   // imm[4:0]
    };

    assign imm_b_type = {
      	{(XLEN-13){inst_i[31]}},   // imm[XLEN-1:13]
      	inst_i[31],       		   // imm[12]
      	inst_i[7],        		   // imm[11]
      	inst_i[30:25],    		   // imm[10:5]
      	inst_i[11:8],     		   // imm[4:1]
        1'b0              		   // imm[0]
    };

    assign imm_u_type = {
        {(XLEN - 32){inst_i[31]}}, // imm[XLEN-1:32]
        inst_i[31:12],             // imm[31:12]
        12'b0                      // imm[11:0]
    };

    assign imm_j_type = {
      	{(XLEN-21){inst_i[31]}},   // imm[XLEN-1:21]
      	inst_i[31],       		   // imm[20]
      	inst_i[19:12],    		   // imm[19:12]
      	inst_i[20],       		   // imm[11]
      	inst_i[30:21],    		   // imm[10:1]
        1'b0              		   // imm[0]
    };

  
    logic [XLEN-1:0] imm_mux_bus [6]; 

    assign imm_mux_bus = '{
        imm_r_type, // imm_bus[0]
        imm_i_type, // imm_bus[1]
        imm_s_type, // imm_bus[2]
        imm_b_type, // imm_bus[3]
        imm_u_type, // imm_bus[4]
        imm_j_type  // imm_bus[5]
    };

    mux_nto1 #(
        .NB_IN(6),
        .DATA_WIDTH(XLEN)
    ) u_imm_mux (
        .sel_i(imm_src_i),
        .data_i(imm_mux_bus),
        .data_o(imm_o)
    );
  
endmodule

    
    
   


// ok dans rv32i, le premier registre x0, celui de [7:0]
// reste toujours 0x00000000 peu importe lecture ou écriture

// donc je dois faire un wrapper autours de notre register_file générique

module register_file #(
    parameter int unsigned REG_WIDTH,
	parameter int unsigned NUM_REGS
) (
  	input  logic clk_i,
    input  logic en_i,
  
  	input  logic [NUM_REGS-1:0] rst_n_i,
  	input  logic [NUM_REGS-1:0] wr_en_i,
  
  	input  logic [NUM_REGS-1:0][REG_WIDTH-1:0] wr_data_i,
  	output logic [NUM_REGS-1:0][REG_WIDTH-1:0] rd_data_o
);
    
  	for (genvar i = 0; i < NUM_REGS; i++) begin : gen_regs
      	register #(
          	.WIDTH(REG_WIDTH)
        ) u_reg (
          	.clk_i(clk_i),
          	.rst_n_i(rst_n_i[i]),
          	.en_i(en_i && wr_en_i[i]),
          	.data_i(wr_data_i[i]),
          	.data_o(rd_data_o[i])
      	);
	end
  
endmodule


// genre rv32i_register_file

// genre juste disable reg0


    
    

//localparam int unsigned RV32I_REGF_WIDTH = 32;
localparam int unsigned RVXI_REG_NUM = 32;

module rvxi_register_file #(
  	parameter int unsigned XLEN
) (
	input  logic clk_i,
  	input  logic en_i,
  
  	input  logic [RVXI_REG_NUM-1:0] rst_n_i,
    input  logic [RVXI_REG_NUM-1:0] wr_en_i,
  
  	input  logic [RVXI_REG_NUM-1:0][XLEN-1:0] wr_data_i,
  	output logic [RVXI_REG_NUM-1:0][XLEN-1:0] rd_data_o
);
  
    initial begin
          assert (XLEN == 32 || XLEN == 64)
              else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end
    
  	//localparam logic INIT_EN_LP = '1;

    register_file #(
          .REG_WIDTH(XLEN),
          .NUM_REGS(RVXI_REG_NUM)
    ) u_underlying_regf (
          .clk_i(clk_i),
          .en_i(en_i),
          .rst_n_i(rst_n_i),
      	  .wr_en_i(wr_en_i),
          .wr_data_i(wr_data_i),
          .rd_data_o(rd_data_o)
    );
  
endmodule

    
    
    
    
    
    
// A LA FIN, REGISTER FILE QUI EST LES 32 REG DE NOTRE RV32I
    
    
    
/***********************************************************************************************/
    
    
    // hazart_detection_unit
    //	il se trouve dans le ID et il verif les addresses des registres pour détecter dépendance
    //  si il en trouve une, il déclanche un stall -> ce qui fait 3 choses:
    //														- on bloque le pc, il reste sur la même addresse
    //														- on bloque l'étage du IF et du ID
    //														- un mux force tous les signaux d'écriture de ce qui se trouve avant le ID/EX
    //														  à 0 (une bubble) pour invalider le pipeline avant (faut quand même enovyer quelque chose dans ID/EX)
    
    // le forwarding (multiplexer de forwarding)
    //	 mécanisme présent dans le EX qui permet d'éviter d'attendre qu'une valeur dont une instruction pécédente soit écrite dans le registre pour qu'une
    //	 instruction courante dépendante puisse la lire. Le forwarding consiste a passer la valeur directement entre les deux comme un peu le store-to-load-forwarding.
    
    
    // on a les pipeline registers qui sont les registres inter-étage comme par exemple IF/ID, ID/EX, EX/MEM et MEM/WB.
    // ce sont des registres entiers, pas des entrées dans le register file.
    // ce register ne contient qu'une seule entrée, de la taille du packed struct, et sert a gerer les stall (bloquer avec en i guess), flush (mettre bit valid 0)
    
    
    
// exemple de struct packed
    
    /*
    
typedef struct packed {
	logic        valid;
    logic [7:0]  sensor_id;
    logic [15:0] measurement;
} sensor_packet_t;

sensor_packet_t packet_d;
sensor_packet_t packet_q;
    
    
    
    

typedef enum logic [6:0] {
    OP_LOAD     = 7'b0000011,
    OP_MISC_MEM = 7'b0001111,
    OP_I_ALU    = 7'b0010011,
    OP_AUIPC    = 7'b0010111,
    OP_STORE    = 7'b0100011,
    OP_R_TYPE   = 7'b0110011,
    OP_LUI      = 7'b0110111,
    OP_BRANCH   = 7'b1100011,
    OP_JALR     = 7'b1100111,
    OP_JAL      = 7'b1101111,
    OP_SYSTEM   = 7'b1110011
} opcode_e;

    
    // PAS CERTAIN QUE CES STRUCT SERVENT FINALEMENT
    

  typedef struct packed { // register type
      logic [6:0] funct7; // [31:25]
      logic [4:0] rs2;    // [24:20]
      logic [4:0] rs1;    // [19:15]
      logic [2:0] funct3; // [14:12]
      logic [4:0] rd;     // [11:7]
      logic [6:0] opcode; // [6:0]
  } inst_r_t;


  typedef struct packed {   // immediate type
      logic [11:0] imm;     // [31:20]
      logic [4:0]  rs1;     // [19:15]
      logic [2:0]  funct3;  // [14:12]
      logic [4:0]  rd;      // [11:7]
      logic [6:0]  opcode;  // [6:0]
  } inst_i_t;


  typedef struct packed {   // store type
      logic [6:0] imm_11_5; // [31:25]
      logic [4:0] rs2;      // [24:20]
      logic [4:0] rs1;      // [19:15]
      logic [2:0] funct3;   // [14:12]
      logic [4:0] imm_4_0;  // [11:7]
      logic [6:0] opcode;   // [6:0]
  } inst_s_t;


  typedef struct packed {   // branch type
      logic [0:0] imm_12;   // [31]
      logic [5:0] imm_10_5; // [30:25]
      logic [4:0] rs2;      // [24:20]
      logic [4:0] rs1;      // [19:15]
      logic [2:0] funct3;   // [14:12]
      logic [3:0] imm_4_1;  // [11:8]
      logic [0:0] imm_11;   // [7]
      logic [6:0] opcode;   // [6:0]
  } inst_b_t;


  typedef struct packed {  // upper immediate type
      logic [19:0] imm;    // [31:12]
      logic [4:0]  rd;     // [11:7]
      logic [6:0]  opcode; // [6:0]
  } inst_u_t;


  typedef struct packed {    // jump type
      logic [0:0] imm_20;    // [31]
      logic [9:0] imm_10_1;  // [30:21]
      logic [0:0] imm_11;    // [20]
      logic [7:0] imm_19_12; // [19:12]
      logic [4:0] rd;        // [11:7]
      logic [6:0] opcode;    // [6:0]
  } inst_j_t;

    
    
    
    typedef union packed { // 32-bit instruction packed union
      logic [31:0] raw;
      inst_r_t	   r;
      inst_i_t	   i;
      inst_s_t	   s;
      inst_b_t	   b;
      inst_u_t 	   u;
      inst_j_t	   j;
    } rv32_instr_union_t;

    
    
    
    
typedef struct packed {
    logic 		 valid; // bubble par exemple serait 0
  	logic [31:0] pc;
  	logic [31:0] instr;
} if_id_t; // 65 bits

if_id_t if_id_d; // valeurs PRODUITES par le fetch
if_id_t if_id_q; // valeurs que RECOIT le decode
    
    

    
typedef struct packed { // ajouter le pc potentiellement
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic [31:0] imm;
    logic [0:0]  alu_src;
	logic [0:0] alu_control; // faut set la taille, soit c'est le sel ou une valueur 7-bit de l'enum en haut
} id_ex_t;
    
    
     
  
  rs1_data	Premier opérande pour les calculs et comparaisons
  rs2_data	Deuxième opérande, comparaison ou donnée à stocker
  imm	Valeur immédiate reconstruite par ID
  ALUSrc	Sélectionne rs2_data ou imm pour l'entrée B de l'ALU
  ALUControl	Indique quelle opération l'ALU doit effectuer
   
   */
  
    
       
// register #(.REG_WIDTH($bits(if_id_t)))... exemple de pipeline register pour le IF/ID 
    
// il serait pertinent de faire un module spécifique pour IF/ID par exemple
    
    /*
    
    
typedef struct packed {
    
} ex_mem_t;
    
    
typedef struct packed {
    
} mem_wb_t;
    
    
    
    
        
    
    
    
    
    

module nom_pour_le_decoder2 (
    input if_id_t if_id_i,
  	output id_ex_t id_ex_o
  	output rv32_instr_union_t instr_o
);
  
endmodule
    
    
    
    
    
    
    
// L'IDÉE ÉTAIT BONNE MAIS C'EST PAS CE QU'IL FAUT FAIRE, ON RECOMMENCE EN HAUT.
module nom_pour_le_decoder (
    input if_id_t if_id_i,
  	output id_ex_t id_ex_o
  	output rv32_instr_union_t instr_o
);
  initial begin
    if ($bits(instr_union_t) != 32)
        $fatal(1, "Invalid instruction union size");
  end
  
  // ICI IL FAUT GÉRER SI C'EST UNE BUBBLE AVEC (if_id_i.valid == 0)
  
  
  
  
  logic opcode;
  assign opcode = instr_i[6:0];
  
  
  
  
  // version basic hardcoded, peut etre eliminer directement lenum opcode
  
  logic is_r_t, is_i_t, is_s_t, is_b_t, is_u_t, is_j_t;
  
  assign is_r_t = ~|(opcode ^ opcode_e::OP_R_TYPE);
  
  assign is_i_t = ~|(opcode ^ opcode_e::OP_LOAD)	 ||
    			  ~|(opcode ^ opcode_e::OP_MISC_MEM) ||
   				  ~|(opcode ^ opcode_e::OP_I_ALU)    ||
    			  ~|(opcode ^ opcode_e::OP_JALR)  	 ||
    			  ~|(opcode ^ opcode_e::OP_SYSTEM);
  
  assign is_s_t = ~|(opcode ^ opcode_e::OP_STORE);
  
  assign is_b_t = ~|(opcode ^ opcode_e::OP_BRANCH);
  
  assign is_u_t = ~|(opcode ^ opcode_e::OP_AUIPC) ||
    			  ~|(opcode ^ opcode_e::OP_LUI);
  
  assign is_j_t = ~|(opcode ^ opcode_e::OP_JAL);
  
  
  // one hot to binary convertor, faut au faire un module.
  
  
  
  logic [5:0] fmt_oh;  // one hot format
  logic [2:0] fmt_idx; // to binary index 

  assign fmt_oh = {
      is_j_t,
      is_u_i,
      is_b_i,
      is_s_i,
      is_i_t,
      is_r_t
  };
  
  always_ff @(posedge clk_i) begin
    if (instr_valid_i) begin
        assert ($onehot(fmt_oh))
            else $fatal(1, "Invalid instruction format");
    end
  end

  instr_o = instr_i;
  
  
  
  
  // probablement ici qu'on call le convertor, jsp en vrai
  
  assign fmt_idx = {
      fmt_oh[5] | fmt_oh[4],
      fmt_oh[3] | fmt_oh[2],
  	  fmt_oh[5] | fmt_oh[3] | fmt_oh[1]
  };
  
  
  // ensuite, on peut mettre le index dans le mux pour sélectionner la bonne sortie du decodage,
  //	sert aussi a savoir quoi encoyer dans les champs respectifs a: rs1, b: ALUSrc (0 ou 1) et c: rs2 COMME ENTRÉE EX
  
  
  
  
  logic rs1
  

  
  

   rs1_data	Premier opérande pour les calculs et comparaisons
  rs2_data	Deuxième opérande, comparaison ou donnée à stocker
  imm	Valeur immédiate reconstruite par ID
  ALUSrc	Sélectionne rs2_data ou imm pour l'entrée B de l'ALU
  ALUControl	Indique quelle opération l'ALU doit effectuer
   
   */
  
  // potentiellement passer le pc pour pouvoir le modifier a l'intérieur de l'étage EX
  
  
  
  
  
  
   
  
  // decoupage de l'instruction en ses différents potentiels types
  
  
  
  
  
  
  
  /*
  inst_r_t dec_inst_r;
  assign dec_inst_r = {
      instr_i[31:25],
      instr_i[24:20],
      instr_i[19:15],
      instr_i[14:12],
      instr_i[11:7],
      instr_i[6:0]
  };

  inst_i_t dec_inst_i;
  assign dec_inst_i = {
      instr_i[31:20],
      instr_i[19:15],
      instr_i[14:12],
      instr_i[11:7],
      instr_i[6:0]
  };

  inst_s_t dec_inst_s;
  assign dec_inst_s = {
      instr_i[31:25],
      instr_i[24:20],
      instr_i[19:15],
      instr_i[14:12],
      instr_i[11:7],
      instr_i[6:0]
  };

  inst_b_t dec_inst_b;
  assign dec_inst_b = {
      instr_i[31],
      instr_i[30:25],
      instr_i[24:20],
      instr_i[19:15],
      instr_i[14:12],
      instr_i[11:8],
      instr_i[7],
      instr_i[6:0]
  };

  inst_u_t dec_inst_u;
  assign dec_inst_u = {
      instr_i[31:12],
      instr_i[11:7],
      instr_i[6:0]
  };

  inst_j_t dec_inst_j;
  assign dec_inst_j = {
      instr_i[31],
      instr_i[30:21],
      instr_i[20],
      instr_i[19:12],
      instr_i[11:7],
      instr_i[6:0]
  };
  
  
  
  // sélection du bon décodage en condition du format index 3-bit généré depuis la logique plus haut
  
  
  
  

  logic [31:0] imm_mux_bus [6]; // [XLEN-1:0] mais pour l'instant, c'est hardcodé 32-bit
  
  assign imm_mux_bus = '{
  	dec_inst_r, // imm_bus[0]
  	dec_inst_i, // imm_bus[1]
  	dec_inst_s, // imm_bus[2]
  	dec_inst_b, // imm_bus[3]
  	dec_inst_u, // imm_bus[4]
  	dec_inst_j  // imm_bus[5]
  };
  
  mux_nto1 #(
    .NB_IN(6),
    .DATA_WIDTH(32) // hardcodé 32-bit pour l'instant
  ) (
    .sel_i(fmt_idx),
    .data_i(imm_mux_bus)
  );
  
  */
  
  
  
  
  
  
  
  /*
    logic [XLEN-1:0] imm_mux_bus [6]; 

    assign imm_mux_bus = '{
        imm_r_type, // imm_bus[0]
        imm_i_type, // imm_bus[1]
        imm_s_type, // imm_bus[2]
        imm_b_type, // imm_bus[3]
        imm_u_type, // imm_bus[4]
        imm_j_type  // imm_bus[5]
    };
  */
  
  /*
 mux_nto1 #(
            .NB_IN(UL_SIZE_LP),
            .DATA_WIDTH(DATA_WIDTH)
        ) u_underlying_mux (
            .sel_i(sel_i[SEL_WIDTH_LP-1:1]),
            .data_i(stage_res_w),
            .data_o(data_o)
        );
  */
  
  
  
  
  
  
  
  
  
  
  
  
  
  /*
  l      inst_r_t	   r;
      inst_i_t	   i;
      inst_s_t	   s;
      inst_b_t	   b;
      inst_u_t 	   u;
      inst_j_t	   j;
  
  
  
      
     
endmodule
    
 */
    
    
    // BON DONC ON RECOMMENCE ICI AVEC LE BON MODÈLE. C'EST JAMAIS PERDU, ON POURRA RÉUTILISER DES MORCEAUX DU CODE EN HAUT.
    // MODÈLE D'INTERNET, NOTE POUR DEMAIN: COMPRENDS LE AVANT DE L'UTILISER, C'EST LE MEILLEUR A FAIRE.
    
    
/***************************************************************************************************/
    
    
      
    
    // hazart_detection_unit
    //	il se trouve dans le ID et il verif les addresses des registres pour détecter dépendance
    //  si il en trouve une, il déclanche un stall -> ce qui fait 3 choses:
    //														- on bloque le pc, il reste sur la même addresse
    //														- on bloque l'étage du IF et du ID
    //														- un mux force tous les signaux d'écriture de ce qui se trouve avant le ID/EX
    //														  à 0 (une bubble) pour invalider le pipeline avant (faut quand même enovyer quelque chose dans ID/EX)
    
    // le forwarding (multiplexer de forwarding)
    //	 mécanisme présent dans le EX qui permet d'éviter d'attendre qu'une valeur dont une instruction pécédente soit écrite dans le registre pour qu'une
    //	 instruction courante dépendante puisse la lire. Le forwarding consiste a passer la valeur directement entre les deux comme un peu le store-to-load-forwarding.
    
    
    // on a les pipeline registers qui sont les registres inter-étage comme par exemple IF/ID, ID/EX, EX/MEM et MEM/WB.
    // ce sont des registres entiers, pas des entrées dans le register file.
    // ce register ne contient qu'une seule entrée, de la taille du packed struct, et sert a gerer les stall (bloquer avec en i guess), flush (mettre bit valid 0)
    
    
    
// exemple de struct packed
    
    
    
    
package rvxi_types_pkg;

    // CONTROL TYPES
    
    
    typedef enum logic [4:0] {
        EXC_INSTR_ADDR_MISALIGNED = 5'd0,
        EXC_INSTR_ACCESS_FAULT    = 5'd1,
        EXC_ILLEGAL_INSTR         = 5'd2,
        EXC_BREAKPOINT            = 5'd3,
        EXC_LOAD_ADDR_MISALIGNED  = 5'd4,
        EXC_LOAD_ACCESS_FAULT     = 5'd5,
        EXC_STORE_ADDR_MISALIGNED = 5'd6,
        EXC_STORE_ACCESS_FAULT    = 5'd7,
        EXC_ECALL_U_MODE          = 5'd8,
        EXC_ECALL_S_MODE          = 5'd9,
        EXC_ECALL_M_MODE          = 5'd11,
        EXC_INSTR_PAGE_FAULT      = 5'd12,
        EXC_LOAD_PAGE_FAULT       = 5'd13,
        EXC_STORE_PAGE_FAULT      = 5'd15,
        EXC_SOFTWARE_CHECK        = 5'd18,
        EXC_HARDWARE_ERROR        = 5'd19
    } exception_code_e;

    
    typedef enum logic [1:0] {
        EXC_RES_NONE,
      	EXC_RES_HALT, // stop complet du cpu, attends un reset
        EXC_RES_TRAP, // redirige l'execution vers le trap manager
        EXC_RES_RETRY
    } exception_resolution_e;

    
    
    typedef enum logic {
      	CPU_RUNNING = 1'b0,
        CPU_HALTED  = 1'b1
    } cpu_state_e;
    
    typedef enum logic [1:0] {
        PC_NEXT   = 2'd0, // PC + 4
        PC_TARGET = 2'd1 // choisir le target_pc
    } pc_sel_e;

    

    typedef enum logic {
        ALU_A_RS1 = 1'b0,
        ALU_A_PC  = 1'b1
    } alu_a_sel_e;

    typedef enum logic {
        ALU_B_RS2 = 1'b0,
        ALU_B_IMM = 1'b1
    } alu_b_sel_e;
    
    
    typedef enum logic [6:0] {
        OP_LOAD     = 7'b0000011,
        OP_MISC_MEM = 7'b0001111,
        OP_I_ALU    = 7'b0010011,
        OP_AUIPC    = 7'b0010111,
        OP_STORE    = 7'b0100011,
        OP_R_TYPE   = 7'b0110011,
        OP_LUI      = 7'b0110111,
        OP_BRANCH   = 7'b1100011,
        OP_JALR     = 7'b1100111,
        OP_JAL      = 7'b1101111,
        OP_SYSTEM   = 7'b1110011,
      
      	OP_I_ALU_32  = 7'b0011011, // pour rv64i, même encodage que I
		OP_R_TYPE_32 = 7'b0111011  // rv64i, même encodage que R
    } opcode_e;


    typedef enum logic [3:0] {
        ALU_ADD    = 4'd0,
        ALU_SUB    = 4'd1,
        ALU_AND    = 4'd2,
        ALU_OR     = 4'd3,
        ALU_XOR    = 4'd4,
        ALU_SLL    = 4'd5,
        ALU_SRL    = 4'd6,
        ALU_SRA    = 4'd7,
        ALU_SLT    = 4'd8,
        ALU_SLTU   = 4'd9,
        ALU_PASS_B = 4'd10
    } alu_op_e;

    typedef enum logic [3:0] {
        BR_NONE = 4'd0,
        BR_EQ   = 4'd1,
        BR_NE   = 4'd2,
        BR_LT   = 4'd3,
        BR_GE   = 4'd4,
        BR_LTU  = 4'd5,
        BR_GEU  = 4'd6,
        BR_JAL  = 4'd7,
        BR_JALR = 4'd8
    } branch_e;

    typedef enum logic [1:0] {
        MEM_NONE  = 2'd0,
        MEM_LOAD  = 2'd1,
        MEM_STORE = 2'd2
    } mem_op_e;

    typedef enum logic [1:0] {
      	WB_NONE = 2'd0,
        WB_ALU  = 2'd1,
        WB_MEM  = 2'd2,
        WB_PC4  = 2'd3
    } wb_sel_e;
    
    
    /********/
    
    
    typedef struct packed {
        logic            				  valid;
        exception_code_e 				  cause;
      	logic [rvxi_config_pkg::XLEN-1:0] tval;
    } exception_info_t;
    

    typedef struct packed {
        logic                  source_valid;
        exception_resolution_e resolution;
    } exception_directive_t; 


    /********/
    
    
    
    typedef struct packed {
        logic stall_all;

        logic pc_if_stall;
        logic if_id_stall;
        logic id_ex_stall;
        logic ex_mem_stall;
        logic mem_wb_stall;
    } pipe_stall_ctrl_t;


    typedef struct packed {
        logic flush_all;
        logic flush_frontend;

        // logic pc_if_flush;
        logic if_id_flush;
        logic id_ex_flush;
        logic ex_mem_flush;
        logic mem_wb_flush;
    } pipe_flush_ctrl_t;
    
    /********/
    
    
    typedef struct packed {
      	logic [rvxi_config_pkg::XLEN-1:0] 	  addr;
      	logic [rvxi_config_pkg::XLEN-1:0] 	  wdata;
        logic [(rvxi_config_pkg::XLEN/8)-1:0] wstrb;
    } dmem_ctrl_t;
    
    
    /********/
    
    
    typedef struct packed {
        logic pc_if_en;
        logic if_id_en;
        logic id_ex_en;
        logic ex_mem_en;
        logic mem_wb_en;
    } pipe_reg_en_t;
    
    
    typedef struct packed {
        logic if_id_valid;
        logic id_ex_valid;
        logic ex_mem_valid;
        logic mem_wb_valid;
    } pipe_instr_valid_t;
    
    
    
    // à refactoriser pour faire EXACTEMENT COMME dmem_ctrl_t 
    typedef struct packed {
      	logic [rvxi_config_pkg::XLEN-1:0] 	     addr;
        logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr;
    } imem_bus_t;

    
	/********/



    // PC IN
    
 
    typedef struct packed {
        pc_sel_e     					  pc_sel; // sel pour le mux, est NEXT PAR DÉFAUT
      	logic [rvxi_config_pkg::XLEN-1:0] curr_pc; // c'est le pc courant du registre
        logic [rvxi_config_pkg::XLEN-1:0] target_pc;  // l'adresse calculée par EX (pc_ex + imm ou rs1 + imm)
    } pc_in_t;
    
    
    // PC -> IF
    
    typedef struct packed {
        logic        	 valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] pc;
    } pc_if_t;
    
    
    // IF -> ID

    typedef struct packed {
        logic            valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] 		 pc;
        logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr;
    } if_id_t;


    // ID -> EX

    typedef struct packed {
        logic        	  valid;
         exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] 		 pc;
        logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr;

      	logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rs1;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rs2;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rd;

        logic        uses_rs1;
        logic        uses_rs2;

        logic [rvxi_config_pkg::XLEN-1:0] rs1_data;
      	logic [rvxi_config_pkg::XLEN-1:0] rs2_data; // lu dans register file
        logic [rvxi_config_pkg::XLEN-1:0] imm;

        alu_a_sel_e  alu_a_sel;
        alu_b_sel_e  alu_b_sel;
        alu_op_e     alu_op;

        branch_e     branch;

        mem_op_e     mem_op;
        logic [2:0]  mem_funct3;

        logic        reg_write;
        wb_sel_e     wb_sel;
    } id_ex_t;


    // EX -> MEM


	typedef struct packed {
        logic        	 valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] pc;
      logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr; // maybe redondant encore

        logic [rvxi_config_pkg::XLEN-1:0] alu_result;
        logic [rvxi_config_pkg::XLEN-1:0] store_data;
        logic [rvxi_config_pkg::XLEN-1:0] pc_plus4;

        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0]  rd;

        mem_op_e     mem_op;
        logic [2:0]  mem_funct3;

        logic        reg_write;
        wb_sel_e     wb_sel;
    } ex_mem_t;


    // MEM -> WB

	typedef struct packed {
        logic       	 valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] pc;
      logic [rvxi_config_pkg::INSTR_WIDTH-1:0] instr; // maybe redondant

        logic [rvxi_config_pkg::XLEN-1:0] wb_data;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0]  rd;

        logic        reg_write;
    } mem_wb_t;
    
    
    // WB -> OUT
    

    typedef struct packed {
        logic            valid;
        exception_info_t exception;

        logic [rvxi_config_pkg::XLEN-1:0] 			data;
        logic [rvxi_config_pkg::REG_ADDR_WIDTH-1:0] rd;
        logic wr_en;
    } wb_out_t;
    
    
    // a la fin, après le wb, au commit, un module exception manager gère l'exception voyagée

endpackage

/*************************************************/
    

    
    
    
module rvxi_pc_stage #(
   	parameter int unsigned XLEN 
) (
  	input  rvxi_types_pkg::pc_in_t pc_in_i,
    output rvxi_types_pkg::pc_if_t pc_if_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
  	assign pc_if_o.valid = '1;
  	assign pc_if_o.exception = '0;
  
    logic [XLEN-1:0] pc_plus_4;
    assign pc_plus_4 = pc_in_i.curr_pc + 4;  
  
  
  	logic [XLEN-1:0] pc_target_mux_bus [2];

    assign pc_target_mux_bus = '{
        pc_plus_4,
        pc_in_i.target_pc
    };
  
  	mux_nto1 #(
      	.NB_IN($size(pc_target_mux_bus)),
      	.DATA_WIDTH(XLEN)
    ) u_pc_target_mux (
      	.sel_i(pc_in_i.pc_sel),
      	.data_i(pc_target_mux_bus),
      	.data_o(pc_if_o.pc)
    );

endmodule
    
    
    
    
    

module rvxi_if_stage #(
   	parameter int unsigned XLEN 
) (
  	input  rvxi_types_pkg::pc_if_t pc_if_i,
  	output rvxi_types_pkg::if_id_t if_id_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  	assign if_id_o.valid = pc_if_i.valid;
  	assign if_id_o.pc = pc_if_i.pc;
  
 
  	logic [1:0] pc_aligned_mux_sel;
  	assign pc_aligned_mux_sel = (pc_if_i.pc[1:0] == 2'b00)
                         	  || pc_if_i.exception.valid;
  
  
  	rvxi_types_pkg::exception_info_t misaligned_pc_exc;
  	
  	assign misaligned_pc_exc = '{
        valid : '1,
        cause : rvxi_types_pkg::EXC_INSTR_ADDR_MISALIGNED,
      	tval  : pc_if_i.pc
    };
  
  
  	logic [$bits(rvxi_types_pkg::exception_info_t)-1:0] pc_exc_mux_bus [2];

    assign pc_exc_mux_bus = '{
        misaligned_pc_exc,
        pc_if_i.exception
    };

  	mux_nto1 #(
      	.NB_IN($size(pc_exc_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::exception_info_t))
    ) u_pc_target_mux (
      	.sel_i(pc_aligned_mux_sel),
      	.data_i(pc_exc_mux_bus),
      	.data_o(if_id_o.exception)
    );
  
endmodule
    
    
    
    
    
 
module rv32i_id_stage (
    input  rvxi_types_pkg::if_id_t if_id_i,
	output rvxi_types_pkg::id_ex_t id_ex_o
);

  	rvxi_types_pkg::opcode_e instr_opcode;
  	logic [2:0] 			 instr_funct3;
  	logic 					 instr_funct7_b5;
  
    assign instr_opcode    = rvxi_types_pkg::opcode_e'(if_id_i.instr[6:0]);
    assign instr_funct3    = if_id_i.instr[14:12];
  	assign instr_funct7_b5 = if_id_i.instr[30];
  
  	logic const_zero;
 	assign const_zero = 0;
  
  
  
  
  	localparam logic [31:0] ECALL_ENCODING  = 32'h00000073;
	localparam logic [31:0] EBREAK_ENCODING = 32'h00100073;
  
  	localparam rvxi_types_pkg::exception_code_e DEFAULT_EXC_ECALL_CODE = rvxi_types_pkg::EXC_ECALL_M_MODE; // m-mode by default
  
  
  	rvxi_types_pkg::exception_info_t opsys_ecall_exc;
  	rvxi_types_pkg::exception_info_t opsys_ebreak_exc; 
  
    assign opsys_ecall_exc = '{
      	valid : (if_id_i.valid && !if_id_i.exception.valid),
      	cause : DEFAULT_EXC_ECALL_CODE,
      	tval : '0
    };
  
    assign opsys_ebreak_exc = '{
		valid : (if_id_i.valid && !if_id_i.exception.valid),
      	cause : rvxi_types_pkg::EXC_BREAKPOINT,
      	tval  : '0
    };
  
  
  	logic [1:0] opsys_exc_mux_sel;
  
    assign opsys_exc_mux_sel = {
        (if_id_i.instr == EBREAK_ENCODING),
        (if_id_i.instr == ECALL_ENCODING)
    };
  
  
  	logic [$bits(rvxi_types_pkg::exception_info_t)-1:0] opsys_exc_mux_bus [3];

    assign opsys_exc_mux_bus = '{
      	if_id_i.exception,
      	opsys_ecall_exc,
        opsys_ebreak_exc
    };
  
  
  	rvxi_types_pkg::exception_info_t sys_exc_mux_out;
  
    mux_nto1 #(
      	.NB_IN($size(opsys_exc_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::exception_info_t))
    ) u_opsys_exc_mux (
      	.sel_i(opsys_exc_mux_sel & {$bits(opsys_exc_mux_sel){~if_id_i.exception.valid}}),
      	.data_i(opsys_exc_mux_bus),
      	.data_o(sys_exc_mux_out)
    );
  
  
  
 
  	logic [$bits(rvxi_types_pkg::branch_e)-1:0] branch_mux_bus [8];

    assign branch_mux_bus = '{
        rvxi_types_pkg::BR_EQ,   // 000 - BR_EQ
        rvxi_types_pkg::BR_NE,   // 001 - BR_NE
        rvxi_types_pkg::BR_NONE, // 010 - INVALID
        rvxi_types_pkg::BR_NONE, // 011 - INVALID
        rvxi_types_pkg::BR_LT,   // 100 - BR_LT
        rvxi_types_pkg::BR_GE,   // 101 - BR_GE
        rvxi_types_pkg::BR_LTU,  // 110 - BR_LTU
        rvxi_types_pkg::BR_GEU   // 111 - BR_GEU
    };
  
 	rvxi_types_pkg::branch_e branch_mux_out;
  
    mux_nto1 #(
      	.NB_IN($size(branch_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::branch_e))
    ) u_ebranch_sel_mux (
      	.sel_i(instr_funct3),
      	.data_i(branch_mux_bus),
      	.data_o(branch_mux_out)
    );
  
  
  
  
  	logic is_r_type;
  	assign is_r_type = (instr_opcode == rvxi_types_pkg::OP_R_TYPE) ||
                   	   (instr_opcode == rvxi_types_pkg::OP_R_TYPE_32);
  
  	logic [$bits(rvxi_types_pkg::alu_op_e)-1:0] alu_op_mux_bus [8];

    assign alu_op_mux_bus = '{
     	(is_r_type && instr_funct7_b5) ? rvxi_types_pkg::ALU_SUB : rvxi_types_pkg::ALU_ADD,
      	rvxi_types_pkg::ALU_SLL,
      	rvxi_types_pkg::ALU_SLT,
      	rvxi_types_pkg::ALU_SLTU,
     	rvxi_types_pkg::ALU_XOR,
      	(instr_funct7_b5) ? rvxi_types_pkg::ALU_SRA : rvxi_types_pkg::ALU_SRL,
		rvxi_types_pkg::ALU_OR,
      	rvxi_types_pkg::ALU_AND
    };
  
  	rvxi_types_pkg::alu_op_e alu_op_mux_out;
  
    mux_nto1 #(
      	.NB_IN($size(alu_op_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::alu_op_e))
    ) u_ealu_sel_mux (
      	.sel_i(instr_funct3),
      	.data_i(alu_op_mux_bus),
      	.data_o(alu_op_mux_out)
    );
  

  

    rvxi_types_pkg::id_ex_t decoded_load; 	   // I
    rvxi_types_pkg::id_ex_t decoded_misc_mem;  // I* FENCE
    rvxi_types_pkg::id_ex_t decoded_i_alu;	   // I
    rvxi_types_pkg::id_ex_t decoded_auipc;	   // U
    rvxi_types_pkg::id_ex_t decoded_store;	   // S
    rvxi_types_pkg::id_ex_t decoded_r_type;	   // R
    rvxi_types_pkg::id_ex_t decoded_lui;	   // U
    rvxi_types_pkg::id_ex_t decoded_branch;	   // B
    rvxi_types_pkg::id_ex_t decoded_jalr;	   // I
    rvxi_types_pkg::id_ex_t decoded_jal;	   // J
    rvxi_types_pkg::id_ex_t decoded_system;	   // I* ECALL/EBREAK

    rvxi_types_pkg::id_ex_t decoded_i_alu_32;  // I
    rvxi_types_pkg::id_ex_t decoded_r_type_32; // R


  
  
  	assign decoded_load = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op : rvxi_types_pkg::MEM_LOAD,
        mem_funct3 : if_id_i.instr[14:12],

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_MEM
    };


    assign decoded_misc_mem = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
        rd  : const_zero,

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '0,
        wb_sel : rvxi_types_pkg::WB_NONE
    };

  
  	assign decoded_i_alu = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


  	assign decoded_auipc = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
    	rd  : if_id_i.instr[11:7],

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_PC,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
 		mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


    assign decoded_store = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : if_id_i.instr[24:20],
        rd  : const_zero,

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_STORE,
        mem_funct3 : if_id_i.instr[14:12],

        reg_write : '0,
        wb_sel    : rvxi_types_pkg::WB_NONE
    };


    assign decoded_r_type = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : if_id_i.instr[24:20],
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


  	assign decoded_lui = '{
   		valid	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
    	rd  : if_id_i.instr[11:7],

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
    	imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_PASS_B,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


    assign decoded_branch = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15]	,
        rs2 : if_id_i.instr[24:20],
        rd  : const_zero,

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
      	imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : branch_mux_out,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '0,
        wb_sel    : rvxi_types_pkg::WB_NONE
    };


  	assign decoded_jalr = '{ 
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_JALR,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_PC4
    };


  	assign decoded_jal = '{ 
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_PC,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_JAL,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_PC4
    };

  
    assign decoded_system = '{
        valid 	  : if_id_i.valid,
        exception : sys_exc_mux_out,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : const_zero,
        rs2 : const_zero,
        rd  : const_zero,

        uses_rs1 : '0,
        uses_rs2 : '0,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm      : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : rvxi_types_pkg::ALU_ADD,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '0,
        wb_sel    : rvxi_types_pkg::WB_NONE
    };


    assign decoded_i_alu_32 = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : const_zero,
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '0,
      
        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_IMM,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };


    assign decoded_r_type_32 = '{
   		valid 	  : if_id_i.valid,
        exception : if_id_i.exception,

        pc 	  : if_id_i.pc,
        instr : if_id_i.instr,

        rs1 : if_id_i.instr[19:15],
        rs2 : if_id_i.instr[24:20],
        rd  : if_id_i.instr[11:7],

        uses_rs1 : '1,
        uses_rs2 : '1,

        rs1_data : const_zero,
        rs2_data : const_zero,
        imm 	 : const_zero,

        alu_a_sel : rvxi_types_pkg::ALU_A_RS1,
        alu_b_sel : rvxi_types_pkg::ALU_B_RS2,
        alu_op    : alu_op_mux_out,

        branch : rvxi_types_pkg::BR_NONE,

        mem_op     : rvxi_types_pkg::MEM_NONE,
        mem_funct3 : const_zero,

        reg_write : '1,
        wb_sel    : rvxi_types_pkg::WB_ALU
    };

  
  

   	logic [$bits(rvxi_types_pkg::id_ex_t)-1:0] decode_mux_bus [16];

    assign decode_mux_bus = '{
        decoded_load,       // 0  - OP_LOAD 
        '0,                 // 1  - UNUSED  
        '0,                 // 2  - UNUSED
        decoded_misc_mem,   // 3  - OP_MISC_MEM
        decoded_i_alu,      // 4  - OP_I_ALU 
        decoded_auipc,      // 5  - OP_AUIPC
        decoded_i_alu_32,   // 6  - OP_I_ALU_32
        '0,                 // 7  - UNUSED
        decoded_store,      // 8  - OP_STORE 
        decoded_jalr,       // 9  - OP_JALR
        decoded_branch,     // 10 - OP_BRANCH 
        decoded_jal,        // 11 - OP_JAL
        decoded_r_type,     // 12 - OP_R_TYPE
        decoded_lui,        // 13 - OP_LUI 
        decoded_r_type_32,  // 14 - OP_R_TYPE_32
        decoded_system      // 15 - OP_SYSTEM
    };
  
  
    logic [3:0] decode_mux_sel;

    assign decode_mux_sel[3] = instr_opcode[5];
    assign decode_mux_sel[2] = instr_opcode[4];

    assign decode_mux_sel[1] = instr_opcode[3]
                             | (instr_opcode[6] & ~instr_opcode[2]);

    assign decode_mux_sel[0] = instr_opcode[2]
                             | (instr_opcode[6] & instr_opcode[4]);
  
  
    mux_nto1 #(
      	.NB_IN($size(decode_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::id_ex_t))
    ) u_decode_sel_mux (
      	.sel_i(decode_mux_sel),
      	.data_i(decode_mux_bus),
      	.data_o(id_ex_o)
    );
 
endmodule
    
    
    
    
    
    
    
    
    
    
    
    
    
// rv32i et rv64i only
    // mettre taille generique et tout  
    
localparam int unsigned RVXI_ALU_OP_NUM = 11;
    
module rvxi_alu #( 
  	parameter int unsigned XLEN
) (
  	input  rvxi_types_pkg::alu_op_e op_i,

  	input  logic [XLEN-1:0] operand_a_i,
  	input  logic [XLEN-1:0] operand_b_i,
  
  	output logic [XLEN-1:0] result_o
);
  
	initial begin
      	rvxi_types_pkg::alu_op_e op;
      
      	assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
      
        assert(op.num() == RVXI_ALU_OP_NUM)
          	else $fatal(1, "Invalid number of ALU operations: got %0d, expected %0d", op.num(), RVXI_ALU_OP_NUM);
      
      	assert($bits(rvxi_types_pkg::alu_op_e) == $clog2(RVXI_ALU_OP_NUM))
          	else $fatal(1, "Invalid alu_op_e width: got %0d bits, expected %0d", $bits(rvxi_types_pkg::alu_op_e), $clog2(RVXI_ALU_OP_NUM));
    end
  
  	// logique de calcul
  
    logic [XLEN-1:0] add_res;
    logic [XLEN-1:0] sub_res;
    logic [XLEN-1:0] and_res;
    logic [XLEN-1:0] or_res;
    logic [XLEN-1:0] xor_res;
    logic [XLEN-1:0] sll_res;
    logic [XLEN-1:0] srl_res;
    logic [XLEN-1:0] sra_res;
    logic [XLEN-1:0] slt_res;
    logic [XLEN-1:0] sltu_res;
    logic [XLEN-1:0] passb_res;

    // c'est un peu du cheat, mais pour l'instant on fait ça comme ça

    assign add_res   = operand_a_i + operand_b_i;
    assign sub_res   = operand_a_i - operand_b_i;

    assign and_res   = operand_a_i & operand_b_i;
    assign or_res    = operand_a_i | operand_b_i;
    assign xor_res   = operand_a_i ^ operand_b_i;

    assign sll_res   = operand_a_i << operand_b_i[$clog2(XLEN)-1:0];
    assign srl_res   = operand_a_i >> operand_b_i[$clog2(XLEN)-1:0];
    assign sra_res   = $signed(operand_a_i) >>> operand_b_i[$clog2(XLEN)-1:0];;

    assign slt_res   = $signed(operand_a_i) < $signed(operand_b_i);
    assign sltu_res  = operand_a_i < operand_b_i;

    assign passb_res = operand_b_i;

    // logique de selection avec le mux

    logic [XLEN-1:0] alu_mux_bus [RVXI_ALU_OP_NUM]; 

    assign alu_mux_bus = '{
    	add_res,
        sub_res,
        and_res,
        or_res,
        xor_res,
        sll_res,
        srl_res,
        sra_res,
        slt_res,
        sltu_res,
        passb_res
    };

    mux_nto1 #(
        .NB_IN(RVXI_ALU_OP_NUM),
     	.DATA_WIDTH(XLEN)
    ) u_alu_res_mux (
        .sel_i(op_i),
        .data_i(alu_mux_bus),
        .data_o(result_o)
    );
      
endmodule
    

    
    
    

module rvxi_ex_stage #(
	parameter int unsigned XLEN 
) (
    input  rvxi_types_pkg::id_ex_t id_ex_i,
	output rvxi_types_pkg::ex_mem_t ex_mem_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end

 
  
    assign ex_mem_o.valid 	  = id_ex_i.valid;
    assign ex_mem_o.exception = id_ex_i.exception;

    assign ex_mem_o.pc 	  	  = id_ex_i.pc;
  	assign ex_mem_o.instr 	  = id_ex_i.instr;
  
  	assign ex_mem_o.rd 	      = id_ex_i.rd;
  
  
    rvxi_alu #(
      .XLEN(XLEN) // le mettre configurable
    ) u_pc_plus4_alu (
      .op_i(rvxi_types_pkg::ALU_ADD),
      .operand_a_i(id_ex_i.pc),
      .operand_b_i(4),
      .result_o(ex_mem_o.pc_plus4)
    );


    // rd et store data, ce deuxieme necessitera probablement un switch pour check si c'est un instruction STORE	

    assign ex_mem_o.mem_op 	   = id_ex_i.mem_op;
    assign ex_mem_o.mem_funct3 = id_ex_i.mem_funct3;

    assign ex_mem_o.reg_write = id_ex_i.reg_write;
    assign ex_mem_o.wb_sel    = id_ex_i.wb_sel;


    // sélection de l'opérande a 

  	logic [XLEN-1:0] alu_operand_a;

  	logic [XLEN-1:0] a_sel_mux_bus [2];
    assign a_sel_mux_bus = '{id_ex_i.rs1_data, id_ex_i.pc};

    mux_nto1 #(
      .NB_IN(2),
      .DATA_WIDTH(XLEN)
    ) u_a_mux (
      .sel_i(id_ex_i.alu_a_sel),
      .data_i(a_sel_mux_bus),
      .data_o(alu_operand_a)
    );


    // selection de l'operande b


  	logic [XLEN-1:0] alu_operand_b;

    logic [XLEN-1:0] b_sel_mux_bus [2];
    assign b_sel_mux_bus = '{id_ex_i.rs2_data, id_ex_i.imm};

    mux_nto1 #(
      .NB_IN(2),
      .DATA_WIDTH(XLEN)
    ) u_b_mux (
      .sel_i(id_ex_i.alu_b_sel),
      .data_i(b_sel_mux_bus),
      .data_o(alu_operand_b)
    );

  // le forwarding se passe ici (NON FINALEMENT, DANS LE PIPELINE!)


    // Hazard Detection Unit DANS LE ID
    // Forwarding Unit DANS LE EX ICI

    // regarde, moi, je v ais l'implémenter comme je veux:
    // on a le registre interetage lors du front. il stocke 
  
  
  
  	// POUR LE TRANSFERT DES DATA DU STORE INSTR
  

  	logic st_data_mux_sel;
    assign st_data_mux_sel = id_ex_i.mem_op == rvxi_types_pkg::MEM_STORE;

  	logic [XLEN-1:0] st_data_mux_bus [2];
    assign st_data_mux_bus = '{
    	'0, 			 // [0]
      	id_ex_i.rs2_data // [1]
    };
  
    mux_nto1 #(
    	.NB_IN($size(st_data_mux_bus)),
      	.DATA_WIDTH(XLEN)
    ) u_st_sel_mux (
      	.sel_i(st_data_mux_sel),
      	.data_i(st_data_mux_bus),
      	.data_o(ex_mem_o.store_data)
    );

  	
  	
  	
  
  
  



	// ICI I GUESS QU'IL FAUDRAIT UTILISER UN ADDER, UN MODULE MINIMAL PERMETTANT D'EFFECTUER ADDITION
    rvxi_alu #(
      .XLEN(XLEN) // le mettre configurable
    ) u_op_alu (
      .op_i(id_ex_i.alu_op),
      .operand_a_i(alu_operand_a),
      .operand_b_i(alu_operand_b),
      .result_o(ex_mem_o.alu_result)
    );
  
  
  
  
  // maintenant on peux utiliser alu_operand_a et alu_operand_b avec le alu_op dans ALU, vers alu_result
  // ON SE SERT DE alu_op_e COMME D'UN SEL POUR LE MUX, CHAQUE ENUM VALUE EST UNE VALEUR DIFFÉRENTE SUR LES 3 BITS
  
  
  // section assignation
  
  
  
  
  
  
  // on met rs2 dans store_data pour les instructions store
  
  
  
  
    // emsuite precalculer les op (mettre dans un module alu i guess)
      
endmodule
    

    
    
    
    

module rvxi_mem_stage #(
	parameter int unsigned XLEN  
) (
    input  rvxi_types_pkg::ex_mem_t    ex_mem_i,
  	output rvxi_types_pkg::dmem_ctrl_t dmem_ctrl_o,
  	output rvxi_types_pkg::mem_wb_t    mem_wb_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
    assign mem_wb_o.valid = ex_mem_i.valid;

    assign mem_wb_o.pc = ex_mem_i.pc;
    assign mem_wb_o.instr = ex_mem_i.instr;
  
  	assign mem_wb_o.rd = ex_mem_i.rd;
  	assign mem_wb_o.reg_write = ex_mem_i.reg_write;
  

  
  
   	localparam int unsigned NUM_BYTE_LANES = XLEN / 8;
  
    localparam int unsigned BYTE_OFFSET_WIDTH = $clog2(XLEN / 8);
    localparam int unsigned ACCESS_SIZE_WIDTH = BYTE_OFFSET_WIDTH + 1;
  	
  
    logic [ACCESS_SIZE_WIDTH-1:0] access_size;
  	assign access_size = ACCESS_SIZE_WIDTH'(1) << ex_mem_i.mem_funct3[1:0];
  
  
  	logic [NUM_BYTE_LANES-1:0] byte_mask;
  	assign byte_mask = (1 << access_size) - 1; // low bit mask generation, 0100 vers 0011 par exemple
  
  
  	logic [BYTE_OFFSET_WIDTH-1:0] lane_offset;
  	assign lane_offset = ex_mem_i.alu_result[BYTE_OFFSET_WIDTH-1:0];
      
      
  
    
  	logic addr_aligned;
  	assign addr_aligned = (lane_offset % access_size) == 0;
  
      
    logic [NUM_BYTE_LANES-1:0] dmem_store_wstrb;
  	assign dmem_store_wstrb =  byte_mask << lane_offset;
 
  
  	logic [NUM_BYTE_LANES-1:0] dmem_wstrb_mux_bus [3];
  
    assign dmem_wstrb_mux_bus = '{
        '0,               // NONE
        '0,               // LOAD
        dmem_store_wstrb  // STORE
    };
  
  
  	logic [NUM_BYTE_LANES-1:0] dmem_wstrb;
  
    mux_nto1 #(
      	.NB_IN($size(dmem_wstrb_mux_bus)),
     	.DATA_WIDTH(NUM_BYTE_LANES)
    ) u_dmem_wstrb_mux (
      	.sel_i(ex_mem_i.mem_op),
        .data_i(dmem_wstrb_mux_bus),
      	.data_o(dmem_wstrb)
    );
  
  	assign dmem_ctrl_o.wstrb = dmem_wstrb
      						 & {NUM_BYTE_LANES{ex_mem_i.valid}}
      						 & {NUM_BYTE_LANES{addr_aligned}}
      						 & {NUM_BYTE_LANES{~ex_mem_i.exception.valid}};


  
  
  	rvxi_types_pkg::exception_info_t st_addr_misalign_exc; 
  	rvxi_types_pkg::exception_info_t ld_addr_misalign_exc;
  
  	assign st_addr_misalign_exc = '{
        valid : '1,
        cause : rvxi_types_pkg::EXC_STORE_ADDR_MISALIGNED,
      	tval  : ex_mem_i.alu_result
    };
  
    assign ld_addr_misalign_exc = '{
        valid : '1,
        cause : rvxi_types_pkg::EXC_LOAD_ADDR_MISALIGNED,
      	tval  : ex_mem_i.alu_result
    };
  
  	
  	logic [$bits(rvxi_types_pkg::exception_info_t)-1:0] addr_align_exc_mux_bus [3];
  
    assign addr_align_exc_mux_bus = '{
        ex_mem_i.exception,   // NONE
        ld_addr_misalign_exc, // LOAD
        st_addr_misalign_exc  // STORE
    };
    
  
  	logic [$bits(ex_mem_i.mem_op)-1:0] align_exc_mux_sel;
  	assign align_exc_mux_sel = ex_mem_i.mem_op
    					     & {$bits(rvxi_types_pkg::mem_op_e){~addr_aligned}}
   						     & {$bits(rvxi_types_pkg::mem_op_e){~ex_mem_i.exception.valid}};
  
    mux_nto1 #(
      	.NB_IN($size(addr_align_exc_mux_bus)),
      	.DATA_WIDTH($bits(rvxi_types_pkg::exception_info_t))
    ) u_addr_align_exc_mux (
        .sel_i(align_exc_mux_sel),
        .data_i(addr_align_exc_mux_bus),
      	.data_o(mem_wb_o.exception)
    );
  	
  
  
  
    assign dmem_ctrl_o.addr = ex_mem_i.alu_result;
  	assign dmem_ctrl_o.wdata = ex_mem_i.store_data << (lane_offset * 8);
      
endmodule
    
    
    
    
    
module rvxi_load_formatter #(
    parameter int unsigned XLEN
) (
    input  logic [XLEN-1:0] addr_i,
    input  logic [XLEN-1:0] rdata_i,
    input  logic [2:0]      funct3_i,

    output logic [XLEN-1:0] load_data_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end

    localparam int unsigned NUM_BYTE_LANES = XLEN / 8;
    localparam int unsigned BYTE_OFFSET_WIDTH = $clog2(NUM_BYTE_LANES);
    localparam int unsigned ACCESS_SIZE_WIDTH = BYTE_OFFSET_WIDTH + 1;


    logic [BYTE_OFFSET_WIDTH-1:0] lane_offset;
    assign lane_offset = addr_i[BYTE_OFFSET_WIDTH-1:0];


    logic [ACCESS_SIZE_WIDTH-1:0] access_size;
    assign access_size = ACCESS_SIZE_WIDTH'(1) << funct3_i[1:0];


    logic unsigned_load;
    assign unsigned_load = funct3_i[2];
  
  	
  	logic [$clog2(XLEN)-1:0] shift;
  	assign shift = lane_offset * 8;
  
  	logic [XLEN-1:0] shifted_rdata;
  	assign shifted_rdata = rdata_i >> shift;
 
  
    logic [XLEN-1:0] data_mask;
  	assign data_mask = (XLEN'(1) << (access_size * 8)) - 1;
  
    logic [XLEN-1:0] extracted_data;
    assign extracted_data = shifted_rdata & data_mask;
  
  	logic sign_bit;
	assign sign_bit = extracted_data[(access_size * 8) - 1];
  
  
  	assign load_data_o = extracted_data | (~data_mask & {XLEN{sign_bit & ~unsigned_load}});

endmodule

    
    
    
    
    

    
module rvxi_wb_stage #(
	parameter int unsigned XLEN
) (
  	input  rvxi_types_pkg::mem_wb_t mem_wb_i,
  	output rvxi_types_pkg::wb_out_t wb_out_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  	assign wb_out_o.valid 	  = mem_wb_i.valid;
  	assign wb_out_o.exception = mem_wb_i.exception;
  
  	assign wb_out_o.data 	  = mem_wb_i.wb_data;
  	assign wb_out_o.rd	  	  = mem_wb_i.rd;
  
  	assign wb_out_o.wr_en 	  = mem_wb_i.valid
              	  		 	  && mem_wb_i.reg_write
              	 		 	  && (mem_wb_i.rd != '0);
      
endmodule
    
  
  
    
    
    
module rvxi_raw_detection_unit #(
	parameter int unsigned XLEN
) (
	input logic [$clog2(XLEN)-1:0] rs1_i,
	input logic [$clog2(XLEN)-1:0] rs2_i,
  
  	input logic 				   rs1_en_i,
  	input logic 				   rs2_en_i,
  
	input logic [$clog2(XLEN)-1:0] rd_i,
  	input logic        			   rd_we_i,
    
  	output logic 				   rs1_raw_hazard_o,
   	output logic 				   rs2_raw_hazard_o
);
	initial begin
    	assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end
  
  	logic rd_nonzero_we;
  	assign rd_nonzero_we = rd_we_i & (rd_i != 0);
  
  	assign rs1_raw_hazard_o = rd_nonzero_we & (rs1_en_i & (rs1_i == rd_i));
  	assign rs2_raw_hazard_o = rd_nonzero_we & (rs2_en_i & (rs2_i == rd_i));
                                        
endmodule
  
  
  
    // ON NE PEUX PAS MODIFIER LES DONNÉES EN ENTRÉES, IL FAUT MODIFIER CELLES EN output. 
	// une solution pourrait être d'envoyer les structures en input ET en output mais c'est moyen moyen
	
 	// LA SOLUTION: déja, on commence par séparer le rvxi_hazard_management_unit en modules individuels pour chacunes des situations
	// ensuite, on envoie UNIQUEMENT ce qui est nécessaire en entrée et on output uniquement ce qui change, ainsi, on connecte notre pipe_ctrl_i a ces entrées/sorties par exemple.
                                        
    /*
        1. Étage ID : Load-Use Hazard Detection (Détection de dépendance Load-Use / Interlock)
        2. Étage EX : Data Forwarding (Contournement de données) & Branch/Jump Resolution (Résolution de branchement / Control Hazard)
        3. Étages MEM et WB : Forwarding Source Tracking (Suivi des sources de contournement) & Exception/Trap Handling (Gestion des déroutements)
    */
                                        
                                        
                                        
                                        
                                        
module rvxi_interlock_management_unit #(
	parameter int unsigned XLEN
) ( 
    input rvxi_types_pkg::id_ex_t id_instr_i,
    input rvxi_types_pkg::id_ex_t ex_instr_i,
  
  	output pc_if_stall_o,
  	output if_id_stall_o,
  	output id_ex_flush_o

);
	initial begin
          assert (XLEN == 32 || XLEN == 64)
              else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
	end
  
  
  	logic id_rs1_raw, id_rs2_raw;
  	
  	rvxi_raw_detection_unit #(
    	.XLEN(XLEN)
    ) u_luh_detection_unit (
      	.rs1_i(id_instr_i.rs1),
      	.rs2_i(id_instr_i.rs2),

      	.rs1_en_i(id_instr_i.uses_rs1 & id_instr_i.valid),
      	.rs2_en_i(id_instr_i.uses_rs2 & id_instr_i.valid),

      	.rd_i(ex_instr_i.rd),
        .rd_we_i(ex_instr_i.reg_write & ex_instr_i.valid & (ex_instr_i.mem_op == rvxi_types_pkg::MEM_LOAD)),

        .rs1_raw_hazard_o(id_rs1_raw),
        .rs2_raw_hazard_o(id_rs2_raw)	
    );
  
  	assign pc_if_stall_o = id_rs1_raw | id_rs2_raw;
	assign if_id_stall_o = pc_if_stall_o;
  
  	assign id_ex_flush_o = pc_if_stall_o;
    
endmodule
                                        
       
                                        
        
/*

  • ex_rs1, ex_rs2 (5 bits chacun) : les registres sources de l'instruction en cours d'exécution (pour le forwarding).
  • ex_rd (5 bits) : le registre destination de l'instruction dans EX (pour vérifier un load-use avec ID).
  • ex_mem_read (1 bit) : indique si l'instruction dans EX est un LOAD (lw, lh, lb...).
  • ex_valid (1 bit) : confirme que l'instruction dans EX est valide.
  • ex_branch_taken / ex_jump (1 bit, ou un pc_sel_e calculé dans EX) : indique si l'instruction dans EX dévie le flux (BEQ pris, JAL, JALR).   
      
*/                                  
                                        
                                        
                                        
module rvxi_bypass_management_unit #( // forwarding
	parameter int unsigned XLEN
) ( 
  	input rvxi_types_pkg::id_ex_t  id_ex_i,
	input rvxi_types_pkg::ex_mem_t ex_mem_i,
  	input rvxi_types_pkg::mem_wb_t mem_wb_i,
  
  	output logic [XLEN-1:0] fwd_rs1_data_o,
  	output logic [XLEN-1:0] fwd_rs2_data_o
);
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
    end
  
  
  	logic ex_mem_rs1_raw, ex_mem_rs2_raw;
  	
  	rvxi_raw_detection_unit #(
    	.XLEN(XLEN)
    ) u_ex_mem_raw_unit (
        .rs1_i(id_ex_i.rs1),
        .rs2_i(id_ex_i.rs2),

      	.rs1_en_i(id_ex_i.uses_rs1 & id_ex_i.valid),
      	.rs2_en_i(id_ex_i.uses_rs2 & id_ex_i.valid),

      	.rd_i(ex_mem_i.rd),
        .rd_we_i(ex_mem_i.reg_write & ex_mem_i.valid),

        .rs1_raw_hazard_o(ex_mem_rs1_raw),
        .rs2_raw_hazard_o(ex_mem_rs2_raw)	
    );
  
  
	logic mem_wb_rs1_raw, mem_wb_rs2_raw;
  
    rvxi_raw_detection_unit #(
    	.XLEN(XLEN)
    ) u_mem_wb_raw_unit (
        .rs1_i(id_ex_i.rs1),
        .rs2_i(id_ex_i.rs2),

      	.rs1_en_i(id_ex_i.uses_rs1 & id_ex_i.valid),
      	.rs2_en_i(id_ex_i.uses_rs2 & id_ex_i.valid),

      	.rd_i(mem_wb_i.rd),
        .rd_we_i(mem_wb_i.reg_write & mem_wb_i.valid),

        .rs1_raw_hazard_o(mem_wb_rs1_raw),
        .rs2_raw_hazard_o(mem_wb_rs2_raw)	
    );
  
  
  	// éventuellement remplacer les unique case par des mux ou autre.
  // même chose pour les if dans la logique combinatoire (always_comb)
  
    always_comb begin
        fwd_rs1_data_o = id_ex_i.rs1_data;
    
      	if (mem_wb_rs1_raw) fwd_rs1_data_o = mem_wb_i.wb_data;
      
      	if (ex_mem_rs1_raw) begin 
        	unique case (ex_mem_i.wb_sel)
          		rvxi_types_pkg::WB_PC4: fwd_rs1_data_o = ex_mem_i.pc_plus4;
          		default: 				fwd_rs1_data_o = ex_mem_i.alu_result;
      		endcase
        end
    end
  
  
    always_comb begin
        fwd_rs2_data_o = id_ex_i.rs2_data;
    
      	if (mem_wb_rs2_raw) fwd_rs2_data_o = mem_wb_i.wb_data;      
   
      	if (ex_mem_rs2_raw) begin 
        	unique case (ex_mem_i.wb_sel)
            	rvxi_types_pkg::WB_PC4: fwd_rs2_data_o = ex_mem_i.pc_plus4;
                default: 				fwd_rs2_data_o = ex_mem_i.alu_result;
        	endcase
        end
    end
  	
  
  /*
  
  	unique case (ex_mem_i.wb_sel)
        WB_PC4:  ex_mem_fwd_data = ex_mem_i.pc_plus4;
        default: ex_mem_fwd_data = ex_mem_i.alu_result; // WB_ALU (et LUI/AUIPC)
    endcase
  
  */

  
  // mux3 avec sel de 2 bit, 00, 01, 11
  
  // EX/MEM (prioritaire) > MEM/WB (secondaire) > ID/EX (valeur normale du banc de registres)
  
  
  
  	// deux parties, une pour le forward id/mem et un pour le forward mem/wb
  
  	// u_mem_wb_raw_unit	
  
  
  
  /*
  	1. Détecteur 1 compare id_ex_i avec ex_mem_i (1 cycle d'écart).
	2. Détecteur 2 compare id_ex_i avec mem_wb_i (2 cycles d'écart)
  
  */
  
  
endmodule
                                        
               
                                        
                                        
             // localparam int unsigned RVXI_ALU_OP_NUM = 11;
                            
                                        
                                        
module rvxi_branch_management_unit #(
	parameter int unsigned XLEN
) ( 
    
  	input rvxi_types_pkg::id_ex_t id_ex_i,
  
    output logic taken_o,
    output logic misaligned_o,
    output logic [XLEN-1:0] target_o

);
  	initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  	// 3 modules, peut etre les séparer
  	// en faite, oui, les séparer, les sous modules prennent des parametres génériques, comme rs1_data,
    // et puis CE module est une facade qui permet de distribuer les taches depuis id_ex_i.
  
 
  
  	// Branch Condition Evaluation
  
  
  	logic beq_branch_en;
    logic bne_branch_en;
    logic blt_branch_en;
    logic bge_branch_en;
    logic bltu_branch_en;
    logic bgeu_branch_en;
    logic jal_branch_en;
    logic jalr_branch_en;
  

  	assign beq_branch_en  = id_ex_i.rs1_data == id_ex_i.rs2_data;
  	assign bne_branch_en  = id_ex_i.rs1_data != id_ex_i.rs2_data;;
  
  	assign blt_branch_en  = $signed(id_ex_i.rs1_data) < $signed(id_ex_i.rs2_data);
  	assign bge_branch_en  = $signed(id_ex_i.rs1_data) >= $signed(id_ex_i.rs2_data);
    assign bltu_branch_en = id_ex_i.rs1_data < id_ex_i.rs2_data;
    assign bgeu_branch_en = id_ex_i.rs1_data >= id_ex_i.rs2_data;
  
    assign jal_branch_en  = '1;
    assign jalr_branch_en = '1;
  
  
 
  	logic branch_en_mux_bus [9];

    assign branch_en_mux_bus = '{
        1'b0,           // BR_NONE [0]
        beq_branch_en,  // BR_EQ   [1]
        bne_branch_en,  // BR_NE   [2]
        blt_branch_en,  // BR_LT   [3]
        bge_branch_en,  // BR_GE   [4]
        bltu_branch_en, // BR_LTU  [5]
        bgeu_branch_en, // BR_GEU  [6]
        jal_branch_en,  // BR_JAL  [7]
        jalr_branch_en  // BR_JALR [8]
    };
  	

	mux_nto1 #(
        .NB_IN($size(branch_en_mux_bus)),
     	.DATA_WIDTH($bits(branch_en_mux_bus[0]))
    ) u_branch_en_mux (
      	.sel_i(id_ex_i.branch),
        .data_i(branch_en_mux_bus),
        .data_o(taken_o)
    );
  	
  
  
  	// Branch Target Generation
  
    logic [XLEN-1:0] pc_rel_target;
    logic [XLEN-1:0] reg_rel_target;

    assign pc_rel_target = id_ex_i.pc + id_ex_i.imm;
    assign reg_rel_target = (id_ex_i.rs1_data + id_ex_i.imm) & ~1;
  
  
  	logic [XLEN-1:0] branch_target_mux_bus [2];

    assign branch_target_mux_bus = '{
        pc_rel_target,
        reg_rel_target
    };
  
    logic branch_target_sel;
  	assign branch_target_sel = id_ex_i.branch == rvxi_types_pkg::BR_JALR;
  
 
  	mux_nto1 #(
        .NB_IN($size(branch_target_mux_bus)),
     	.DATA_WIDTH($bits(branch_target_mux_bus[0]))
    ) u_branch_target_mux (
      	.sel_i(branch_target_sel),
        .data_i(branch_target_mux_bus),
        .data_o(target_o)
    );
  
  	

  	// Target Alignment Validation
  
  	assign misaligned_o = target_o[1:0] != 2'b00;
  
  
endmodule                                     

                                        
                                        
                                             
 // faire un module similaure POUR LE STALL, oui, la logique fonctionne déja mais ici,
 // on va néttoyer les choses, on fait un module qui output un signal de controle pour chacun des enable 
 // des registres. il recoit les signaux genre stall_if_ex, stall_all, etc... et produit les signaux en sortie,
 // par exepmle, au lieu de faire un OR dans les .en_i pour le _all, le unit recoir le all et met tous les signaux output a ON 
                                        
                                        
                                 
                                        
module rvxi_pipeline_stall_unit (
    input rvxi_types_pkg::pipe_stall_ctrl_t pipe_stall_ctrl_i,

    output logic pc_if_en_o,
    output logic if_id_en_o,
    output logic id_ex_en_o,
    output logic ex_mem_en_o,
    output logic mem_wb_en_o
);

    assign pc_if_en_o  = !(pipe_stall_ctrl_i.stall_all | pipe_stall_ctrl_i.pc_if_stall);
    assign if_id_en_o  = !(pipe_stall_ctrl_i.stall_all | pipe_stall_ctrl_i.if_id_stall);
    assign id_ex_en_o  = !(pipe_stall_ctrl_i.stall_all | pipe_stall_ctrl_i.id_ex_stall);
    assign ex_mem_en_o = !(pipe_stall_ctrl_i.stall_all | pipe_stall_ctrl_i.ex_mem_stall);
    assign mem_wb_en_o = !(pipe_stall_ctrl_i.stall_all | pipe_stall_ctrl_i.mem_wb_stall);

endmodule
         
                                        
                                        
                                        
                                        
module rvxi_pipeline_flush_unit (
    input rvxi_types_pkg::pipe_flush_ctrl_t pipe_flush_ctrl_i,

    input logic if_id_valid_i,
    input logic id_ex_valid_i,
    input logic ex_mem_valid_i,
    input logic mem_wb_valid_i,

    output rvxi_types_pkg::pipe_instr_valid_t pipe_instr_valid_o
);

    assign pipe_instr_valid_o.if_id_valid = if_id_valid_i &
        !(pipe_flush_ctrl_i.flush_all |
          pipe_flush_ctrl_i.flush_frontend |
          pipe_flush_ctrl_i.if_id_flush);

    assign pipe_instr_valid_o.id_ex_valid = id_ex_valid_i &
        !(pipe_flush_ctrl_i.flush_all |
          pipe_flush_ctrl_i.flush_frontend |
          pipe_flush_ctrl_i.id_ex_flush);

    assign pipe_instr_valid_o.ex_mem_valid = ex_mem_valid_i &
        !(pipe_flush_ctrl_i.flush_all |
          pipe_flush_ctrl_i.ex_mem_flush);

    assign pipe_instr_valid_o.mem_wb_valid = mem_wb_valid_i &
        !(pipe_flush_ctrl_i.flush_all |
          pipe_flush_ctrl_i.mem_wb_flush);

endmodule
                      
                                        
                                        
                                        
                                        
                 
                                        
                                        
                                        
                                        
                                        
                                        
module rvxi_exception_dispatch_unit #(
	parameter int unsigned XLEN // pas certain que ça sert mais bon...                                        	
) (
    input  logic                 				 dispatch_en_i,
  	input  rvxi_types_pkg::exception_info_t 	 exception_info_i,
  
	output rvxi_types_pkg::exception_directive_t exception_directive_o
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
 	assign exception_directive_o.source_valid = dispatch_en_i;

    
  	localparam int unsigned NB_IN 	  = 2 ** $bits(rvxi_types_pkg::exception_code_e);
  	localparam int unsigned RES_WIDTH = $bits(rvxi_types_pkg::exception_resolution_e);
  
  	logic [$clog2(NB_IN)-1:0] dispatch_sel;
	assign dispatch_sel = exception_info_i.cause;
  
  
  	logic [RES_WIDTH-1:0] dispatch_mux_bus [NB_IN-1:0];

    assign dispatch_mux_bus = '{
        rvxi_types_pkg::EXC_RES_HALT, //  0 - EXC_INSTR_ADDR_MISALIGNED
        rvxi_types_pkg::EXC_RES_HALT, //  1 - EXC_INSTR_ACCESS_FAULT
        rvxi_types_pkg::EXC_RES_HALT, //  2 - EXC_ILLEGAL_INSTR
        rvxi_types_pkg::EXC_RES_HALT, //  3 - EXC_BREAKPOINT
        rvxi_types_pkg::EXC_RES_HALT, //  4 - EXC_LOAD_ADDR_MISALIGNED
        rvxi_types_pkg::EXC_RES_HALT, //  5 - EXC_LOAD_ACCESS_FAULT
        rvxi_types_pkg::EXC_RES_HALT, //  6 - EXC_STORE_ADDR_MISALIGNED
        rvxi_types_pkg::EXC_RES_HALT, //  7 - EXC_STORE_ACCESS_FAULT
        rvxi_types_pkg::EXC_RES_HALT, //  8 - EXC_ECALL_U_MODE
        rvxi_types_pkg::EXC_RES_HALT, //  9 - EXC_ECALL_S_MODE
        rvxi_types_pkg::EXC_RES_NONE, // 10 - Reserved
        rvxi_types_pkg::EXC_RES_HALT, // 11 - EXC_ECALL_M_MODE
        rvxi_types_pkg::EXC_RES_HALT, // 12 - EXC_INSTR_PAGE_FAULT
        rvxi_types_pkg::EXC_RES_HALT, // 13 - EXC_LOAD_PAGE_FAULT
        rvxi_types_pkg::EXC_RES_NONE, // 14 - Reserved
        rvxi_types_pkg::EXC_RES_HALT, // 15 - EXC_STORE_PAGE_FAULT
        rvxi_types_pkg::EXC_RES_NONE, // 16 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 17 - Reserved
        rvxi_types_pkg::EXC_RES_HALT, // 18 - EXC_SOFTWARE_CHECK
        rvxi_types_pkg::EXC_RES_HALT, // 19 - EXC_HARDWARE_ERROR
        rvxi_types_pkg::EXC_RES_NONE, // 20 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 21 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 22 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 23 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 24 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 25 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 26 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 27 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 28 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 29 - Reserved
        rvxi_types_pkg::EXC_RES_NONE, // 30 - Reserved
        rvxi_types_pkg::EXC_RES_NONE  // 31 - Reserved
    };
  
  	mux_nto1 #(
        .NB_IN(NB_IN),
     	.DATA_WIDTH(RES_WIDTH)
    ) u_exc_dispatch_mux (
      	.sel_i(dispatch_sel),
        .data_i(dispatch_mux_bus),
      	.data_o(exception_directive_o.resolution)
    );
                                        
endmodule
                                   
                                        

                                        
                                        
                                        
module rvxi_exception_resolution_unit #(
	parameter int unsigned XLEN                                         	
) (
  	input  rvxi_types_pkg::exception_info_t 	 exception_info_i,
  	input  rvxi_types_pkg::exception_directive_t exception_directive_i,
  
  	input  rvxi_types_pkg::pipe_flush_ctrl_t pipe_flush_ctrl_i,
  	input  rvxi_types_pkg::pipe_stall_ctrl_t pipe_stall_ctrl_i,

  	output rvxi_types_pkg::pipe_flush_ctrl_t pipe_flush_ctrl_o, // on sort avec les valeurs modifiée
  	output rvxi_types_pkg::pipe_stall_ctrl_t pipe_stall_ctrl_o  // same thing, on assigne pipe_stall_ctrl_c1 ET NON C0
);
  
    initial begin
   		assert (XLEN == 32 || XLEN == 64)
        	else $fatal(1, "Unsupported XLEN: got %0d, expected 32 or 64", XLEN);
   	end
  
  
  	// EXC_RES_HALT resolution
  
  	rvxi_types_pkg::pipe_flush_ctrl_t halt_flush_ctrl;
  	rvxi_types_pkg::pipe_stall_ctrl_t halt_stall_ctrl;
  	
    always_comb begin
      	halt_flush_ctrl = pipe_flush_ctrl_i;
        halt_stall_ctrl = pipe_stall_ctrl_i;

      	halt_flush_ctrl.flush_all = 1'b1;
      	halt_stall_ctrl.stall_all = 1'b1;
    end
  
  
  	// EXC_RES_TRAP resolution (unimplemented)

    rvxi_types_pkg::pipe_flush_ctrl_t trap_flush_ctrl;
    rvxi_types_pkg::pipe_stall_ctrl_t trap_stall_ctrl;

    assign trap_flush_ctrl = halt_flush_ctrl;
    assign trap_stall_ctrl = halt_stall_ctrl;


    // EXC_RES_RETRY resolution (unimplemented)

    rvxi_types_pkg::pipe_flush_ctrl_t retry_flush_ctrl;
    rvxi_types_pkg::pipe_stall_ctrl_t retry_stall_ctrl;

    assign retry_flush_ctrl = halt_flush_ctrl;
    assign retry_stall_ctrl = halt_stall_ctrl;
  
  
  	// l'utilisation de mux aurait été préférable pour l'homogénité
  	// système. Le problème c'est que ce n'est vraiment pas extensible. (traduire en anglais et laisser dans le code)
  
    always_comb begin
        pipe_flush_ctrl_o = pipe_flush_ctrl_i;
        pipe_stall_ctrl_o = pipe_stall_ctrl_i;

        if (exception_directive_i.source_valid && exception_info_i.valid) begin

            case (exception_directive_i.resolution)

                rvxi_types_pkg::EXC_RES_HALT: begin
                    pipe_flush_ctrl_o = halt_flush_ctrl;
                    pipe_stall_ctrl_o = halt_stall_ctrl;
                end

                rvxi_types_pkg::EXC_RES_TRAP: begin
                    pipe_flush_ctrl_o = trap_flush_ctrl;
                    pipe_stall_ctrl_o = trap_stall_ctrl;
                end

                rvxi_types_pkg::EXC_RES_RETRY: begin
                    pipe_flush_ctrl_o = retry_flush_ctrl;
                    pipe_stall_ctrl_o = retry_stall_ctrl;
                end

                rvxi_types_pkg::EXC_RES_NONE: begin
                end

                default: begin
                    pipe_flush_ctrl_o = halt_flush_ctrl;
                    pipe_stall_ctrl_o = halt_stall_ctrl;
                end

            endcase
        end
    end
  
    // FLUSH EN PREMIER et ensuite STALL
    // + gestion de l'écriture, faut aller se documenter, IMPORTANT, IMPORTANT
  
  	// faudrait potentiellement aussi faire un state pour le cpu, et un interface de controle
  	// par exemple, le state du cpu devrais devenir HALTED après l'application du comportement
  
endmodule
                                       
  
                                        
                                        
                                        
// j'ai une idée pour XLEN, mettre une constante globale représentant le choix actuel
                                   
                                        
       
    
    
// type de mémoires dans le cpu:
//		- IMEM — Instruction Memory, dans IF, contient instructions en binaire
//		- DMEM — Data Memory, dans MEM, variables, tableaux, pile, structures, etc, pour LOAD et STORE
//		- Register File — Banque de registres

                                        
                                        

module rvxi_pipeline #(
    parameter int unsigned IMEM_DEPTH = rvxi_config_pkg::IMEM_DEPTH,
    parameter int unsigned DMEM_DEPTH = rvxi_config_pkg::DMEM_DEPTH,
    parameter logic [rvxi_config_pkg::XLEN-1:0] RESET_PC = rvxi_config_pkg::RESET_PC
) (
  	input logic clk_i,
   	input logic rst_n_i
);
  
    localparam int unsigned XLEN = rvxi_config_pkg::XLEN; // déja présent partout
    localparam int unsigned INSTR_WIDTH = rvxi_config_pkg::INSTR_WIDTH; // a adapter partout
    localparam int unsigned NUM_REGS = rvxi_config_pkg::NUM_REGS; // i guess aussi
    localparam int unsigned REG_ADDR_WIDTH = rvxi_config_pkg::REG_ADDR_WIDTH; // aussi
  
  
  	localparam int unsigned IMEM_DATA_WIDTH = 32;
    localparam int unsigned DMEM_DATA_WIDTH = XLEN;
  
  
  
  
  
  
  /**************************** PIPELINE SIGNALS ****************************/
  
    rvxi_types_pkg::pipe_reg_en_t 		pipe_reg_en;
  	rvxi_types_pkg::pipe_instr_valid_t  pipe_instr_valid;
  
  /********************************************/
  
  	rvxi_types_pkg::pipe_stall_ctrl_t  pipe_stall_ctrl_c0;
    rvxi_types_pkg::pipe_stall_ctrl_t  pipe_stall_ctrl_c1;
    rvxi_types_pkg::pipe_stall_ctrl_t  pipe_stall_ctrl_c2;
  
  	rvxi_types_pkg::pipe_flush_ctrl_t  pipe_flush_ctrl_c0;
  	rvxi_types_pkg::pipe_flush_ctrl_t  pipe_flush_ctrl_c1;
  
  /********************************************/
  
 	rvxi_types_pkg::dmem_ctrl_t  dmem_ctrl_c0;
  
  /********************************************/
 
  	rvxi_types_pkg::pc_in_t  pc_in_d;
    // rvxi_types_pkg::pc_in_t  pc_in_c0;
  	rvxi_types_pkg::pc_in_t  pc_in_q;
  
  /********************************************/
  
   	rvxi_types_pkg::pc_if_t  pc_if_d;
  	rvxi_types_pkg::pc_if_t  pc_if_c0;  
  	rvxi_types_pkg::pc_if_t  pc_if_q;
  
  /********************************************/
     
    rvxi_types_pkg::if_id_t  if_id_d0; // on dirait qu'il n'est pas utilisé, à inverstiguer 
  	rvxi_types_pkg::if_id_t  if_id_d;
  	rvxi_types_pkg::if_id_t  if_id_c0;
  	rvxi_types_pkg::if_id_t  if_id_q;
  
  /********************************************/
    
    rvxi_types_pkg::id_ex_t  id_ex_x;
    rvxi_types_pkg::id_ex_t  id_ex_d;
  
    rvxi_types_pkg::id_ex_t  id_ex_c0;
  	rvxi_types_pkg::id_ex_t  id_ex_c1;
  	rvxi_types_pkg::id_ex_t  id_ex_c2;
    rvxi_types_pkg::id_ex_t  id_ex_c3;
    //rvxi_types_pkg::id_ex_t  id_ex_c4;
  
    rvxi_types_pkg::id_ex_t  id_ex_q;
  
  /********************************************/
  
    rvxi_types_pkg::ex_mem_t  ex_mem_d;
  	rvxi_types_pkg::ex_mem_t  ex_mem_c0;
  	rvxi_types_pkg::ex_mem_t  ex_mem_q;
  
  /********************************************/
  
    rvxi_types_pkg::mem_wb_t  mem_wb_x;
    rvxi_types_pkg::mem_wb_t  mem_wb_d;
  	rvxi_types_pkg::mem_wb_t  mem_wb_c0;
  	rvxi_types_pkg::mem_wb_t  mem_wb_q;
  
  /********************************************/
  
  	rvxi_types_pkg::wb_out_t  wb_out_c0;
  
  /****************************** CPU STATE *********************************/

 
    rvxi_types_pkg::cpu_state_e cpu_state_q;

    always_ff @(posedge clk_i or negedge rst_n_i) begin
        if (!rst_n_i)
            cpu_state_q <= rvxi_types_pkg::CPU_RUNNING;
        else if (halt_req)
            cpu_state_q <= rvxi_types_pkg::CPU_HALTED;
    end

  
    logic halt_req;

    assign halt_req = resolution_directive.source_valid
                    & wb_out_c0.exception.valid
                    & (resolution_directive.resolution == rvxi_types_pkg::EXC_RES_HALT);

  
  /**************************** PIPELINE CONTROL ****************************/

  
    rvxi_pipeline_stall_unit u_pipeline_stall_unit (
        .pipe_stall_ctrl_i (pipe_stall_ctrl_c2),

        .pc_if_en_o        (pipe_reg_en.pc_if_en),
        .if_id_en_o        (pipe_reg_en.if_id_en),
        .id_ex_en_o        (pipe_reg_en.id_ex_en),
        .ex_mem_en_o       (pipe_reg_en.ex_mem_en),
        .mem_wb_en_o       (pipe_reg_en.mem_wb_en)
    );
  
  
  	rvxi_pipeline_flush_unit u_pipeline_flush_unit (
      	.pipe_flush_ctrl_i (pipe_flush_ctrl_c1),

        .if_id_valid_i     (if_id_d.valid),
        .id_ex_valid_i     (id_ex_d.valid),
        .ex_mem_valid_i    (ex_mem_d.valid),
        .mem_wb_valid_i    (mem_wb_d.valid),

        .pipe_instr_valid_o(pipe_instr_valid)
    );

  
  	/****************************** PC STAGE **********************************/


	always_comb begin
        pc_in_d.curr_pc   = pc_if_q.pc;
        pc_in_d.pc_sel    = rvxi_types_pkg::PC_NEXT;
        pc_in_d.target_pc = rvxi_config_pkg::RESET_PC;
    end
  
  
    rvxi_pc_stage #(
    	.XLEN(XLEN)
    ) u_pc_stage (
      	.pc_in_i(pc_in_q),
      	.pc_if_o(pc_if_d)
    );

  
  	/******************************** PC/IF ***********************************/

  
     always_comb begin
     	pc_if_c0 = pc_if_d; // sert a quoi dans le fond?
     end
  
  /*
     register #(
       	.WIDTH($bits(pc_if_d))
     ) u_pc_if_register (
     	.clk_i   (clk_i),
     	.rst_n_i (rst_n_i),
       	.en_i	 (pipe_reg_en.pc_if_en),
       	.data_i  (pc_if_c0),
       	.data_o  (pc_if_q)
     );
  */
  
  
      always_ff @(posedge clk_i or negedge rst_n_i) begin
          if (!rst_n_i) begin
              pc_if_q <= '{
                  valid:     1'b1,
                  pc:        rvxi_config_pkg::RESET_PC,
                  exception: '0
              };
          end
          else if (pipe_reg_en.pc_if_en) begin
              pc_if_q <= pc_if_d;
          end
      end


  
  
  	rvxi_if_stage #(
      	.XLEN(XLEN)
    ) u_if_stage (
      	.pc_if_i(pc_if_q),
    	.if_id_o(if_id_d)
	);

  
  
  	logic [IMEM_DATA_WIDTH-1:0] imem_instr;

    single_port_ram #(
      	.DATA_WIDTH(IMEM_DATA_WIDTH),
      	.DEPTH(IMEM_DEPTH)
    ) u_imem (
        .clk_i(clk_i),

        .rst_n_i(rst_n_i),
      	.en_i('1),
      
      	.addr_i(if_id_d.pc),
      	.wdata_i('0),
      	.wstrb_i('0),
      
      	.rdata_o(imem_instr)
    );
  
  
  	/******************************** IF/ID ***********************************/

  
    always_comb begin
        if_id_c0 = if_id_d;
        if_id_c0.valid = pipe_instr_valid.if_id_valid;
      
      	if_id_c0.instr = imem_instr; 
    end
  
  
    register #(
      	.WIDTH($bits(if_id_c0))
    ) u_if_id_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.if_id_en),
      	.data_i  (if_id_c0),
      	.data_o  (if_id_q)
    );
  
  
  	rv32i_id_stage u_id_stage (
      	.if_id_i (if_id_q),
      	.id_ex_o (id_ex_x)
	);
  
  
  	rvxi_types_pkg::opcode_e instr_opcode;
  	assign instr_opcode = rvxi_types_pkg::opcode_e'(id_ex_x.instr[6:0]);
  
    logic [2:0] imm_src;

    assign imm_src[2] = (instr_opcode[2] & instr_opcode[4])
                      | (instr_opcode[3] & instr_opcode[6]);

    assign imm_src[1] = instr_opcode[5] & ~instr_opcode[2] & ~instr_opcode[4];

    assign imm_src[0] = instr_opcode[6]
                      | (~instr_opcode[2] & ~instr_opcode[5])
                      | (~instr_opcode[4] & ~instr_opcode[5]);

  
  	logic [XLEN-1:0] generated_imm;
  
  	rvxi_imm_gen #(
      	.XLEN(XLEN)
    ) u_imm_gen (
        .inst_i(id_ex_x.instr),
        .imm_src_i(imm_src),
        .imm_o(generated_imm)
    );
 
  	
  	always_comb begin
      	id_ex_d = id_ex_x;
      	id_ex_d.imm = generated_imm;
    end
  
  
  
  	/******************************** ID/EX ***********************************/

  	
    always_comb begin
        id_ex_c0 = id_ex_d; // le probleme est ici, anciennement: id_ex_c0
        id_ex_c0.valid = pipe_instr_valid.id_ex_valid; // cause problème de sync valid? avec le id_ex_0?
    end
  
    
    register #(
      	.WIDTH($bits(id_ex_c1))
    ) u_id_ex_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.id_ex_en),
      	.data_i  (id_ex_c1),
      	.data_o  (id_ex_c2)
    );
  


  	// load-use hazard detection et management unit
    rvxi_interlock_management_unit #(
      	.XLEN(XLEN)
    ) u_interlock_mu (
      	.id_instr_i(id_ex_c0), // à voir, pas 100% certain
      	.ex_instr_i(id_ex_c2),
      	.pc_if_stall_o(pipe_stall_ctrl_c0.pc_if_stall),
      	.if_id_stall_o(pipe_stall_ctrl_c0.if_id_stall),
      	.id_ex_flush_o(pipe_flush_ctrl_c0.id_ex_flush)
    );
  
  
  
    // forwarding logic
  	logic [XLEN-1:0] rs1_fwd;
  	logic [XLEN-1:0] rs2_fwd;
  
    rvxi_bypass_management_unit #(
      	.XLEN(XLEN)
    ) u_bypass_mu (
      	.id_ex_i(id_ex_c2),
     	.ex_mem_i(ex_mem_q),
      	.mem_wb_i(mem_wb_q),
        .fwd_rs1_data_o(rs1_fwd),
        .fwd_rs2_data_o(rs2_fwd)
    );
  
  
    always_comb begin
    	id_ex_c3 = id_ex_c2;

        id_ex_c3.rs1_data = rs1_fwd;
        id_ex_c3.rs2_data = rs2_fwd;
 	end
  
  
  	// branch logic
  	logic br_taken, br_misaligned;
  	logic [XLEN-1:0] br_target;
  
    rvxi_branch_management_unit #(
      	.XLEN(XLEN)
    ) u_branch_mu (
      	.id_ex_i(id_ex_c3),
        .taken_o(br_taken),
        .misaligned_o(br_misaligned),
        .target_o(br_target)
    );
  
  
    always_comb begin
      	id_ex_q = id_ex_c3;
        pc_in_q = pc_in_d;

        if (br_taken) begin
            if (br_misaligned) begin
              	if (id_ex_q.valid && !id_ex_q.exception.valid) begin
                  	id_ex_q.exception.valid = '1;
                  	id_ex_q.exception.cause = rvxi_types_pkg::EXC_INSTR_ADDR_MISALIGNED;
              		id_ex_q.exception.tval  = br_target;
              	end
            end
            else begin
                pc_in_q.pc_sel    = rvxi_types_pkg::PC_TARGET;
                pc_in_q.target_pc = br_target;
            end
        end
    end
  
  
    rvxi_ex_stage #(
      	.XLEN(XLEN)
    ) u_ex_stage (
      	.id_ex_i  (id_ex_q),
      	.ex_mem_o (ex_mem_d)
	);

  
	/******************************** EX/MEM **********************************/

  
    always_comb begin
        ex_mem_c0 = ex_mem_d;
        ex_mem_c0.valid = pipe_instr_valid.ex_mem_valid;
    end
  
  
    register #(
      	.WIDTH($bits(ex_mem_c0))
    ) u_ex_mem_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.ex_mem_en),
      	.data_i  (ex_mem_c0),
      	.data_o  (ex_mem_q)
    );


  
    rvxi_mem_stage #( 
      	.XLEN(XLEN)
    ) u_mem_stage (
      	.ex_mem_i    (ex_mem_q),
      	.dmem_ctrl_o (dmem_ctrl_c0),
      	.mem_wb_o 	 (mem_wb_x)
    );
  
  
  
  	logic [XLEN-1:0] dmem_rdata;
  
    single_port_ram #(
        .DATA_WIDTH(DMEM_DATA_WIDTH),
    	.DEPTH(DMEM_DEPTH)
    ) u_dmem (
        .clk_i	 (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (~(halt_req | (cpu_state_q == rvxi_types_pkg::CPU_HALTED))),

      	.addr_i  (dmem_ctrl_c0.addr),
      	.wdata_i (dmem_ctrl_c0.wdata),
      	.wstrb_i (dmem_ctrl_c0.wstrb),

        .rdata_o (dmem_rdata)
    );
  
  
  
  	logic [XLEN-1:0] dmem_fmt_rdata;
  
  	rvxi_load_formatter #( 
      	.XLEN(XLEN)
    ) u_load_formatter_stage (
        .addr_i(dmem_ctrl_c0.addr),
        .rdata_i(dmem_rdata),
        .funct3_i(ex_mem_q.mem_funct3),
      	.load_data_o(dmem_fmt_rdata)
    );
  
  
    
  	logic [XLEN-1:0] wb_none_data;
  	assign wb_none_data = '0;
  
    
  	logic [XLEN-1:0] wb_data_mux_bus [4];

    assign wb_data_mux_bus = '{
        wb_none_data,        // WB_NONE
        ex_mem_q.alu_result, // WB_ALU
        dmem_fmt_rdata, 	 // WB_MEM
      	ex_mem_q.pc_plus4    // WB_PC4
    };
  
  
  	logic [XLEN-1:0] wb_data_mux_out;
  
   	mux_nto1 #(
      	.NB_IN($size(wb_data_mux_bus)),
      	.DATA_WIDTH(XLEN)
    ) u_wb_data_dispatch_mux (
      	.sel_i(ex_mem_q.wb_sel),
        .data_i(wb_data_mux_bus),
      	.data_o(wb_data_mux_out)
    );
  
 
	always_comb begin
    	mem_wb_d = mem_wb_x;
		mem_wb_d.wb_data = wb_data_mux_out; 
    end

  
	/******************************** MEM/WB *********************************/  

  
    always_comb begin
        mem_wb_c0 = mem_wb_d;
        mem_wb_c0.valid = pipe_instr_valid.mem_wb_valid;
    end
  

    register #(
      	.WIDTH($bits(mem_wb_c0))
    ) u_mem_wb_register (
        .clk_i   (clk_i),
        .rst_n_i (rst_n_i),
      	.en_i	 (pipe_reg_en.mem_wb_en),
      	.data_i  (mem_wb_c0),
      	.data_o  (mem_wb_q)
    );


  	rvxi_wb_stage #(
      	.XLEN(XLEN)
    ) u_wb_stage (
      	.mem_wb_i (mem_wb_q),
      	.wb_out_o (wb_out_c0)
    );
  
  
   /************************** EXCEPTION MANAGEMENT **************************/

  
  	rvxi_types_pkg::exception_directive_t resolution_directive;
  
  
  	rvxi_exception_dispatch_unit #(
    	.XLEN(XLEN)
    ) u_exception_du (
      	.dispatch_en_i		   (wb_out_c0.valid),
      	.exception_info_i	   (wb_out_c0.exception),
      
      	.exception_directive_o (resolution_directive)
    );
  
  
  	rvxi_exception_resolution_unit #(
    	.XLEN(XLEN)
    ) u_exception_ru (
        .exception_info_i	   (wb_out_c0.exception),
        .exception_directive_i (resolution_directive),

        .pipe_flush_ctrl_i 	   (pipe_flush_ctrl_c0),
        .pipe_stall_ctrl_i     (pipe_stall_ctrl_c0),

        .pipe_flush_ctrl_o 	   (pipe_flush_ctrl_c1),
        .pipe_stall_ctrl_o 	   (pipe_stall_ctrl_c1)
    );
  
  
    always_comb begin
      	pipe_stall_ctrl_c2 = pipe_stall_ctrl_c1;
      	pipe_stall_ctrl_c2.stall_all = pipe_stall_ctrl_c1.stall_all
                                  	 | (cpu_state_q == rvxi_types_pkg::CPU_HALTED);
    end


  	/**************************** REGISTER FILE *******************************/

  
  	logic [XLEN-1:0] regf_wr_en;
  
    binary_to_onehot #(
      	.NB_OUTPUTS(XLEN),
      	.INPUT_WIDTH($clog2(XLEN))
    ) u_rd_decoder (
      	.binary_i(wb_out_c0.rd),
      	.onehot_o(regf_wr_en)
    );
  
  
  	logic [NUM_REGS-1:0][XLEN-1:0] regf_rd_data;

    rvxi_register_file #(
      	.XLEN(XLEN)
    ) u_register_file (
        .clk_i    (clk_i),
      	.en_i     (wb_out_c0.wr_en & ~(halt_req | (cpu_state_q == rvxi_types_pkg::CPU_HALTED))),
      	.rst_n_i  ({NUM_REGS{rst_n_i}}),
      	.wr_en_i  (regf_wr_en & {NUM_REGS{wb_out_c0.wr_en}}),
      	.wr_data_i({NUM_REGS{wb_out_c0.data}}),
        .rd_data_o(regf_rd_data)
    );
  

    always_comb begin
        id_ex_c1 = id_ex_c0;

        id_ex_c1.rs1_data = id_ex_c1.uses_rs1
      					  ? regf_rd_data[id_ex_c1.rs1] : '0;

        id_ex_c1.rs1_data = id_ex_c1.uses_rs2
      					  ? regf_rd_data[id_ex_c1.rs2] : '0;
    end
  

endmodule
    
    
    
/***************************************************************************************************/
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
  
