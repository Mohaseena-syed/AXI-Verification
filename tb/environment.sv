class env extends uvm_env;
	`uvm_component_utils(env)
	sb sbh[];

	mstr_agt_top mstr_agth[];
	slv_agt_top slv_agth[];


	env_config m_cfg;
	mstr_config mstr_cfg[];
	slv_config slv_cfg[];


extern function new(string name="env",uvm_component parent);
extern function void build_phase(uvm_phase phase);
extern function void connect_phase(uvm_phase phase);


endclass

	function env::new (string name="env",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void env::build_phase(uvm_phase phase);
		super.build_phase(phase);
			
		if(!uvm_config_db#(env_config)::get(this,"","env_config",m_cfg))
			`uvm_fatal(get_type_name(),"m_cfg not gatting...")

	if(m_cfg.has_mstr)
			begin
				mstr_agth=new[m_cfg.no_dut];
					foreach (mstr_agth[i]) begin

							uvm_config_db#(mstr_config)::set(this,"*","mstr_config",m_cfg.mstr_cfg[i]);

							mstr_agth[i]=mstr_agt_top::type_id::create($sformatf("mstr_agth[%0d]",i),this);

						end



			end

	if(m_cfg.has_slv)
			begin
				slv_agth=new[m_cfg.no_dut];

				foreach (slv_agth[i]) begin
								
							uvm_config_db#(slv_config)::set(this,"*","slv_config",m_cfg.slv_cfg[i]);


							slv_agth[i]=slv_agt_top::type_id::create($sformatf("slv_agth[%0d]",i),this);

						end

			end
		
	if(m_cfg.has_sb)
			begin
				sbh=new[m_cfg.no_dut];
			
				foreach (sbh[i]) begin
			
							sbh[i]=sb::type_id::create($sformatf("sbh[%0d]",i),this);

						end
			end




	endfunction


	function void env::connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		if(m_cfg.has_sb)

		begin

			foreach(mstr_agth[i])
				begin
			
				mstr_agth[i].agth.monh.mp.connect(sbh[i].mstr_fifo[i].analysis_export);
				end
			foreach(slv_agth[i])
				begin
			       slv_agth[i].agth.monh.mp.connect(sbh[i].slv_fifo[i].analysis_export);

				end

		end

		
	endfunction

	


