class mstr_agent extends uvm_agent;
	`uvm_component_utils(mstr_agent)
	mstr_driver drvh;
	mstr_monitor monh;
	mstr_sequencer seqrh;

	mstr_config mstr_cfg;

extern function new (string name="mstr_agent",uvm_component parent);
extern function void build_phase(uvm_phase phase);
extern function void connect_phase(uvm_phase phase);
endclass

	function mstr_agent::new (string name="mstr_agent",uvm_component parent);
		super.new(name,parent);

	endfunction

	function void mstr_agent::build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db#(mstr_config)::get(this,"","mstr_config",mstr_cfg))
			`uvm_fatal(get_type_name()," mstr_cfg getting failed ")


		monh=mstr_monitor::type_id::create("monh",this);
	if(mstr_cfg.is_active==UVM_ACTIVE)
			begin
			drvh=mstr_driver::type_id::create("drvh",this);
			seqrh=mstr_sequencer::type_id::create("seqrh",this);	
			end

	


	endfunction

	function void mstr_agent::connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		
	drvh.seq_item_port.connect(seqrh.seq_item_export);


	endfunction
