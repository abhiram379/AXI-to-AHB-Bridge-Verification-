```systemverilog
//---------------------------- BASE TEST --------------------------------//

class test extends uvm_test;

    `uvm_component_utils(test)

    env_config env_configh;
    env envh;

    axi_agent_config axi_agent_configh;
    ahb_agent_config ahb_agent_configh;

    axi_reset_agent_config axi_reset_agent_configh;
    ahb_reset_agent_config ahb_reset_agent_configh;


    function new(string name = "test", uvm_component parent);
        super.new(name, parent);
    endfunction


    //------------------------ BUILD PHASE -----------------------------//

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        // Create environment configuration

        env_configh = env_config::type_id::create("env_config", this);

        // Set environment configuration

        uvm_config_db #(env_config)::set(this, "*", "env_config", env_configh);


        // Get virtual AXI interface

        if(env_configh.has_axi_agent)
        begin
            axi_agent_configh = axi_agent_config::type_id::create("axi_agent_configh");

            if(!(uvm_config_db#(virtual axi_if)::get(this, "", "axi_if", axi_agent_configh.vif1)))
                `uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")

            env_configh.axi_agent_configh = axi_agent_configh;
        end


        // Get virtual AXI reset interface

        if(env_configh.has_axi_reset_agent)
        begin
            axi_reset_agent_configh = axi_reset_agent_config::type_id::create("axi_reset_agent_configh");

            if(!(uvm_config_db#(virtual axi_rst_if)::get(this, "", "axi_rst_if", axi_reset_agent_configh.vif)))
                `uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")

            env_configh.axi_reset_agent_configh = axi_reset_agent_configh;
        end


        // Get virtual AHB interface

        if(env_configh.has_ahb_agent)
        begin
            ahb_agent_configh = ahb_agent_config::type_id::create("ahb_agent_configh");

            if(!(uvm_config_db#(virtual ahb_if)::get(this, "", "ahb_if", ahb_agent_configh.vif)))
                `uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")

            env_configh.ahb_agent_configh = ahb_agent_configh;
        end


        // Get virtual AHB reset interface

        if(env_configh.has_ahb_reset_agent)
        begin
            ahb_reset_agent_configh = ahb_reset_agent_config::type_id::create("ahb_reset_agent_configh");

            if(!(uvm_config_db#(virtual ahb_rst_if)::get(this, "", "ahb_rst_if", ahb_reset_agent_configh.vif)))
                `uvm_fatal("VIF", "Failed to get virtual interface from uvm_config_db")

            env_configh.ahb_reset_agent_configh = ahb_reset_agent_configh;
        end


        // Create environment

        envh = env::type_id::create("envh", this);

    endfunction


    //-------------------- END OF ELABORATION --------------------------//

    function void end_of_elaboration_phase(uvm_phase phase);

        super.end_of_elaboration_phase(phase);

        uvm_top.print_topology();

    endfunction

endclass



//---------------------------- TEST 1 ----------------------------------//

class test1 extends test;

    `uvm_component_utils(test1)


    // AXI extended sequence handle

    axi_fixed_write_sequence axi_seqh1;

    // Reset and AHB sequence handles

    axi_reset_agent_sequence1 axi_reset_seqh1;

    ahb_sequence1 ahb_seqh1;

    ahb_reset_agent_sequence1 ahb_reset_agent_seqh1;


    function new(string name = "test1", uvm_component parent);
        super.new(name, parent);
    endfunction


    //------------------------ BUILD PHASE -----------------------------//

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

    endfunction


    //------------------------- RUN PHASE ------------------------------//

    task run_phase(uvm_phase phase);

        super.run_phase(phase);

        phase.raise_objection(this);


        // Create sequences

        axi_seqh1 = axi_fixed_write_sequence::type_id::create("axi_seqh1");

        axi_reset_seqh1 = axi_reset_agent_sequence1::type_id::create("axi_reset_seqh1");

        ahb_seqh1 = ahb_sequence1::type_id::create("ahb_seqh1");

        ahb_reset_agent_seqh1 = ahb_reset_agent_sequence1::type_id::create("ahb_reset_agent_seqh1");


        // Reset both interfaces first

        fork

            axi_reset_seqh1.start(envh.axi_reset_agent_toph.axi_reset_agenth.axi_reset_agent_sequncerh);

            ahb_reset_agent_seqh1.start(envh.ahb_reset_agent_toph.ahb_reset_agenth.ahb_reset_agent_sequncerh);

        join


        // Start AXI Fixed Write and AHB sequences simultaneously

        fork

            axi_seqh1.start(envh.axi_agent_toph.axi_agenth.axi_sequencerh);

            ahb_seqh1.start(envh.ahb_agent_toph.ahb_agenth.ahb_sequencerh);

        join


        phase.drop_objection(this);

    endtask

endclass
```
