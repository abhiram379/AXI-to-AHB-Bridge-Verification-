class axi_reset_agent_sequnce extends uvm_sequence #(axi_reset_agent_xtn);
	`uvm_object_utils(axi_reset_agent_sequnce)
	
function new(string name = "axi_reset_agent_sequnce");
	super.new(name);
endfunction

endclass

class axi_reset_agent_sequence1 extends axi_reset_agent_sequnce;
	`uvm_object_utils(axi_reset_agent_sequence1)
	
	function new(string name = "axi_reset_agent_sequence1");
		super.new(name);
	endfunction
	
	task body();
		req = axi_reset_agent_xtn::type_id::create("req");
			start_item(req);
			//assert(req.randomize());
			
			if (!req.randomize())
    				`uvm_fatal("RAND", "Reset transaction randomization failed")
    				
			finish_item(req);
	endtask
endclass
