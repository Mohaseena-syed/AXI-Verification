class mstr_monitor extends uvm_monitor;
	`uvm_component_utils(mstr_monitor)

	virtual	axi_if.mstr_mon_MP vif;

		mstr_config mstr_cfg;


	uvm_analysis_port#(axi_xtn) mp;

axi_xtn q1[$],q2[$],q3[$];
axi_xtn xtn1,xtn2;

extern function new(string name="mstr_monitor",uvm_component parent);
extern function void build_phase(uvm_phase phase);
extern task run_phase(uvm_phase phase);
extern task collect_data();

extern function void connect_phase(uvm_phase phase);


//functions for channels

//----write----//

extern task monitor_wr_addr();
extern task monitor_wr_data(axi_xtn xtn2);
extern task monitor_wr_rsp(axi_xtn xtn2);

//-----read-----//

extern task monitor_rd_addr();
extern task monitor_rd_data(axi_xtn xtn1);

semaphore sem_awc=new(1); 	//write_address channel
semaphore sem_arc=new(1); 	//read_addr channel


semaphore sem_wdc=new(1);	//write_data_channel
semaphore sem_rdc=new(1);   	//read_data channel

semaphore sem_awdec=new(); 	//wr_data_channel_dependent_addr
semaphore sem_ardec=new(); 	//rd_data_channel_dependent_addr






semaphore sem_wrc=new(1); 	//wr_response
semaphore sem_wderc=new();	//response channel dependent on data





endclass

	function mstr_monitor::new (string name="mstr_monitor",uvm_component parent);
		super.new(name,parent);

	mp=new("mp",this);
	endfunction

	function void mstr_monitor::build_phase(uvm_phase phase);
			super.build_phase(phase);
			if(!uvm_config_db#(mstr_config)::get(this,"","mstr_config",mstr_cfg))
			`uvm_fatal(get_type_name()," mstr_cfg getting failed ")

		endfunction


		function void mstr_monitor::connect_phase(uvm_phase phase);
			super.connect_phase(phase);
			vif=mstr_cfg.vif;
		endfunction


	task mstr_monitor::run_phase(uvm_phase phase);

				
				
				forever
					begin

				//axi_xtn req=axi_xtn::type_id::create("req");

				//	axi_xtn xtn2=axi_xtn::type_id::create("xtn2");

				//	axi_xtn xtn1=axi_xtn::type_id::create("xtn1");


				
				collect_data();

					end
		endtask


		task mstr_monitor::collect_data();


		
			

	

	fork


		begin
				sem_awc.get(1);
			//	$display("befor entring wr_addr");

				monitor_wr_addr();

			//	$display("aftr entring wr_addr");

				sem_awdec.put(1); //****
				sem_awc.put(1);

		end


		begin
				sem_awdec.get(1);
				sem_wdc.get(1);
			//	$display("befor entring wr_data");

				monitor_wr_data(q1.pop_front());
			//	$display("aftr entring wr_data");

				sem_wderc.put(1); //****
				sem_wdc.put(1);
				

		end


		
		begin

				sem_wderc.get(1);
				sem_wrc.get(1);

			//	$display("befor entring wr_resp");

				monitor_wr_rsp(q2.pop_front());
			//	$display("aftr entring wr_resp");

				sem_wrc.put(1);
				

		end
	


		begin
				sem_arc.get(1);
			//	$display("befor entring rd_addr");

				monitor_rd_addr();
			//	$display("aftr entring rd_addr");

				sem_ardec.put(1); //****

				sem_arc.put(1);
			


		end


		
		begin

				sem_ardec.get(1);
				sem_rdc.get(1);

			//	$display("befor entring rd_data");

				monitor_rd_data(q3.pop_front());

			//	$display("aftr entring rd_data");

				sem_rdc.put(1);


		end


	
	
		
	join_any




		
		endtask


		//channel functions//

	task 	mstr_monitor::monitor_wr_addr();
		$display("start of wr_addr in mstr_mon %t",$time);

		//axi_xtn xtn2;

		xtn2=axi_xtn::type_id::create("xtn2");

	wait(vif.mstr_mon_cb.AWVALID==1&&vif.mstr_mon_cb.AWREADY==1);

	

		xtn2.AWVALID=vif.mstr_mon_cb.AWVALID;

		xtn2.AWREADY=vif.mstr_mon_cb.AWREADY;

	
		xtn2.AWID=vif.mstr_mon_cb.AWID;

		xtn2.AWADDR=vif.mstr_mon_cb.AWADDR;

		xtn2.AWLEN=vif.mstr_mon_cb.AWLEN;

		xtn2.AWSIZE=vif.mstr_mon_cb.AWSIZE;

		xtn2.AWBURST=vif.mstr_mon_cb.AWBURST;


