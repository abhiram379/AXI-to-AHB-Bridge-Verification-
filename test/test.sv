/*class test extends uvm_test;
	`uvm_component_utils(test)
	
env_config env_configh;

ahb_agent_config ahb_agent_configh []; 
axi_agent_config axi_agent_configh [];
axi_reset_agent_config axi_reset_agent_configh [];
ahb_reset_agent_config ahb_reset_agent_configh [];

env envh;

bit has_scoreboard = 1;
bit has_ahb_agent = 1;
bit has_axi_agent = 1;
bit has_ahb_reset_agent = 1;
bit has_axi_reset_agent = 1;

int no_of_ahb_agent = 1;
int no_of_axi_agent = 1;

int no_of_ahb_reset_agent = 1;
int no_of_axi_reset_agent = 1;

function new(string name = "test",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//create env config
	
	env_configh = env_config::type_id::create("env_config",this);
	
	env_configh.has_scoreboard = has_scoreboard; 
	
	env_configh.has_ahb_agent = has_ahb_agent;
	env_configh.has_axi_agent = has_axi_agent;
	
	env_configh.has_ahb_reset_agent = has_ahb_reset_agent;
	env_configh.has_axi_reset_agent = has_axi_reset_agent;
	
	env_configh.no_of_ahb_agent = no_of_ahb_agent;
	env_configh.no_of_axi_agent = no_of_axi_agent;

	env_configh.no_of_ahb_reset_agent = no_of_ahb_reset_agent;
	env_configh.no_of_axi_reset_agent = no_of_axi_reset_agent;
	
	
	//create ahb_agent_config
	
	// ahb_agent_configh = ahb_agent_config::type_id::create("ahb_agent_configh");
	 
	 if(has_ahb_agent)
	 	begin	
	 		env_configh.ahb_agent_configh = new[no_of_ahb_agent];
	 		
	 		foreach(env_configh.ahb_agent_configh[i])	
	 			begin
	 				env_configh.ahb_agent_configh[i] = ahb_agent_config::type_id::create($sformatf("ahb_agent_configh[%0d]",i));
	 			
	 				env_configh.ahb_agent_configh[i].is_active = UVM_ACTIVE;
	 				
	 				ahb_agent_configh[i] = 	env_configh.ahb_agent_configh[i];
	 			end
	 	end
	 	
	 	if(has_axi_agent)
	 	begin	
	 		env_configh.has_axi_agent_configh = new[no_of_axi_agent];
	 		
	 		foreach(env_configh.axi_agent_configh[i])	
	 			begin
	 				env_configh.axi_agent_configh[i] = axi_agent_config::type_id::create($sformatf("axi_agent_configh[%0d]",i));
	 			
	 				env_configh.axi_agent_configh[i].is_active = UVM_ACTIVE;
	 				
	 				axi_agent_configh[i] = 	env_configh.axi_agent_configh[i];
	 			end
	 	end
	 	
	 	if(has_ahb_reset_agent)
	 	begin	
	 		env_configh.ahb_reset_agent_configh = new[no_of_ahb_reset_agent];
	 		
	 		foreach(env_configh.ahb_reset_agent_configh[i])	
	 			begin
	 				env_configh.ahb_reset_agent_configh[i] = ahb_reset_agent_config::type_id::create($sformatf("ahb_reset_agent_configh[%0d]",i));
	 			
	 				env_configh.ahb_reset_agent_configh[i].is_active = UVM_ACTIVE;
	 				
	 				ahb_reset_agent_configh[i] = env_configh.ahb_reset_agent_configh[i];
	 			end
	 	end
	 	
	 	if(has_axi_reset_agent)
	 	begin	
	 		env_configh.axi_reset_agent_configh = new[no_of_axi_reset_agent];
	 		
	 		foreach(env_configh.axi_reset_agent_configh[i])	
	 			begin
	 				env_configh.axi_reset_agent_configh[i] = axi_reset_agent_config::type_id::create($sformatf("axi_reset_agent_configh[%0d]",i));
	 			
	 				env_configh.axi_reset_agent_configh[i].is_active = UVM_ACTIVE;
	 				
	 				axi_reset_agent_configh[i] = env_configh.axi_reset_agent_configh[i];
	 			end
	 	end
	
	//set env config
	
	uvm_config_db #(env_config)::set(this,"*","env_config",env_configh);
	
	//create env
	
	envh = env::type_id::create("envh",this);
	
endfunction

function void end_of_elaboration_phase(uvm_phase phase);
	super.end_of_elaboration_phase(phase);
		uvm_top.print_topology();
endfunction

endclass*/

