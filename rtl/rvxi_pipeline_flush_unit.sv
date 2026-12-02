// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file         
                       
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