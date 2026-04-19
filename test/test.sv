class test extends uvm_test;
	`uvm_component_utils(test)
	env envh;

env_config m_cfg;
mstr_config mstr_cfg[];
slv_config slv_cfg[];

	bit has_sb=1;
	bit has_vseqr=1;

	int no_dut=1;

	bit has_mstr=1;
	bit has_slv=1;


extern function new(string name="test",uvm_component parent);
extern function void build_phase(uvm_phase phase);
//extern function void connect_phase(uvm_phase phase);
extern function void end_of_elaboration_phase(uvm_phase phase);


endclass

	function test::new (string name="test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void test::build_phase(uvm_phase phase);
		super.build_phase(phase);

		m_cfg=env_config::type_id::create("env_cfg");

	 m_cfg.has_sb=has_sb;
         m_cfg.has_vseqr=has_vseqr;

	m_cfg.no_dut=no_dut;

	m_cfg.has_mstr=has_mstr;
	m_cfg.has_slv=has_slv;

	
	if(has_mstr)
			begin
				mstr_cfg=new[no_dut];
				m_cfg.mstr_cfg = new[no_dut];

			foreach(mstr_cfg[i])

						begin
							mstr_cfg[i]=mstr_config::type_id::create($sformatf("mstr_cfg[%0d]",i));


							if(!uvm_config_db#(virtual axi_if)::get(this,"","vif",mstr_cfg[i].vif))

							`uvm_fatal(get_type_name()," mstr_cfg getting failed.. ")

							mstr_cfg[i].is_active=UVM_ACTIVE;
							m_cfg.mstr_cfg[i]=mstr_cfg[i];

						end

			end

	if(has_slv)
			begin
					slv_cfg=new[no_dut];
					 m_cfg.slv_cfg = new[no_dut];

				foreach(slv_cfg[i]) begin

							slv_cfg[i]=slv_config::type_id::create($sformatf("slv_cfg[%0d]",i));


							if(!uvm_config_db#(virtual axi_if)::get(this,"","vif",slv_cfg[i].vif))

								`uvm_fatal(get_type_name()," slv_cfg getting failed.. ")
				
								slv_cfg[i].is_active=UVM_ACTIVE;

								m_cfg.slv_cfg[i]=slv_cfg[i];

							end
			end
		


	uvm_config_db#(env_config)::set(this,"*","env_config",m_cfg);		


	envh=env::type_id::create("envh",this);


	endfunction


//	function void test::connect_phase(uvm_phase phase);
	//	super.connect_phase(phase);
//	endfunction


	function void test::end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);

		uvm_top.print_topology();
	endfunction

class fixed_test extends test;
	`uvm_component_utils(fixed_test)

	fixed_seq fs;

extern function new(string name="fixed_test",uvm_component parent);
extern task run_phase(uvm_phase phase);
endclass

	function fixed_test::new (string name="fixed_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	task fixed_test::run_phase(uvm_phase phase);
		super.run_phase(phase);

	phase.raise_objection(this);
			
			fs=fixed_seq::type_id::create("fs");

			fs.start(envh.mstr_agth[0].agth.seqrh);
	#20000;
	phase.drop_objection(this);
	endtask




class incrmnt_test extends test;
	`uvm_component_utils(incrmnt_test)

	incrmnt_seq is;

extern function new(string name="incrmnt_test",uvm_component parent);
extern task run_phase(uvm_phase phase);
endclass

	function incrmnt_test::new (string name="incrmnt_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	task incrmnt_test::run_phase(uvm_phase phase);
		super.run_phase(phase);

	phase.raise_objection(this);
			
			is=incrmnt_seq::type_id::create("is");

			is.start(envh.mstr_agth[0].agth.seqrh);

		#50000;
	
	phase.drop_objection(this);
	endtask



class wrap_test extends test;
	`uvm_component_utils(wrap_test)

	wrap_seq ws;

extern function new(string name="wrap_test",uvm_component parent);
extern task run_phase(uvm_phase phase);
endclass

	function wrap_test::new (string name="wrap_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	task wrap_test::run_phase(uvm_phase phase);
		super.run_phase(phase);

	phase.raise_objection(this);
			
			ws=wrap_seq::type_id::create("ws");

			ws.start(envh.mstr_agth[0].agth.seqrh);

		#50000;
	
	phase.drop_objection(this);
	endtask



