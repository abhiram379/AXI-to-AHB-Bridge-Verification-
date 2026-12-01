class ahb_reset_agent_monitor extends uvm_monitor;
    `uvm_component_utils(ahb_reset_agent_monitor)

    ahb_reset_agent_config ahb_reset_agent_configh;

    virtual ahb_rst_if.AHB_RST_MON_MP vif;

    uvm_analysis_port #(ahb_reset_agent_xtn) ahb_reset_agent_monitor_port;

    function new(string name = "ahb_reset_agent_monitor", uvm_component parent);
        super.new(name,parent);

        ahb_reset_agent_monitor_port = new("ahb_reset_agent_monitor_port",this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db #(ahb_reset_agent_config)::get(this,"","ahb_reset_agent_config",ahb_reset_agent_configh))
            `uvm_fatal("CONFIG","Cannot get ahb_reset_agent_config")
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        vif = ahb_reset_agent_configh.vif;
    endfunction

    task run_phase(uvm_phase phase);
        forever
        begin
            collect_data();
        end
    endtask

    task collect_data();

        ahb_reset_agent_xtn xtn;

        xtn = ahb_reset_agent_xtn::type_id::create("xtn");

        @(vif.ahb_rst_mon_cb);

        xtn.hresetn = vif.ahb_rst_mon_cb.hresetn;

        ahb_reset_agent_monitor_port.write(xtn);

        `uvm_info(get_type_name(),$sformatf("AHB RESET MONITOR\n%s",xtn.sprint()),UVM_HIGH)

    endtask

endclass
