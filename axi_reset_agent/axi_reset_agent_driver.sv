class axi_reset_agent_driver extends uvm_driver #(axi_reset_agent_xtn);
    `uvm_component_utils(axi_reset_agent_driver)

    axi_reset_agent_config axi_reset_agent_configh;

    virtual axi_rst_if.AXI_RST_DRV_MP vif;

    function new(string name = "axi_reset_agent_driver", uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db#(axi_reset_agent_config)::get(this,"","axi_reset_agent_config",axi_reset_agent_configh))
            `uvm_fatal("CONFIG","cannot get axi_reset_agent_config")
    endfunction

    function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (axi_reset_agent_configh.vif == null)
        `uvm_fatal("VIF", "AXI reset virtual interface is NULL")

    vif = axi_reset_agent_configh.vif;
endfunction

    task run_phase(uvm_phase phase);
        forever
        begin
            seq_item_port.get_next_item(req);
            send_to_dut(req);
            seq_item_port.item_done();
        end
    endtask

    task send_to_dut(axi_reset_agent_xtn xtn);

        `uvm_info(get_full_name(),"AXI RESET ASSERTED",UVM_LOW);

        @(vif.axi_rst_drv_cb);
        vif.axi_rst_drv_cb.aresetn <= 1'b0;

        repeat(5)
            @(vif.axi_rst_drv_cb);

        vif.axi_rst_drv_cb.aresetn <= 1'b1;

        @(vif.axi_rst_drv_cb);

        `uvm_info(get_full_name(),"AXI RESET DEASSERTED",UVM_LOW);

    endtask

endclass
