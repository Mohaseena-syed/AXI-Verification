class slv_driver extends uvm_driver#(axi_xtn);
	`uvm_component_utils(slv_driver)

	virtual	axi_if.slv_drv_MP vif;

	slv_config slv_cfg;

axi_xtn q1[$],q2[$],q3[$],q4[$],q5[$];

//axi_xtn xtn1,xtn2;



semaphore sem_awc=new(1); 	//write_address channel
semaphore sem_arc=new(1); 	//read_addr channel


semaphore sem_wdc=new(1);	//write_data_channel
semaphore sem_rdc=new(1);   	//read_data channel

semaphore sem_awdec=new(); 	//wr_data_channel_dependent_addr
semaphore sem_ardec=new(); 	//rd_data_channel_dependent_addr






semaphore sem_wrc=new(1); 	//wr_response
semaphore sem_wderc=new();	//response channel dependent on data



extern function new(string name="slv_driver",uvm_component parent);
extern function void build_phase(uvm_phase phase);
extern task run_phase(uvm_phase phase);
extern task send_to_dut(axi_xtn xtn);
extern function void connect_phase(uvm_phase phase);


//functions for channels

//----write----//

extern task drive_wr_addr(axi_xtn xtn1);
extern task drive_wr_data(axi_xtn xtn);
extern task drive_wr_rsp(axi_xtn xtn);

//-----read-----//

extern task drive_rd_addr(axi_xtn xtn2);
extern task drive_rd_data(axi_xtn xtn);






endclass




	function slv_driver::new (string name="slv_driver",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void slv_driver::build_phase(uvm_phase phase);
			super.build_phase(phase);
			if(!uvm_config_db#(slv_config)::get(this,"","slv_config",slv_cfg))
			`uvm_fatal(get_type_name()," slv_cfg getting failed ")

		endfunction


		function void slv_driver::connect_phase(uvm_phase phase);
			super.connect_phase(phase);
			vif=slv_cfg.vif;
		endfunction

		task slv_driver::run_phase(uvm_phase phase);

				
				
				forever
					begin
				
				req=axi_xtn::type_id::create("req");	
				//seq_item_port.get_next_item(req); ****
					send_to_dut(req);
				//seq_item_port.item_done();
	

		//`uvm_info(get_type_name(),$sformatf("DATA from slv drv /n %s",req.sprint()),UVM_LOW)

					end
		endtask


		task slv_driver::send_to_dut(axi_xtn xtn);



	fork


		begin
				sem_awc.get(1);
			//	$display("befor entring wr_addr");
				drive_wr_addr(xtn);
			//	$display("befor entring wr_addr");

				sem_awdec.put(1); //****
				sem_awc.put(1);

		end


		begin
				sem_awdec.get(1);
				sem_wdc.get(1);
			//	$display("befor entring wr_data");

				drive_wr_data(q1.pop_front());
			//	$display("aftr entring wr_data");

				sem_wderc.put(1); //****
				sem_wdc.put(1);
				

		end


		
		begin

				sem_wderc.get(1);
				sem_wrc.get(1);

			//	$display("befor entring wr_resp");

				drive_wr_rsp(q2.pop_front());
			//	$display("aftr entring wr_resp");

				sem_wrc.put(1);
				

		end
	


		begin
				sem_arc.get(1);
			//	$display("befor entring rd_addr");

				drive_rd_addr(xtn);
			//	$display("aftr entring rd_addr");

				sem_ardec.put(1); //****

				sem_arc.put(1);
			


		end


		
		begin

				sem_ardec.get(1);
				sem_rdc.get(1);

			//	$display("befor entring rd_data");

				drive_rd_data(q3.pop_front());

			//	$display("aftr entring rd_data");

				sem_rdc.put(1);


		end


	
	
		
	join_any




		`uvm_info(get_type_name(),$sformatf("DATA from slv drv /n %s",xtn.sprint()),UVM_LOW)

		endtask


		//channel functions//

	task 	slv_driver::drive_wr_addr(axi_xtn xtn1);
		$display("start of wr_addr in slv_drv %t",$time);


		xtn1=axi_xtn::type_id::create("xtn1"); //*
	//@(vif.slv_drv_cb);

	vif.slv_drv_cb.AWREADY<=1'b1;
	
	@(vif.slv_drv_cb);

	wait(vif.slv_drv_cb.AWVALID);
	
		xtn1.AWID=vif.slv_drv_cb.AWID; //*


		xtn1.AWADDR=vif.slv_drv_cb.AWADDR;

		xtn1.AWLEN=vif.slv_drv_cb.AWLEN;

		xtn1.AWSIZE=vif.slv_drv_cb.AWSIZE;

		xtn1.AWBURST=vif.slv_drv_cb.AWBURST;


		q1.push_back(xtn1);		//*

		q2.push_back(xtn1);

	repeat($urandom_range(1,5))

	@(vif.slv_drv_cb);

	vif.slv_drv_cb.AWREADY<=1'b0;
	


	$display("end of wr_addr in slv_drv %t",$time);


	endtask


	task 	slv_driver::drive_wr_data(axi_xtn xtn);
		$display("start of wr_data in slv_drv %t",$time);

		for(int i=1;i<xtn.AWLEN+1;i++)
	begin

			vif.slv_drv_cb.WREADY<=1'b1;

		@(vif.slv_drv_cb);

			wait(vif.slv_drv_cb.WVALID);

		vif.slv_drv_cb.WREADY<=1'b0;

	repeat($urandom_range(1,5))

	@(vif.slv_drv_cb);

	
	end

	$display("end of wr_data in slv_drv %t",$time);

	endtask




	task 	slv_driver::drive_wr_rsp(axi_xtn xtn);
			$display("start of wr_resp in slv_drv %t",$time);
		
		
				vif.slv_drv_cb.BVALID<=1'b1; //*
				
				vif.slv_drv_cb.BRESP<=2'b00;

				vif.slv_drv_cb.BID<=xtn.AWID;
	
		@(vif.slv_drv_cb);

		wait(vif.slv_drv_cb.BREADY);

		vif.slv_drv_cb.BVALID<=1'b0;
		vif.slv_drv_cb.BRESP<='hx;  //*
	
	repeat($urandom_range(1,5))

	@(vif.slv_drv_cb);

	$display("end of wr_resp in slv_drv %t",$time);





	endtask


	task 	slv_driver::drive_rd_addr(axi_xtn xtn2);
			//@@@	$display("start of rd_addr in slv_drv");


		xtn2=axi_xtn::type_id::create("xtn2");  //*
	//	@(vif.slv_drv_cb);

		vif.slv_drv_cb.ARREADY<=1'b1;
	
		
	@(vif.slv_drv_cb);

		wait(vif.slv_drv_cb.ARVALID);

	xtn2.ARID=vif.slv_drv_cb.ARID;		//*

	xtn2.ARADDR=vif.slv_drv_cb.ARADDR;

	xtn2.ARLEN=vif.slv_drv_cb.ARLEN;

	xtn2.ARBURST=vif.slv_drv_cb.ARBURST;

	xtn2.ARSIZE=vif.slv_drv_cb.ARSIZE;

	q3.push_back(xtn2);


	repeat($urandom_range(1,5))
	
	@(vif.slv_drv_cb);


	vif.slv_drv_cb.ARREADY<=1'b0; //*


	
		$display("end of rd_addr in slv_drv");



	endtask



	task 	slv_driver::drive_rd_data(axi_xtn xtn);

			$display("start of rd_data in slv_drv");

				
		for(int i=0;i<=xtn.ARLEN;i++)
	begin
	//	@(vif.slv_drv_cb);

		vif.slv_drv_cb.RVALID<=1'b1;

		vif.slv_drv_cb.RID<=xtn.ARID;


	//	@(vif.slv_drv_cb);

		vif.slv_drv_cb.RDATA<=$urandom_range(1,500);
		vif.slv_drv_cb.RRESP<=2'b00;	//*

		if(i==xtn.ARLEN)
			vif.slv_drv_cb.RLAST<=1'b1;
		else
			vif.slv_drv_cb.RLAST<=1'b0;




		@(vif.slv_drv_cb);

		wait(vif.slv_drv_cb.RREADY);

		vif.slv_drv_cb.RVALID<=1'b0; //**

		vif.slv_drv_cb.RLAST<=1'b0;
		vif.slv_drv_cb.RRESP<='hx;




	
	repeat($urandom_range(1,5))
	@(vif.slv_drv_cb);

	
	end
		$display("end of rd_data in slv_drv");


	endtask


	


