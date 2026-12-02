// Copyright (c) November 2026 Félix-Olivier Dumas. All rights reserved.
// Licensed under the terms described in the LICENSE file

`default_nettype none

package rvxi_config_pkg;

	parameter int unsigned XLEN = 32;
	parameter int unsigned INSTR_WIDTH = 32;

	parameter int unsigned NUM_REGS = 32;
	parameter int unsigned REG_ADDR_WIDTH = $clog2(NUM_REGS);

	parameter int unsigned IMEM_DEPTH = 1024;
	parameter int unsigned DMEM_DEPTH = 1024;

	parameter logic [XLEN-1:0] RESET_PC = '0;

endpackage