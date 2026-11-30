class ahb_reset_agent_xtn extends uvm_sequence_item;
	`uvm_object_utils(ahb_reset_agent_xtn)
	
	rand bit hresetn;
	logic [1:0] htrans;
	bit hready;

	
function new(string name = "ahb_reset_agent_xtn");
	super.new(name);	
endfunction

function void do_print(uvm_printer printer);
	super.do_print(printer);
	
	printer.print_field("HRESETN",this.hresetn,1,UVM_BIN);
endfunction


endclass
