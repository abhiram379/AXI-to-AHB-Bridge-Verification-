class axi_reset_agent extends uvm_agent;
	`uvm_component_utils(axi_reset_agent)
	
 axi_reset_agent_sequncer axi_reset_agent_sequncerh;
 axi_reset_agent_driver axi_reset_agent_driverh;
 axi_reset_agent_monitor axi_reset_agent_monitorh;
 axi_reset_agent_config axi_reset_agent_configh;
 
function new(string name = "axi_reset_agent", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
		
		//get axi_reset_agent_config
		
		if(!uvm_config_db #(axi_reset_agent_config)::get(this,"","axi_reset_agent_config",axi_reset_agent_configh))
			`uvm_fatal("CONFIG","cannot get axi_reset_agent_config")
		
		axi_reset_agent_monitorh = axi_reset_agent_monitor::type_id::create("axi_reset_agent_monitorh",this);
		
		if(axi_reset_agent_configh.is_active == UVM_ACTIVE)
			begin
				axi_reset_agent_sequncerh = axi_reset_agent_sequncer::type_id::create("axi_reset_agent_sequncerh",this);
				axi_reset_agent_driverh = axi_reset_agent_driver::type_id::create("axi_reset_agent_driverh",this);
			end
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	
		if(axi_reset_agent_configh.is_active == UVM_ACTIVE)
		
			axi_reset_agent_driverh.seq_item_port.connect(axi_reset_agent_sequncerh.seq_item_export);
endfunction
	
endclass		



