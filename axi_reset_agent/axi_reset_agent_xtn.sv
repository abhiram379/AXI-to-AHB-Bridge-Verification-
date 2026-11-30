class axi_reset_agent_xtn extends uvm_sequence_item;
	`uvm_object_utils(axi_reset_agent_xtn)
	
	rand bit aresetn;
	//logic bvalid;
	//logic rvalid;
		
function new(string name = "axi_reset_agent_xtn");
	super.new(name);	
endfunction

function void do_print(uvm_printer printer);
	super.do_print(printer);
		printer.print_field("aresetn",this.aresetn,1,UVM_BIN);
		//printer.print_field("bvalid",this.bvalid,1,UVM_BIN);
		//printer.print_field("rvalid",this.rvalid,UVM_BIN);
	
endfunction


endclass
