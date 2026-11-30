class ahb_reset_agent_top extends uvm_env;
	`uvm_component_utils(ahb_reset_agent_top)
	
ahb_reset_agent_config ahb_reset_agent_configh;
ahb_reset_agent ahb_reset_agenth;
env_config env_configh;

function new(string name = "ahb_reset_agent_top", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//get env_config
	
	if(!uvm_config_db #(env_config)::get(this,"","env_config",env_configh))
		`uvm_fatal("CONFIG","cannot get env_config")
		
		if(env_configh.has_ahb_reset_agent)
			begin
				
				//create and set ahb_reset_agent_config
				
				//ahb_reset_agent_configh = ahb_reset_agent_config::type_id::create("ahb_reset_agent_configh");
				
				ahb_reset_agent_configh = env_configh.ahb_reset_agent_configh;
				
				uvm_config_db #(ahb_reset_agent_config)::set(this,"*","ahb_reset_agent_config",ahb_reset_agent_configh);
	
				//create ahb_reset_agenth
				
				ahb_reset_agenth = ahb_reset_agent::type_id::create("ahb_reset_agenth",this);
			end
			
endfunction

endclass

	
	
