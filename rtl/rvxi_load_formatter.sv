// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file
    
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