class ahb_reset_agent extends uvm_agent;
	`uvm_component_utils(ahb_reset_agent)
	
 ahb_reset_agent_sequncer ahb_reset_agent_sequncerh;
 ahb_reset_agent_driver ahb_reset_agent_driverh;
 ahb_reset_agent_monitor ahb_reset_agent_monitorh;
 ahb_reset_agent_config ahb_reset_agent_configh;
 
function new(string name = "ahb_reset_agent", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
		
		//get ahb_reset_agent_config
		
		if(!uvm_config_db #(ahb_reset_agent_config)::get(this,"","ahb_reset_agent_config",ahb_reset_agent_configh))
			`uvm_fatal("CONFIG","cannot get ahb_reset_agent_config")
		
		ahb_reset_agent_monitorh = ahb_reset_agent_monitor::type_id::create("ahb_reset_agent_monitorh",this);
		
		if(ahb_reset_agent_configh.is_active == UVM_ACTIVE)
			begin
				ahb_reset_agent_sequncerh = ahb_reset_agent_sequncer::type_id::create("ahb_reset_agent_sequncerh",this);
				ahb_reset_agent_driverh = ahb_reset_agent_driver::type_id::create("ahb_reset_agent_driverh",this);
			end
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	
		if(ahb_reset_agent_configh.is_active == UVM_ACTIVE)
		
			ahb_reset_agent_driverh.seq_item_port.connect(ahb_reset_agent_sequncerh.seq_item_export);
endfunction
	
endclass		



