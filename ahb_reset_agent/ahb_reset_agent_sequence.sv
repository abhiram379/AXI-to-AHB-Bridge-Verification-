class ahb_reset_agent_sequence extends uvm_sequence #(ahb_reset_agent_xtn);
	`uvm_object_utils(ahb_reset_agent_sequence)
	
function new(string name = "ahb_reset_agent_sequence");
	super.new(name);
endfunction

endclass

class ahb_reset_agent_sequence1 extends ahb_reset_agent_sequence;
	`uvm_object_utils(ahb_reset_agent_sequence1)
	
	function new(string name = "ahb_reset_agent_sequence1");
		super.new(name);
	endfunction
	
	task body();
		req = ahb_reset_agent_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize());
		//req.print();
		finish_item(req);
	endtask
	
endclass
