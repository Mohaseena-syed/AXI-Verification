class mstr_agt_top extends uvm_env;
	`uvm_component_utils(mstr_agt_top)

	mstr_agent agth;

extern function new(string name="mstr_agt_top",uvm_component parent);
extern function void build_phase(uvm_phase phase);
//extern function void connect_phase(uvm_phase phase);
endclass

	function mstr_agt_top::new (string name="mstr_agt_top",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void mstr_agt_top::build_phase(uvm_phase phase);
		super.build_phase(phase);

		agth=mstr_agent::type_id::create("mstr_agent",this);
	endfunction

