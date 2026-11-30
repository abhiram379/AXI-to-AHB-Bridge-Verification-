class ahb_sequence extends uvm_sequence #(ahb_xtn);
	`uvm_object_utils(ahb_sequence)
	env_config env_configh;
	
function new(string name = "ahb_sequence");
	super.new(name);
endfunction

endclass

class ahb_sequence1 extends ahb_sequence;
	`uvm_object_utils(ahb_sequence1)
	
	function new(string name = "ahb_sequence1");
		super.new(name);
	endfunction
	
	task body();
		req = ahb_xtn::type_id::create("req");
		
		if(!uvm_config_db#(env_config)::get(null,get_full_name(),"env_config",env_configh))
			`uvm_fatal("CONFIG","Cannot get env_config")
			
			//repeat((2*(env_configh.ahb_length.pop_front())))
			//repeat((2 * env_configh.ahb_length) + 2)
			repeat(2 * env_configh.ahb_length)

				begin
					start_item(req);
					assert(req.randomize() with {delay_cycles == 2;});
					finish_item(req);
				end
	endtask
	
endclass

class ahb_sequence2 extends ahb_sequence;
	`uvm_object_utils(ahb_sequence2)
	
	function new(string name = "ahb_sequence2");
		super.new(name);
	endfunction
	
	task body();
		req = ahb_xtn::type_id::create("req");
		
		if(!uvm_config_db#(env_config)::get(null,get_full_name(),"env_config",env_configh))
			`uvm_fatal("CONFIG","Cannot get env_config")

	//repeat((2*(env_configh.ahb_length.pop_front()))+2)
	repeat((2 * env_configh.ahb_length) + 2)
	begin
			start_item(req);
			assert(req.randomize() with {delay_cycles == 2; resp == 0;});
			finish_item(req);
		end
	endtask
	
endclass
			
	


