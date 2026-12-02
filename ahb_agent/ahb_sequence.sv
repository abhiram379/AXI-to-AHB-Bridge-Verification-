// =====================================================================
// AHB SEQUENCES
// Each item = the slave's response to ONE AHB transfer.
// These run FOREVER in the background (start them with fork..join_none),
// so the AHB side always has a response ready whenever the bridge asks.
// =====================================================================
class ahb_sequence extends uvm_sequence #(ahb_xtn);
	`uvm_object_utils(ahb_sequence)

	function new(string name = "ahb_sequence");
		super.new(name);
	endfunction
endclass


// ---------------------------------------------------------------------
// 1) Always OKAY, no wait states  (use this first)
// ---------------------------------------------------------------------
class ahb_sequence1 extends ahb_sequence;
	`uvm_object_utils(ahb_sequence1)

	function new(string name = "ahb_sequence1");
		super.new(name);
	endfunction

	task body();
		forever begin
			req = ahb_xtn::type_id::create("req");
			start_item(req);
			if(!req.randomize() with {resp == okay;})
				`uvm_fatal("RAND", "AHB randomization failed")
			finish_item(req);
		end
	endtask
endclass


// ---------------------------------------------------------------------
// 2) OKAY with 1-3 wait states
// ---------------------------------------------------------------------
class ahb_sequence2 extends ahb_sequence;
	`uvm_object_utils(ahb_sequence2)

	function new(string name = "ahb_sequence2");
		super.new(name);
	endfunction

	task body();
		forever begin
			req = ahb_xtn::type_id::create("req");
			start_item(req);
			if(!req.randomize() with {resp == okay_with_wait_state; delay_cycles inside {[1:3]};})
				`uvm_fatal("RAND", "AHB randomization failed")
			finish_item(req);
		end
	endtask
endclass


// ---------------------------------------------------------------------
// 3) Random mix: mostly OKAY, some wait states, rare ERROR
// ---------------------------------------------------------------------
class ahb_sequence3 extends ahb_sequence;
	`uvm_object_utils(ahb_sequence3)

	function new(string name = "ahb_sequence3");
		super.new(name);
	endfunction

	task body();
		forever begin
			req = ahb_xtn::type_id::create("req");
			start_item(req);
			if(!req.randomize() with {resp dist {okay := 6, okay_with_wait_state := 3, error := 1};})
				`uvm_fatal("RAND", "AHB randomization failed")
			finish_item(req);
		end
	endtask
endclass
