// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

module binary_to_onehot #(
    parameter int NB_OUTPUTS,
  	parameter int INPUT_WIDTH = $clog2(NB_OUTPUTS)
) (
    input  logic [INPUT_WIDTH-1:0] binary_i,
    output logic [NB_OUTPUTS-1:0]  onehot_o
);
  
    assign onehot_o = {{(NB_OUTPUTS-1){1'b0}}, 1'b1} << binary_i;

endmodule