class ahb_agent extends uvm_agent;
	`uvm_component_utils(ahb_agent)
	
ahb_sequencer ahb_sequencerh;
ahb_driver ahb_driverh;
ahb_monitor ahb_monitorh;
ahb_agent_config ahb_agent_configh;

function new(string name = "ahb_agent", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//get ahb agent config
	if(!uvm_config_db #(ahb_agent_config)::get(this,"","ahb_agent_config",ahb_agent_configh))
		`uvm_fatal("CONFIG","cannot get ahb_agent_config")

	ahb_monitorh = ahb_monitor::type_id::create("ahb_monitorh",this);

	if(ahb_agent_configh.is_active == UVM_ACTIVE)
		begin
			ahb_driverh = ahb_driver::type_id::create("ahb_driverh",this);
			ahb_sequencerh = ahb_sequencer::type_id::create("ahb_sequencerh",this);
	
		end
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	
		if(ahb_agent_configh.is_active == UVM_ACTIVE)
			ahb_driverh.seq_item_port.connect(ahb_sequencerh.seq_item_export);
endfunction

endclass

