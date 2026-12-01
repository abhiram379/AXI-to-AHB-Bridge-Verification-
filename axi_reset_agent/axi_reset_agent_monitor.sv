class axi_reset_agent_monitor extends uvm_monitor;
`uvm_component_utils(axi_reset_agent_monitor)

axi_reset_agent_config axi_reset_agent_configh;

virtual axi_rst_if.AXI_RST_MON_MP vif;

uvm_analysis_port #(axi_reset_agent_xtn) axi_reset_agent_monitor_port;

function new(string name = "axi_reset_agent_monitor", uvm_component parent);
    super.new(name,parent);

    axi_reset_agent_monitor_port = new("axi_reset_agent_monitor_port",this);
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if(!uvm_config_db #(axi_reset_agent_config)::get(this,"","axi_reset_agent_config",axi_reset_agent_configh))
        `uvm_fatal("CONFIG","Cannot get axi_reset_agent_config")
endfunction

function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    vif = axi_reset_agent_configh.vif;
endfunction

task run_phase(uvm_phase phase);
    forever
    begin
        collect_data();
    end
endtask

task collect_data();

    axi_reset_agent_xtn xtn;

    xtn = axi_reset_agent_xtn::type_id::create("xtn");

    @(vif.axi_rst_mon_cb);

    xtn.aresetn = vif.axi_rst_mon_cb.aresetn;

    axi_reset_agent_monitor_port.write(xtn);

    `uvm_info(get_type_name(),$sformatf("AXI RESET MONITOR\n%s",xtn.sprint()),UVM_HIGH)

endtask

endclass
