class env_config extends uvm_object;
	`uvm_object_utils(env_config);

	bit has_sb=1;
	bit has_vseqr=0;

	int no_dut=1;

	bit has_mstr=1;
	bit has_slv=1;
	


	mstr_config mstr_cfg [];
	slv_config slv_cfg [];

	extern function new(string name="env_config");
endclass



	function env_config::new (string name="env_config");
		super.new(name);
	endfunction


