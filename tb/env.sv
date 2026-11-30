class env extends uvm_env;
	`uvm_component_utils(env)
	
ahb_agent_top ahb_agent_toph;
axi_agent_top axi_agent_toph;
ahb_reset_agent_top ahb_reset_agent_toph;
axi_reset_agent_top axi_reset_agent_toph;
scoreboard sbh;
env_config env_configh;

function new(string name = "env",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);

    super.build_phase(phase);

    if(!uvm_config_db #(env_config)::get(this,"","env_config",env_configh))
        `uvm_fatal("CONFIG","Cannot get env_config")

    if(env_configh.has_axi_agent)
        axi_agent_toph = axi_agent_top::type_id::create("axi_agent_toph",this);

    if(env_configh.has_axi_reset_agent)
        axi_reset_agent_toph = axi_reset_agent_top::type_id::create("axi_reset_agent_toph",this);

    if(env_configh.has_ahb_agent)
        ahb_agent_toph = ahb_agent_top::type_id::create("ahb_agent_toph",this);

    if(env_configh.has_ahb_reset_agent)
        ahb_reset_agent_toph = ahb_reset_agent_top::type_id::create("ahb_reset_agent_toph",this);

    if(env_configh.has_scoreboard)
        sbh = scoreboard::type_id::create("sbh",this);

endfunction

function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect scoreboard

    if(env_configh.has_scoreboard)
    begin
        if(env_configh.has_ahb_agent)
            ahb_agent_toph.ahb_agenth.ahb_monitorh.monitor_port.connect(sbh.fifo_ahb.analysis_export);

        if(env_configh.has_axi_agent)
            axi_agent_toph.axi_agenth.axi_monitorh.axi_monitor_port.connect(sbh.fifo_axi.analysis_export);

        if(env_configh.has_ahb_reset_agent)
            		            					ahb_reset_agent_toph.ahb_reset_agenth.ahb_reset_agent_monitorh.ahb_reset_agent_monitor_port.connect(sbh.fifo_ahb_reset_agent.analysis_export);


        if(env_configh.has_axi_reset_agent)
            axi_reset_agent_toph.axi_reset_agenth.axi_reset_agent_monitorh.axi_reset_agent_monitor_port.connect(sbh.fifo_axi_reset_agent.analysis_export);
            
    end

endfunction


endclass