class test extends uvm_test;
	`uvm_component_utils(test)
	
env_config env_configh;
env envh;
axi_agent_config axi_agent_configh;
ahb_agent_config ahb_agent_configh;
axi_reset_agent_config axi_reset_agent_configh;
ahb_reset_agent_config ahb_reset_agent_configh;

function new(string name = "test",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//create env config
	
	env_configh = env_config::type_id::create("env_config",this);
	
	//set env config
	
	uvm_config_db #(env_config)::set(this,"*","env_config",env_configh);
	
	//get virtual axi_if
	if(env_configh.has_axi_agent)
		begin
			axi_agent_configh = axi_agent_config::type_id::create("axi_agent_configh");
			if(!(uvm_config_db#(virtual axi_if)::get(this,"","axi_if",axi_agent_configh.vif1)))
			`uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")
			env_configh.axi_agent_configh = axi_agent_configh;
		end
		
	//get virtual axi_reset_if
	if(env_configh.has_axi_reset_agent)
		begin
			axi_reset_agent_configh = axi_reset_agent_config::type_id::create("axi_reset_agent_configh");
			if(!(uvm_config_db#(virtual axi_rst_if)::get(this,"","axi_rst_if",axi_reset_agent_configh.vif)))
			`uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")
			env_configh.axi_reset_agent_configh = axi_reset_agent_configh;
		end
		
	//get virtual ahb_if
	if(env_configh.has_ahb_agent)
		begin
			ahb_agent_configh = ahb_agent_config::type_id::create("ahb_agent_configh");
			if(!(uvm_config_db#(virtual ahb_if)::get(this,"","ahb_if",ahb_agent_configh.vif)))
			`uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")
			env_configh.ahb_agent_configh = ahb_agent_configh;
		end
		
			
	//get virtual ahb_reset_if
	if(env_configh.has_ahb_reset_agent)
		begin
			ahb_reset_agent_configh = ahb_reset_agent_config::type_id::create("ahb_reset_agent_configh");
			if(!(uvm_config_db#(virtual ahb_rst_if)::get(this,"","ahb_rst_if",ahb_reset_agent_configh.vif)))
			`uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")
			env_configh.ahb_reset_agent_configh = ahb_reset_agent_configh;
		end
		
		
	//create env
	
	envh = env::type_id::create("envh",this);
	
endfunction

function void end_of_elaboration_phase(uvm_phase phase);
	super.end_of_elaboration_phase(phase);
		uvm_top.print_topology();
endfunction

endclass

class test1 extends test;
	`uvm_component_utils(test1)
	
	axi_sequence1 axi_seqh1;
	axi_reset_agent_sequence1 axi_reset_seqh1;
	ahb_sequence1 ahb_seqh1;
	ahb_reset_agent_sequence1 ahb_reset_agent_seqh1;
	
	function new (string name = "test",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
	endfunction
	
	task run_phase(uvm_phase phase);
   		 super.run_phase(phase);

		    phase.raise_objection(this);

		    axi_seqh1 = axi_sequence1::type_id::create("axi_seqh1");
		    axi_reset_seqh1 = axi_reset_agent_sequence1::type_id::create("axi_reset_seqh1");
		    ahb_seqh1 = ahb_sequence1::type_id::create("ahb_seqh1");
		    ahb_reset_agent_seqh1 = ahb_reset_agent_sequence1::type_id::create("ahb_reset_agent_seqh1");

		    // Reset both interfaces first
		    fork
			axi_reset_seqh1.start(envh.axi_reset_agent_toph.axi_reset_agenth.axi_reset_agent_sequncerh);

			ahb_reset_agent_seqh1.start(envh.ahb_reset_agent_toph.ahb_reset_agenth.ahb_reset_agent_sequncerh);
		    join

		    // Start AXI traffic and AHB responses simultaneously
		    fork
			axi_seqh1.start(envh.axi_agent_toph.axi_agenth.axi_sequencerh);

			//ahb_seqh1.start(envh.ahb_agent_toph.ahb_agenth.ahb_sequencerh);
		    join

		    phase.drop_objection(this);

	endtask

endclass




