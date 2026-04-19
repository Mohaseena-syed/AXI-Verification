class slv_config extends uvm_object;
	`uvm_object_utils(slv_config);



	virtual axi_if vif;

	uvm_active_passive_enum is_active=UVM_ACTIVE;

extern function new(string name="slv_config");
endclass



	function slv_config::new (string name="slv_config");
		super.new(name);
	endfunction
