// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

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