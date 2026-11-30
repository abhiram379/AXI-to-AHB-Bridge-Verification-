class axi_reset_agent_top extends uvm_env;
	`uvm_component_utils(axi_reset_agent_top)
	
axi_reset_agent_config axi_reset_agent_configh;
axi_reset_agent axi_reset_agenth;
env_config env_configh;

function new(string name = "axi_reset_agent_top", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//get env_config
	
	if(!uvm_config_db #(env_config)::get(this,"","env_config",env_configh))
		`uvm_fatal("CONFIG","cannot get env_config")
		
		if(env_configh.has_axi_reset_agent)
		
			begin
				//create and set axi_reset_agent_config
				
				//axi_reset_agent_configh = axi_reset_agent_config::type_id::create("axi_reset_agent_configh",this);
				
				axi_reset_agent_configh = env_configh.axi_reset_agent_configh;
				
				uvm_config_db #(axi_reset_agent_config)::set(this,"*","axi_reset_agent_config",axi_reset_agent_configh);
	
				//create axi_reset_agenth
				
				axi_reset_agenth = axi_reset_agent::type_id::create("axi_reset_agenth",this);
			end
			
endfunction

endclass

	
	