q1.push_back(xtn2);
q2.push_back(xtn2);

	
		
	//repeat($urandom_range(1,5))

	@(vif.mstr_mon_cb);

	`uvm_info("MSTR_MONITOR",$sformatf("printing from mstr_monitor write address channel\n %s", xtn2.sprint()),UVM_LOW)


	$display("end of wr_addr in mstr_mon%t",$time);


	endtask


	task 	mstr_monitor::monitor_wr_data(axi_xtn xtn2);
		$display("start of wr_data in mstr_mon%t",$time);

		xtn2.cal_addr;
		xtn2.strb_cal;

		xtn2.WDATA=new[xtn2.AWLEN+1];
		xtn2.WSTRB=new[xtn2.AWLEN+1];

		wait(vif.mstr_mon_cb.WVALID==1&&vif.mstr_mon_cb.WREADY==1);





		for(int i=1;i<xtn2.AWLEN+1;i++)
	begin
	//	@(vif.mstr_mon_cb);

				//xtn2.WVALID=vif.mstr_mon_cb.WVALID;

				xtn2.WID=vif.mstr_mon_cb.WID;
				xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA;
				xtn2.WLAST=vif.mstr_mon_cb.WLAST;
				xtn2.WVALID=vif.mstr_mon_cb.WVALID;
				xtn2.WREADY=vif.mstr_mon_cb.WREADY;



				xtn2.WSTRB[i]=vif.mstr_mon_cb.WSTRB;


		if(vif.mstr_mon_cb.WSTRB==15)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA;

		
		if(vif.mstr_mon_cb.WSTRB==8)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA[31:24];

		

		
		if(vif.mstr_mon_cb.WSTRB==4)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA[23:16];

		

		
		if(vif.mstr_mon_cb.WSTRB==2)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA[15:8];

		

		
		if(vif.mstr_mon_cb.WSTRB==1)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA[7:0];

		
		
		if(vif.mstr_mon_cb.WSTRB==3)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA[15:0];	
		
		
		if(vif.mstr_mon_cb.WSTRB==12)

	xtn2.WDATA[i]=vif.mstr_mon_cb.WDATA[31:16];

		



		


	


		
	//repeat($urandom_range(1,5))

	@(vif.mstr_mon_cb);

	
	end

		xtn2.WLAST=vif.mstr_mon_cb.WLAST;

		xtn2.WREADY=vif.mstr_mon_cb.WREADY;

	

		`uvm_info("MSTR_MONITOR",$sformatf("printing from mstr_monitor write DATA channel\n %s", xtn2.sprint()),UVM_LOW)


		mp.write(xtn2);

	$display("end of wr_data in mstr_mon %t",$time);

	endtask




	task 	mstr_monitor::monitor_wr_rsp(axi_xtn xtn2);
			$display("start of wr_resp in mstr_mon");
		

			wait(vif.mstr_mon_cb.BVALID==1&&vif.mstr_mon_cb.BREADY==1);

	begin


				
				xtn2.BID=vif.mstr_mon_cb.BID;

				xtn2.BVALID=vif.mstr_mon_cb.BVALID;

				xtn2.BREADY=vif.mstr_mon_cb.BREADY;
	
				xtn2.BRESP=vif.mstr_mon_cb.BRESP;

							
	//repeat($urandom_range(1,5))

	@(vif.mstr_mon_cb);

		
		mp.write(xtn2);

			`uvm_info("MSTR_MONITOR",$sformatf("printing from mstr_monitor write response channel\n %s", xtn2.sprint()),UVM_LOW)


	$display("end of wr_resp in mstr_mon %t",$time);


	end


	endtask


	task 	mstr_monitor::monitor_rd_addr();
		
	$display("start of rd_addr in mstr_mon");


		 xtn1=axi_xtn::type_id::create("xtn1");

		wait(vif.mstr_mon_cb.ARVALID==1&&vif.mstr_mon_cb.ARREADY==1);

	begin



		xtn1.ARVALID=vif.mstr_mon_cb.ARVALID;

		xtn1.ARREADY=vif.mstr_mon_cb.ARREADY;
	

		xtn1.ARID=vif.mstr_mon_cb.ARID;

		xtn1.ARADDR=vif.mstr_mon_cb.ARADDR;

		xtn1.ARLEN=vif.mstr_mon_cb.ARLEN;

		xtn1.ARSIZE=vif.mstr_mon_cb.ARSIZE;

		xtn1.ARBURST=vif.mstr_mon_cb.ARBURST;

	q3.push_back(xtn1);
	
	
	//repeat($urandom_range(1,5))
	
	@(vif.mstr_mon_cb);

	`uvm_info("MSTR_MONITOR",$sformatf("printing from mstr_monitor read address channel\n %s", xtn1.sprint()),UVM_LOW)


	$display("end of rd_addr in mstr_mon");

	end

	endtask


 
	task 	mstr_monitor::monitor_rd_data(axi_xtn xtn1);

			$display("start of rd_data in mstr_mon");

		wait(vif.mstr_mon_cb.RVALID==1&&vif.mstr_mon_cb.RREADY==1);


		
		xtn1.RDATA=new[xtn1.ARLEN+1];
		xtn1.RRESP=new[xtn1.ARLEN+1];


		
		for(int i=1;i<xtn1.ARLEN+1;i++)
	begin

		xtn1.RVALID=vif.mstr_mon_cb.RVALID;

		xtn1.RREADY=vif.mstr_mon_cb.RREADY;

		xtn1.RID=vif.mstr_mon_cb.RID;
		
		xtn1.RLAST=vif.mstr_mon_cb.RLAST;


		xtn1.RDATA[i]=vif.mstr_mon_cb.RDATA;


		xtn1.RRESP[i]=vif.mstr_mon_cb.RRESP;


		
	//repeat($urandom_range(1,5))
	@(vif.mstr_mon_cb);

	end

	
		mp.write(xtn1);

		`uvm_info("MSTR_MONITOR",$sformatf("printing from mstr_monitor read DATA channel\n %s", xtn1.sprint()),UVM_LOW)



		$display("end of rd_data in mstr_mon");


	endtask 
