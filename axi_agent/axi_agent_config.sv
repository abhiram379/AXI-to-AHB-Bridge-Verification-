class axi_agent_config extends uvm_object;
	`uvm_object_utils(axi_agent_config)
	
//createing handle for axi_if
virtual axi_if vif1;

uvm_active_passive_enum is_active = UVM_ACTIVE;

function new(string name = "axi_agent_config");
 	super.new(name);
 endfunction
 
 endclass
