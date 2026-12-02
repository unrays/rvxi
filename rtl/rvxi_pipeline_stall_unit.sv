// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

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