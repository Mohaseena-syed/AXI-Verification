module top;

	import uvm_pkg::*;

	import pkg::*;
	`include "uvm_macros.svh"


bit clk=0;
always #10 clk=~clk;


axi_if vif(clk);

initial 
	begin
		uvm_config_db#(virtual axi_if)::set(null,"*","vif",vif);
		run_test();
	end
endmodule






  /*Following verilog source has syntax error :
  	Token 'seq' not recognized as a type. Please check whether it is 
  misspelled, not visible/valid in the current context, or not properly 
  imported/exported. This is occurring in a context where a variable 
  declaration, a statement, or a sequence expression is expected. Either the 
  declaration type is not known or this is incorrect syntax.
  "../mstr_agt_top/mstr_seqs.sv", 20 (expanding macro): token is ';'
  	`uvm_object_utils(seq)
                                ^

#0, m_uvm_object_create_func(T=seq) : "/home/cad/eda/SYNOPSYS/VCS/vcs/T-2022.06-SP1/etc/uvm/macros/uvm_object_defines.svh":420
#1, uvm_object_utils_begin(T=seq) : "/home/cad/eda/SYNOPSYS/VCS/vcs/T-2022.06-SP1/etc/uvm/macros/uvm_object_defines.svh":260
#2, uvm_object_utils(T=seq) : "/home/cad/eda/SYNOPSYS/VCS/vcs/T-2022.06-SP1/etc/uvm/macros/uvm_object_defines.svh":251
full expansion of macro (uvm_object_utils), error at line 13
  ...
          endfunction 
     `else 
      function uvm_object create (string name=""); 
=>        seq tmp; 
         `ifdef UVM_OBJECT_MUST_HAVE_CONSTRUCTOR 
            if (name=="") tmp = new(); 
  ...

1 warning
1 error
CPU time: 2.282 seconds to compile




UVM_WARNING @ 0: reporter [BDTYP] Cannot create a component of type 'cpol0_cpha1_l_test' because it is not registered with the factory.
UVM_FATAL @ 0: reporter [INVTST] Requested test from command line +UVM_TESTNAME=cpol0_cpha1_l_test not found.


*/
