class sb extends uvm_scoreboard;

	`uvm_component_utils(sb)

	uvm_tlm_analysis_fifo #(axi_xtn) mstr_fifo[];
	uvm_tlm_analysis_fifo  #(axi_xtn) slv_fifo[];

	env_config m_cfg;
	axi_xtn mstr_xtn,slv_xtn;
	
	axi_xtn mstr_cov_data,slv_cov_data;
	
covergroup write_cg;
option.per_instance=1;

	WR_ADD:coverpoint mstr_cov_data.AWADDR{bins low={[0:'hffff_ffff]};}

	SIZE_AW:coverpoint mstr_cov_data.AWSIZE{bins low[]={0,1,2};}

	LEN_AW:coverpoint mstr_cov_data.AWLEN{bins low={[0:11]};}

	BURST_AW:coverpoint mstr_cov_data.AWBURST{bins low[]={0,1,2};}
	
	BRESP_AW:coverpoint mstr_cov_data.BRESP{bins bresp={0};}

	CROSS :cross SIZE_AW,LEN_AW,BURST_AW;


endgroup


covergroup write_cg1 with function sample(int i);
option.per_instance=1;

		W_DATA:coverpoint mstr_cov_data.WDATA[i]{bins low={[0:'hffff_ffff]};}
		
		W_STRB:coverpoint mstr_cov_data.WSTRB[i]{bins s0={0};
							bins s1={8};
							bins s2={15};
							bins s3={1};
							bins s4={2};
							bins s5={4};
							bins s6={12};
							bins s7={3};
							bins s8={14};
							

							}

endgroup

covergroup read_cg;
option.per_instance=1;

	RD_ADD:coverpoint slv_cov_data.ARADDR{bins low={[0:'hffff_ffff]};}

	SIZE_AR:coverpoint slv_cov_data.ARSIZE{bins low[]={0,1,2};}

	LEN_AR:coverpoint slv_cov_data.ARLEN{bins low={[0:11]};}

	BURST_AR:coverpoint slv_cov_data.ARBURST{bins low[]={0,1,2};}
	

	CROSS :cross SIZE_AR,LEN_AR,BURST_AR;




endgroup

covergroup read_cg1 with function sample(int i);
option.per_instance=1;

			R_DATA:coverpoint slv_cov_data.RDATA[i]{bins low={[0:'hffff_ffff]};}


				R_RESP:coverpoint slv_cov_data.RRESP[i]{bins s0={0};}



endgroup	

			


extern function new(string name="sb",uvm_component parent);
extern function void build_phase(uvm_phase phase);

extern task run_phase(uvm_phase phase);

endclass

	
	function sb::new (string name="sb",uvm_component parent);
		super.new(name,parent);

	write_cg=new();

	read_cg=new();

	write_cg1=new();

	read_cg1=new();



	endfunction



function void sb::build_phase(uvm_phase phase);


	if(!uvm_config_db#(env_config)::get(this,"","env_config",m_cfg))
	`uvm_fatal("scoreboard","getting failed")

	mstr_fifo=new[m_cfg.no_dut];
	slv_fifo=new[m_cfg.no_dut];

	foreach(mstr_fifo[i])
		mstr_fifo[i]=new($sformatf("mstr_fifo[%0d]",i),this);	

	foreach(slv_fifo[i])
		slv_fifo[i]=new($sformatf("slv_fifo[%0d]",i),this);	

	super.build_phase(phase);

endfunction



task sb::run_phase (uvm_phase phase);
	forever

		begin
			//`uvm_info("SCOREBOARD","waiting for mstr trans###########",UVM_LOW)

			mstr_fifo[0].get(mstr_xtn);

			//`uvm_info("SCOREBOARD","waiting for slv trans###########",UVM_LOW)



			slv_fifo[0].get(slv_xtn);

			//`uvm_info("SCOREBOARD","check###########",UVM_LOW)



		if(mstr_xtn.compare(slv_xtn))



			begin

				$display("-------------------scoreboard comparision succesfull-----------");

				`uvm_info("SCOREBOARD",$sformatf("printing from mstr \n%s",mstr_xtn.sprint()),UVM_LOW)
				`uvm_info("SCOREBOARD",$sformatf("printing from slv \n%s",slv_xtn.sprint()),UVM_LOW)


				mstr_cov_data=mstr_xtn;
				slv_cov_data=slv_xtn;

			write_cg.sample();
			read_cg.sample();


					if(mstr_xtn.WVALID)
						begin
	                                              foreach(mstr_xtn.WDATA[i])

							write_cg1.sample(i);
						end


					
					if(slv_xtn.RVALID)
						begin
							`uvm_info("SCOREBOARD","check###########",UVM_LOW)
	                                              foreach(slv_xtn.RDATA[i])

							read_cg1.sample(i);
						end




			end


		else 
		$display("------SCOREBOARD COMAPRISION FAILED ------");

		end
endtask
