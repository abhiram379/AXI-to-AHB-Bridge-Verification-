/*class env_config extends uvm_object;
	`uvm_object_utils(env_config)
	
//apb agent and spi agent configuration handles

ahb_agent_config ahb_agent_configh [];
axi_agent_config axi_agent_configh [];
axi_reset_agent_config axi_reset_agent_configh [];
ahb_reset_agent_config ahb_reset_agent_configh [];

bit has_scoreboard = 1;
bit has_ahb_agent = 1;
bit has_axi_agent = 1;
bit has_ahb_reset_agent = 1;
bit has_axi_reset_agent = 1;

int no_of_ahb_agent = 1;
int no_of_axi_agent = 1;

int no_of_ahb_reset_agent = 1;
int no_of_axi_reset_agent = 1;

function new(string name = "env_config");
	super.new(name);
endfunction

endclass*/

class env_config extends uvm_object;
	`uvm_object_utils(env_config)
	
//apb agent and spi agent configuration handles

ahb_agent_config ahb_agent_configh;
axi_agent_config axi_agent_configh;
axi_reset_agent_config axi_reset_agent_configh;
ahb_reset_agent_config ahb_reset_agent_configh;

bit has_scoreboard = 0;
bit has_ahb_agent = 1;
bit has_axi_agent = 1;
bit has_ahb_reset_agent = 1;
bit has_axi_reset_agent = 1;

int ahb_length = 1;

function new(string name = "env_config");
	super.new(name);
endfunction

endclass
