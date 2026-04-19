package pkg;



	import uvm_pkg::*;
	`include "uvm_macros.svh"


	`include "mstr_cfg.sv"
	`include "slv_cfg.sv"
	`include "env_config.sv"
	

	`include "mstr_xtn.sv"
	`include "mstr_driver.sv"
	`include "mstr_monitor.sv"
	`include "mstr_sequencer.sv"
	`include "mstr_agt.sv"
	`include "mstr_agt_top.sv"
	`include "mstr_seqs.sv"


	//`include "slv_xtn.sv"   we are using axi_xtn 
	`include "slv_driver.sv"
	`include "slv_monitor.sv"
	`include "slv_sequencer.sv"
	`include "slv_agt.sv"
	`include "slv_agt_top.sv"
	`include "slv_seqs.sv"

	`include "scoreboard.sv"
	`include "environment.sv"
	`include "test.sv"

	
endpackage
