class mstr_driver extends uvm_driver#(axi_xtn);
	`uvm_component_utils(mstr_driver)

	virtual	axi_if.mstr_drv_MP vif;

	mstr_config mstr_cfg;

axi_xtn q1[$],q2[$],q3[$],q4[$],q5[$];





semaphore sem_awc=new(1); 	//write_address channel
semaphore sem_arc=new(1); 	//read_addr channel


semaphore sem_wdc=new(1);	//write_data_channel
semaphore sem_rdc=new(1);   	//read_data channel

semaphore sem_awdec=new(); 	//wr_data_channel_dependent_addr
semaphore sem_ardec=new(); 	//rd_data_channel_dependent_addr






semaphore sem_wrc=new(1); 	//wr_response
semaphore sem_wderc=new();	//response channel dependent on data



extern function new(string name="mstr_driver",uvm_component parent);
extern function void build_phase(uvm_phase phase);
extern task run_phase(uvm_phase phase);
extern task send_to_dut(axi_xtn xtn);
extern function void connect_phase(uvm_phase phase);


//functions for channels

//----write----//

extern task drive_wr_addr(axi_xtn xtn);
extern task drive_wr_data(axi_xtn xtn);
extern task drive_wr_rsp(axi_xtn xtn);

//-----read-----//

extern task drive_rd_addr(axi_xtn xtn);
extern task drive_rd_data(axi_xtn xtn);






endclass




	function mstr_driver::new (string name="mstr_driver",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void mstr_driver::build_phase(uvm_phase phase);
			super.build_phase(phase);
			if(!uvm_config_db#(mstr_config)::get(this,"","mstr_config",mstr_cfg))
			`uvm_fatal(get_type_name()," mstr_cfg getting failed ")

		endfunction


		function void mstr_driver::connect_phase(uvm_phase phase);
			super.connect_phase(phase);
			vif=mstr_cfg.vif;
		endfunction

		task mstr_driver::run_phase(uvm_phase phase);

				
				
				forever
					begin

				req=axi_xtn::type_id::create("req");	

				
				seq_item_port.get_next_item(req);
				send_to_dut(req);
				seq_item_port.item_done();

				`uvm_info("MSTR_DRIVER",$sformatf("printing from mstr_driver \n %s", req.sprint()),UVM_LOW)
					end
		endtask


		task mstr_driver::send_to_dut(axi_xtn xtn);


	q1.push_back(xtn);
	q2.push_back(xtn);
	q3.push_back(xtn);
	q4.push_back(xtn);
	q5.push_back(xtn);


	fork


		begin
				sem_awc.get(1);
				//$display("befor entring wr_addr");
				drive_wr_addr(q1.pop_front());
				//$display("aftr entring wr_addr");

				sem_awdec.put(1); //****
				sem_awc.put(1);

		end


		begin
				sem_awdec.get(1);
				sem_wdc.get(1);
				//$display("befor entring wr_data");

				drive_wr_data(q2.pop_front());
				//$display("aftr entring wr_data");

				sem_wderc.put(1); //****
				sem_wdc.put(1);
				

		end


		
		begin

				sem_wderc.get(1);
				sem_wrc.get(1);

			//	$display("befor entring wr_resp");

				drive_wr_rsp(q3.pop_front());
			//	$display("aftr entring wr_resp");

				sem_wrc.put(1);
				

		end
	


		begin
				sem_arc.get(1);
			//	$display("befor entring rd_addr");

				drive_rd_addr(q4.pop_front());
			//	$display("aftr entring rd_addr");

				sem_ardec.put(1); //****

				sem_arc.put(1);
			


		end


		
		begin

				sem_ardec.get(1);
				sem_rdc.get(1);

			//	$display("befor entring rd_data");

				drive_rd_data(q5.pop_front());

			//	$display("aftr entring rd_data");

				sem_rdc.put(1);


		end


	
	
		
	join_any




		
		endtask


		//channel functions//

	task 	mstr_driver::drive_wr_addr(axi_xtn xtn);
		$display("start of wr_addr in mstr_drv %t",$time);

	//@(vif.mstr_drv_cb);

	vif.mstr_drv_cb.AWVALID<=1'b1;
	
		vif.mstr_drv_cb.AWID<=xtn.AWID;

		vif.mstr_drv_cb.AWADDR<=xtn.AWADDR;

		vif.mstr_drv_cb.AWLEN<=xtn.AWLEN;

		vif.mstr_drv_cb.AWSIZE<=xtn.AWSIZE;

		vif.mstr_drv_cb.AWBURST<=xtn.AWBURST;

		
	@(vif.mstr_drv_cb);

	wait(vif.mstr_drv_cb.AWREADY);

	vif.mstr_drv_cb.AWVALID<=1'b0;
	
	repeat($urandom_range(1,5))

	@(vif.mstr_drv_cb);

	$display("end of wr_addr in mstr_drv%t",$time);


	endtask


	task 	mstr_driver::drive_wr_data(axi_xtn xtn);
		$display("start of wr_data in mstr_drv%t",$time);

		//xtn.WDATA=new[xtn.AWLEN+1];

		for(int i=0;i<=xtn.AWLEN;i++)
	begin
	//	@(vif.mstr_drv_cb);

			vif.mstr_drv_cb.WVALID<=1'b1;

				vif.mstr_drv_cb.WID<=xtn.AWID;
				vif.mstr_drv_cb.WDATA<=xtn.WDATA[i];
				vif.mstr_drv_cb.WSTRB<=xtn.WSTRB[i];

			if(i==xtn.AWLEN)//xtn.AWLEN+1
			
						vif.mstr_drv_cb.WLAST<=1'b1;
			else 
						vif.mstr_drv_cb.WLAST<=1'b0;


		@(vif.mstr_drv_cb);

		wait(vif.mstr_drv_cb.WREADY);

		vif.mstr_drv_cb.WVALID<=1'b0;
		vif.mstr_drv_cb.WLAST<=1'b0;

	repeat($urandom_range(1,5))

	@(vif.mstr_drv_cb);

	
	end

	$display("end of wr_data in mstr_drv %t",$time);

	endtask




	task 	mstr_driver::drive_wr_rsp(axi_xtn xtn);
			$display("start of wr_resp in mstr_drv");
		
				
	
				vif.mstr_drv_cb.BREADY<=1'b1;

							
		@(vif.mstr_drv_cb);

		wait(vif.mstr_drv_cb.BVALID);

		vif.mstr_drv_cb.BREADY<=1'b0;
	
	repeat($urandom_range(1,5))

	@(vif.mstr_drv_cb);

	$display("end of wr_resp in mstr_drv %t",$time);





	endtask


	task 	mstr_driver::drive_rd_addr(axi_xtn xtn);
			$display("start of rd_addr in mstr_drv");

	//	@(vif.mstr_drv_cb);

		vif.mstr_drv_cb.ARVALID<=1'b1;
	
		vif.mstr_drv_cb.ARID<=xtn.ARID;

		vif.mstr_drv_cb.ARADDR<=xtn.ARADDR;

		vif.mstr_drv_cb.ARLEN<=xtn.ARLEN;

		vif.mstr_drv_cb.ARSIZE<=xtn.ARSIZE;

		vif.mstr_drv_cb.ARBURST<=xtn.ARBURST;

		
	@(vif.mstr_drv_cb);

	wait(vif.mstr_drv_cb.ARREADY);

	vif.mstr_drv_cb.ARVALID<=1'b0;


	repeat($urandom_range(1,5))
	
	@(vif.mstr_drv_cb);

	
	$display("end of rd_addr in mstr_drv");



	endtask


 
	task 	mstr_driver::drive_rd_data(axi_xtn xtn);

			$display("start of rd_data in mstr_drv");

		
		for(int i=1;i<xtn.ARLEN+1;i++)
	begin
	//	@(vif.mstr_drv_cb);

		vif.mstr_drv_cb.RREADY<=1'b1;

		@(vif.mstr_drv_cb);

		wait(vif.mstr_drv_cb.RVALID);

		vif.mstr_drv_cb.RREADY<=1'b0;
	
	repeat($urandom_range(1,5))
	@(vif.mstr_drv_cb);

	
	end
		$display("end of rd_data in mstr_drv");


	endtask


	





