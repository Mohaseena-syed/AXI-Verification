class slv_agent extends uvm_agent;
	`uvm_component_utils(slv_agent)
	slv_driver drvh;
	slv_monitor monh;
	slv_sequencer seqrh;

	slv_config slv_cfg;

extern function new (string name="slv_agent",uvm_component parent);
extern function void build_phase(uvm_phase phase);
extern function void connect_phase(uvm_phase phase);
endclass

	function slv_agent::new (string name="slv_agent",uvm_component parent);
		super.new(name,parent);

	endfunction

	function void slv_agent::build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db#(slv_config)::get(this,"","slv_config",slv_cfg))
			`uvm_fatal(get_type_name()," slv_cfg getting failed ")


		monh=slv_monitor::type_id::create("monh",this);
	if(slv_cfg.is_active==UVM_ACTIVE)
			begin
			drvh=slv_driver::type_id::create("drvh",this);
			seqrh=slv_sequencer::type_id::create("seqrh",this);	
			end

	


	endfunction

	function void slv_agent::connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		
	drvh.seq_item_port.connect(seqrh.seq_item_export);


	endfunction
