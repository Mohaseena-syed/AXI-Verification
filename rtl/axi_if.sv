interface axi_if(input bit clk);


//.............wr_addr channel....................//
	logic [3:0]AWID;
	logic [31:0]AWADDR;
	logic [3:0]AWLEN;
	logic [2:0]AWSIZE;
	logic [1:0]AWBURST;
	logic AWVALID;
	logic AWREADY;
//.............wr_data channel....................//
	logic [3:0]WID;
	logic [31:0]WDATA;
	logic [3:0]WSTRB;
	logic WLAST;
	logic WVALID;
	logic WREADY;

//.............wr_resp channel....................//
	logic [3:0]BID;
	logic [1:0]BRESP;
	logic BVALID;
	logic BREADY;
//.............rd_addr channel....................//
	logic [3:0]ARID;
	logic [31:0]ARADDR;
	logic [3:0]ARLEN;
	logic [2:0]ARSIZE;
	logic [1:0]ARBURST;
	logic ARVALID;
	logic ARREADY;

//.............rd_data channel....................//
	logic [3:0]RID;
	logic [31:0]RDATA;
	logic [1:0]RRESP;
	logic RLAST;
	logic RVALID;
	logic RREADY;





clocking mstr_drv_cb@(posedge clk);


//.............wr_addr channel....................//
	output AWID;
	output AWADDR;
	output AWLEN;
	output AWSIZE;
	output AWBURST;
	output AWVALID;
	input AWREADY;
//.............wr_data channel....................//
	output WID;
	output WDATA;
	output WSTRB;
	output WLAST;
	output WVALID;
	input WREADY;

//.............wr_resp channel....................//
	input BID;
	input BRESP;
	input BVALID;
	output BREADY;
//.............rd_addr channel....................//
	output ARID;
	output ARADDR;
	output ARLEN;
	output ARSIZE;
	output ARBURST;
	output ARVALID;
	input ARREADY;

//.............rd_data channel....................//
	input RID;
	input RDATA;
	input RRESP;
	input RLAST;
	input RVALID;
	output RREADY;

endclocking



clocking mstr_mon_cb@(posedge clk);


	//.............wr_addr channel....................//
	input AWID;
	input AWADDR;
	input AWLEN;
	input AWSIZE;
	input AWBURST;
	input AWVALID;
	input AWREADY;
//.............wr_data channel....................//
	input WID;
	input WDATA;
	input WSTRB;
	input WLAST;
	input WVALID;
	input WREADY;

//.............wr_resp channel....................//
	input BID;
	input BRESP;
	input BVALID;
	input BREADY;
//.............rd_addr channel....................//
	input ARID;
	input ARADDR;
	input ARLEN;
	input ARSIZE;
	input ARBURST;
	input ARVALID;
	input ARREADY;

//.............rd_data channel....................//
	input RID;
	input RDATA;
	input RRESP;
	input RLAST;
	input RVALID;
	input RREADY;

endclocking

clocking slv_drv_cb@(posedge clk);

	//.............wr_addr channel....................//
	input AWID;
	input AWADDR;
	input AWLEN;
	input AWSIZE;
	input AWBURST;
	input AWVALID;
	output AWREADY;
//.............wr_data channel....................//
	input WID;
	input WDATA;
	input WSTRB;
	input WLAST;
	input WVALID;
	output WREADY;

//.............wr_resp channel....................//
	output BID;
	output BRESP;
	output BVALID;
	input BREADY;
//.............rd_addr channel....................//
	input ARID;
	input ARADDR;
	input ARLEN;
	input ARSIZE;
	input ARBURST;
	input ARVALID;
	output ARREADY;

//.............rd_data channel....................//
	output RID;
	output RDATA;
	output RRESP;
	output RLAST;
	output RVALID;
	input RREADY;

endclocking

clocking slv_mon_cb@(posedge clk);


		//.............wr_addr channel....................//
	input AWID;
	input AWADDR;
	input AWLEN;
	input AWSIZE;
	input AWBURST;
	input AWVALID;
	input AWREADY;
//.............wr_data channel....................//
	input WID;
	input WDATA;
	input WSTRB;
	input WLAST;
	input WVALID;
	input WREADY;

//.............wr_resp channel....................//
	input BID;
	input BRESP;
	input BVALID;
	input BREADY;
//.............rd_addr channel....................//
	input ARID;
	input ARADDR;
	input ARLEN;
	input ARSIZE;
	input ARBURST;
	input ARVALID;
	input ARREADY;

//.............rd_data channel....................//
	input RID;
	input RDATA;
	input RRESP;
	input RLAST;
	input RVALID;
	input RREADY;



endclocking

modport mstr_drv_MP(clocking mstr_drv_cb);

modport mstr_mon_MP(clocking mstr_mon_cb);



modport slv_drv_MP(clocking slv_drv_cb);

modport slv_mon_MP(clocking slv_mon_cb);



/*
1)understand semaphors in sv..,then analyze semaphores here.
2)revise queues in sv ...,analyze how and y in axi push back pop front.
3)analyze where sampling what sampling using block diagram
4)analyze semaphore output like strt and end of channels aft commenting driver logics
5)then analyze transactions and calculation of addr strb and bust len size transfers and all
6)





*/



/*
property waddr;
	@( posedge clk)(AWVALID==1&&AWREADY==0) |=>($stable(AWADDR) && $stable(AWLEN) && $stable(AWSIZE)&& $stable(AWBURST) until(AWREADY==1));

endproperty

property wdata;
	@(posedge clk)(AWVALID==1&&AWREADY==0) |=>($stable(WDATA) && $stable(WSTRB) until(WREADY==1));

endproperty

property wresp;
	@(posedge clk)(BVALID==1&&BREADY==0) |=>($stable(BID) until(BREADY==1));

endproperty



property raddr;
	@(posedge clk)(ARVALID==1&&ARREADY==0) |=>($stable(ARADDR) && $stable(ARLEN) && $stable(ARSIZE)&& $stable(ARBURST) until(ARREADY==1));

endproperty


property rdata;
		@(posedge clk)(RVALID==1&&RREADY==0) |=>($stable(RDATA)until(WREADY==1));

endproperty

WADDR_a:assert property(waddr)
		$info("wr_addr verified");
	else 
		$error("wr_addr  not verified");

WDATA_a:assert property(wdata)
		$info("wr_data verified");
	else 
		$error("wr_data  not verified");

WRESP_a:assert property(wresp)
		$info("wr_resp verified");
	else 
		$error("wr_resp  not verified");

RADDR_a:assert property(raddr)
		$info("read addr verified");
	else 
		$error("read addr  not verified");

RDATA_a:assert property(rdata)
		$info("rd_data verified");
	else 
		$error("rd_data  not verified");*/


endinterface 





