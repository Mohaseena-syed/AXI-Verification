class mstr_config extends uvm_object;
	`uvm_object_utils(mstr_config)



	virtual axi_if vif;

	uvm_active_passive_enum is_active=UVM_ACTIVE;

extern function new(string name="mstr_config");
endclass



	function mstr_config::new(string name="mstr_config");
		super.new(name);
	endfunction

