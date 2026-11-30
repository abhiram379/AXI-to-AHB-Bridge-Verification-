class axi_agent extends uvm_agent;
	`uvm_component_utils(axi_agent)
	
axi_sequencer axi_sequencerh;
axi_driver axi_driverh;
axi_monitor axi_monitorh;
axi_agent_config axi_agent_configh;

function new(string name = "axi_agent", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	//get axi agent config
	if(!uvm_config_db #(axi_agent_config)::get(this,"","axi_agent_config",axi_agent_configh))
		`uvm_fatal("CONFIG","cannot get axi_agent_config")

	axi_monitorh = axi_monitor::type_id::create("axi_monitorh",this);

	if(axi_agent_configh.is_active == UVM_ACTIVE)
		begin
			axi_sequencerh = axi_sequencer::type_id::create("axi_sequencerh",this);
			axi_driverh = axi_driver::type_id::create("axi_driverh",this);

		end
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	
		if(axi_agent_configh.is_active == UVM_ACTIVE)
			axi_driverh.seq_item_port.connect(axi_sequencerh.seq_item_export);
endfunction
	
endclass
