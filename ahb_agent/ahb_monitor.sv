class ahb_monitor extends uvm_monitor;

    `uvm_component_utils(ahb_monitor)

    ahb_agent_config ahb_agent_configh;

    virtual ahb_if.AHB_MON_MP vif;

    uvm_analysis_port #(ahb_xtn) monitor_port;

    function new(string name = "ahb_monitor",
                 uvm_component parent);
        super.new(name,parent);
        monitor_port = new("monitor_port",this);
    endfunction


    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db #(ahb_agent_config)::get(
            this,"","ahb_agent_config",ahb_agent_configh))

            `uvm_fatal(get_type_name(),
                       "HAVE YOU SET AHB_CONFIGURATION ?")

    endfunction


    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        vif = ahb_agent_configh.vif;

    endfunction


    task run_phase(uvm_phase phase);

        super.run_phase(phase);

        forever
        begin
            $display("IN AHB_MONITOR==========BEFORE COLLECT DATA");

            collect_data();

            $display("IN AHB_MONITOR==========AFTER COLLECT DATA");
        end

    endtask


    task collect_data();

        ahb_xtn xtn;

        xtn = ahb_xtn::type_id::create("xtn");

        @(vif.ahb_mon_cb);

        wait(vif.ahb_mon_cb.hready == 1'b1 &&
             vif.ahb_mon_cb.htrans inside {2'b10,2'b11});

        $display("AHB ADDRESS PHASE ACCEPTED");

        xtn.haddr  = vif.ahb_mon_cb.haddr;
        xtn.htrans = vif.ahb_mon_cb.htrans;
        xtn.hburst = vif.ahb_mon_cb.hburst;
        xtn.hsize  = vif.ahb_mon_cb.hsize;
        xtn.hwrite = vif.ahb_mon_cb.hwrite;

        if(vif.ahb_mon_cb.hwrite == 1'b1)
        begin

            $display("AHB WRITE TRANSFER");

            @(vif.ahb_mon_cb);

            wait(vif.ahb_mon_cb.hready == 1'b1);

            xtn.hwdata = vif.ahb_mon_cb.hwdata;
            xtn.hready = vif.ahb_mon_cb.hready;
            xtn.hresp  = vif.ahb_mon_cb.hresp;

            monitor_port.write(xtn);

        end

        else
        begin

            $display("AHB READ TRANSFER");

            @(vif.ahb_mon_cb);

            wait(vif.ahb_mon_cb.hready == 1'b1);

            xtn.hrdata = vif.ahb_mon_cb.hrdata;
            xtn.hready = vif.ahb_mon_cb.hready;
            xtn.hresp  = vif.ahb_mon_cb.hresp;

            monitor_port.write(xtn);

        end

        `uvm_info("AHB_SLAVE_MONITOR",
                  $sformatf("FROM AHB_MONITOR\n%s",
                  xtn.sprint()),UVM_LOW);

    endtask

endclass
