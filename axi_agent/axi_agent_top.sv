class axi_agent_top extends uvm_env;
	`uvm_component_utils(axi_agent_top)
	
axi_agent axi_agenth;
axi_agent_config axi_agent_configh;
env_config env_configh;

function new(string name = "axi_agent_top", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//get env config

	if(!uvm_config_db #(env_config)::get(this,"","env_config",env_configh))
			`uvm_fatal("CONFIG","Cannot get env_config")
			
	//set agent config
	
	if(env_configh.has_axi_agent)
	
		begin
		
			//axi_agent_configh = axi_agent_config::type_id::create("axi_agent_configh");
		
			axi_agent_configh = env_configh.axi_agent_configh;
			
			uvm_config_db #(axi_agent_config)::set(this,"*","axi_agent_config",axi_agent_configh);
			
			//create axi_agent
			axi_agenth = axi_agent::type_id::create("axi_agenth",this);
		end
endfunction

endclass
