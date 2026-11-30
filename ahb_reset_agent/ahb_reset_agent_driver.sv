class ahb_reset_agent_driver extends uvm_driver #(ahb_reset_agent_xtn);
    `uvm_component_utils(ahb_reset_agent_driver)

    ahb_reset_agent_config ahb_reset_agent_configh;

    virtual ahb_rst_if.AHB_RST_DRV_MP vif;

    function new(string name = "ahb_reset_agent_driver",uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(!uvm_config_db#(ahb_reset_agent_config)::get(this,"","ahb_reset_agent_config",ahb_reset_agent_configh))
            `uvm_fatal("CONFIG","Cannot get ahb_reset_agent_config")
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        vif = ahb_reset_agent_configh.vif;
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            seq_item_port.get_next_item(req);
            send_to_dut(req);
            seq_item_port.item_done();
        end
    endtask

    task send_to_dut(ahb_reset_agent_xtn xtn);

        `uvm_info(get_full_name(),"AHB RESET ASSERTED",UVM_LOW);

        @(vif.ahb_rst_drv_cb);
        vif.ahb_rst_drv_cb.hresetn <= 1'b0;

        repeat(5)
            @(vif.ahb_rst_drv_cb);

        vif.ahb_rst_drv_cb.hresetn <= 1'b1;

        @(vif.ahb_rst_drv_cb);

        `uvm_info(get_full_name(),"AHB RESET DEASSERTED",UVM_LOW);

    endtask

endclass
