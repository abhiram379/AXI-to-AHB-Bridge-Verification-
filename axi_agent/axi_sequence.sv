class axi_sequence extends uvm_sequence #(axi_xtn);
	`uvm_object_utils(axi_sequence)
	
function new(string name = "axi_sequence");
	super.new(name);
endfunction

endclass

class axi_sequence1 extends axi_sequence;
	`uvm_object_utils(axi_sequence1)
	
	function new(string name = "axi_sequence1");
		super.new(name);
	endfunction
	
	task body();
		req = axi_xtn::type_id::create("req");
		
		start_item(req);
		
		//assert(req.randomize());
		
		if (!req.randomize())
			 begin
    				`uvm_fatal("RAND", "AXI transaction randomization failed")
			end
			$display("========== SEQUENCE RANDOMIZATION ==========");
			$display("AWLEN       = %0d", req.awlen);
			$display("AWVALID     = %0b", req.awvalid);
			$display("AWSIZE      = %0d", req.awsize);
			$display("AWBURST     = %0b", req.awburst);
			$display("WDATA SIZE  = %0d", req.wdata.size());
			$display("WSTRB SIZE  = %0d", req.wstrb.size());

			$display("ARLEN       = %0d", req.arlen);
			$display("ARVALID     = %0b", req.arvalid);
			$display("ARSIZE      = %0d", req.arsize);
			$display("ARBURST     = %0b", req.arburst);
			$display("============================================");
			
		//req.print();
		
		finish_item(req);
	endtask
	
endclass
	
