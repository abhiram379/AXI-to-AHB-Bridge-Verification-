class ahb_agent_top extends uvm_env;

    `uvm_component_utils(ahb_agent_top)

    ahb_agent ahb_agenth;
    ahb_agent_config ahb_agent_configh;
    env_config env_configh;

    function new(string name = "ahb_agent_top",
                 uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db #(env_config)::get(this,"","env_config",env_configh))
            `uvm_fatal("CONFIG","Cannot get env_config")

        if(env_configh.has_ahb_agent)
        begin

            ahb_agent_configh = env_configh.ahb_agent_configh;

            uvm_config_db #(ahb_agent_config)::set(this,"*","ahb_agent_config",ahb_agent_configh);            
            
            ahb_agenth = ahb_agent::type_id::create("ahb_agenth",this);
                
        end

    endfunction

endclass
