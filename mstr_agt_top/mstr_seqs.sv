class mstr_seqs extends uvm_sequence#(axi_xtn);
	`uvm_object_utils(mstr_seqs)


extern function new (string name="mstr_seqs");
//extern task body();
endclass



	function mstr_seqs::new (string name="mstr_seqs");
		super.new(name);
	endfunction



	
class fixed_seq extends mstr_seqs;

	`uvm_object_utils(fixed_seq)
extern function new (string name="fixed_seq");
extern task body();
endclass



	function fixed_seq::new (string name="fixed_seq");
		super.new(name);
	endfunction
	

	task fixed_seq::body();
		repeat(20)
			begin
				req=axi_xtn::type_id::create("req");


				start_item(req);

				assert(req.randomize() with {ARBURST==0 ;AWBURST==0;});
				finish_item(req);
			end
	endtask



class incrmnt_seq extends mstr_seqs;

	`uvm_object_utils(incrmnt_seq)
extern function new (string name="incrmnt_seq");
extern task body();
endclass



	function incrmnt_seq::new (string name="incrmnt_seq");
		super.new(name);
	endfunction
	

	task incrmnt_seq::body();
		repeat(20)
			begin
				req=axi_xtn::type_id::create("req");


				start_item(req);

				assert(req.randomize()with {AWBURST==1;ARBURST==1;});
				finish_item(req);
			end
	endtask




class wrap_seq extends mstr_seqs;

	`uvm_object_utils(wrap_seq)
extern function new (string name="wrap_seq");
extern task body();
endclass



	function wrap_seq::new (string name="wrap_seq");
		super.new(name);
	endfunction
	

	task wrap_seq::body();
		repeat(20)
			begin
				req=axi_xtn::type_id::create("req");

				start_item(req);

				assert(req.randomize()with {AWBURST==2;ARBURST==2;});
				finish_item(req);
			end
	endtask
