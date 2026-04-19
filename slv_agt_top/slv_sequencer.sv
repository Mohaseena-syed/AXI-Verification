class slv_sequencer extends uvm_sequencer#(axi_xtn);
	`uvm_component_utils(slv_sequencer)


extern function new(string name="slv_sequencer",uvm_component parent);
endclass

	function slv_sequencer::new (string name="slv_sequencer",uvm_component parent);
		super.new(name,parent);
	endfunction

