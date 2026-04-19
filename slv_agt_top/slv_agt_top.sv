class slv_agt_top extends uvm_env;
	`uvm_component_utils(slv_agt_top)

	slv_agent agth;

extern function new(string name="slv_agt_top",uvm_component parent);
extern function void build_phase(uvm_phase phase);
//extern function void connect_phase(uvm_phase phase);
endclass

	function slv_agt_top::new (string name="slv_agt_top",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void slv_agt_top::build_phase(uvm_phase phase);
		super.build_phase(phase);

		agth=slv_agent::type_id::create("slv_agent",this);
	endfunction
