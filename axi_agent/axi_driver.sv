/*class axi_driver extends uvm_driver #(axi_xtn);

    `uvm_component_utils(axi_driver)

    axi_agent_config axi_agent_configh;

    virtual axi_if.AXI_DRV_MP vif;

    axi_xtn xtn;

    // Queues retained from your institute-provided structure
    axi_xtn q1[$], q2[$], q3[$], q4[$], q5[$];


    // Semaphore declarations retained
    semaphore sem1 = new();     // AW -> W dependency
    semaphore sem2 = new();     // W -> B dependency

    semaphore sem3 = new(1);   // AW channel
    semaphore sem4 = new(1);   // W channel
    semaphore sem5 = new(1);   // B channel

    semaphore sem6 = new();     // AR -> R dependency

    semaphore sem7 = new(1);   // AR channel
    semaphore sem8 = new(1);   // R channel


    // ------------------------------------------------
    // CONSTRUCTOR
    // ------------------------------------------------

    function new(string name = "axi_driver",
                 uvm_component parent);

        super.new(name, parent);

    endfunction


    // ------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db#(axi_agent_config)::get(
            this, "", "axi_agent_config", axi_agent_configh))

            `uvm_fatal("CONFIG", "Cannot get axi_agent_config")

    endfunction


    // ------------------------------------------------
    // CONNECT PHASE
    // ------------------------------------------------

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        vif = axi_agent_configh.vif1;

    endfunction


    // ------------------------------------------------
    // RUN PHASE
    // ------------------------------------------------

    task run_phase(uvm_phase phase);

        // CORRECTION 1:
        // Initialize AXI master control outputs to avoid X values.
        // Reset is controlled by the separate reset agent.

        vif.axi_drv_cb.awvalid <= 1'b0;
        vif.axi_drv_cb.wvalid  <= 1'b0;
        vif.axi_drv_cb.wlast   <= 1'b0;
        vif.axi_drv_cb.bready  <= 1'b0;

        vif.axi_drv_cb.arvalid <= 1'b0;
        vif.axi_drv_cb.rready  <= 1'b0;


        forever begin

            seq_item_port.get_next_item(req);

            send_to_dut(req);

            seq_item_port.item_done();

        end

    endtask


    // ------------------------------------------------
    // SEND TO DUT
    // ------------------------------------------------

    task send_to_dut(axi_xtn xtn);

        `uvm_info(get_full_name(),
                  $sformatf("FROM AXI DRIVER\n%s", xtn.sprint()),
                  UVM_LOW)


        // CORRECTION 2:
        // Previously, the same transaction was pushed into
        // all five queues for every transaction.
        //
        // Now, push into write queues only when AWVALID = 1.
        // Push into read queues only when ARVALID = 1.
        //
        // This prevents unused channel tasks from waiting
        // indefinitely for READY or VALID signals.

        if(xtn.awvalid == 1'b1) begin

            q1.push_back(xtn);
            q2.push_back(xtn);
            q3.push_back(xtn);

        end


        if(xtn.arvalid == 1'b1) begin

            q4.push_back(xtn);
            q5.push_back(xtn);

        end


        // CORRECTION 3:
        // Keep your original fork...join architecture
        // and all semaphore dependencies.
        //
        // Each branch checks whether its operation is requested.
        // Unused branches exit immediately.

        fork

            // ----------------------------------------
            // WRITE ADDRESS CHANNEL
            // ----------------------------------------

            begin

                if(xtn.awvalid == 1'b1) begin

                    sem3.get(1);

                    write_address_channel(q1.pop_front());

                    sem1.put(1);

                    sem3.put(1);

                end

            end


            // ----------------------------------------
            // WRITE DATA CHANNEL
            // ----------------------------------------

            begin

                if(xtn.awvalid == 1'b1) begin

                    sem4.get(1);

                    // Wait until AW channel completes
                    sem1.get(1);

                    write_data_channel(q2.pop_front());

                    // Allow B response channel to start
                    sem2.put(1);

                    sem4.put(1);

                end

            end


            // ----------------------------------------
            // WRITE RESPONSE CHANNEL
            // ----------------------------------------

            begin

                if(xtn.awvalid == 1'b1) begin

                    sem5.get(1);

                    // Wait until W channel completes
                    sem2.get(1);

                    write_response_channel(q3.pop_front());

                    sem5.put(1);

                end

            end


            // ----------------------------------------
            // READ ADDRESS CHANNEL
            // ----------------------------------------

            begin

                if(xtn.arvalid == 1'b1) begin

                    sem7.get(1);

                    read_address_channel(q4.pop_front());

                    // Allow read-data channel to start
                    sem6.put(1);

                    sem7.put(1);

                end

            end


            // ----------------------------------------
            // READ DATA CHANNEL
            // ----------------------------------------

            begin

                if(xtn.arvalid == 1'b1) begin

                    sem8.get(1);

                    // Wait until AR channel completes
                    sem6.get(1);

                    read_data_channel(q5.pop_front());

                    sem8.put(1);

                end

            end

        // CORRECTION 4:
        // Retain join.
        // send_to_dut completes only after all requested
        // channel operations have completed.

        join

    endtask



    // ------------------------------------------------
    // WRITE ADDRESS CHANNEL
    // ------------------------------------------------

    task write_address_channel(axi_xtn xtn);

        @(vif.axi_drv_cb);

        // Drive write address signals

        vif.axi_drv_cb.awvalid <= 1'b1;

        vif.axi_drv_cb.awid    <= xtn.awid;
        vif.axi_drv_cb.awaddr  <= xtn.awaddr;
        vif.axi_drv_cb.awlen   <= xtn.awlen;
        vif.axi_drv_cb.awsize  <= xtn.awsize;
        vif.axi_drv_cb.awburst <= xtn.awburst;


        // CORRECTION 5:
        // Previously you used wait(awready).
        //
        // Now wait for AWREADY at a clocking-block event.
        // AWVALID remains HIGH until the address handshake.

        do begin

            @(vif.axi_drv_cb);

        end
        while(vif.axi_drv_cb.awready !== 1'b1);


        // AW handshake completed

        vif.axi_drv_cb.awvalid <= 1'b0;


        repeat(xtn.delay_cycles)
            @(vif.axi_drv_cb);


    endtask



    // ------------------------------------------------
    // WRITE DATA CHANNEL
    // ------------------------------------------------

    task write_data_channel(axi_xtn xtn);


        // CORRECTION 6:
        // Check that WDATA array contains AWLEN + 1 beats.

        if(xtn.wdata.size() != (xtn.awlen + 1)) begin

            `uvm_fatal("AXI_DRIVER",
                       "WDATA size must be AWLEN + 1")

        end


        // CORRECTION 7:
        // Check that WSTRB array also contains AWLEN + 1 beats.

        if(xtn.wstrb.size() != (xtn.awlen + 1)) begin

            `uvm_fatal("AXI_DRIVER",
                       "WSTRB size must be AWLEN + 1")

        end


        foreach(xtn.wdata[i]) begin

            @(vif.axi_drv_cb);

            vif.axi_drv_cb.wvalid <= 1'b1;

            vif.axi_drv_cb.wid    <= xtn.wid;

            vif.axi_drv_cb.wdata  <= xtn.wdata[i];

            vif.axi_drv_cb.wstrb  <= xtn.wstrb[i];


            // CORRECTION 8:
            // WLAST must be HIGH only on the final beat.
            // AWLEN is zero-based.

            if(i == xtn.awlen)

                vif.axi_drv_cb.wlast <= 1'b1;

            else

                vif.axi_drv_cb.wlast <= 1'b0;


            // CORRECTION 9:
            // Wait for clocked WVALID && WREADY handshake.
            // Keep WVALID HIGH until WREADY becomes HIGH.

            do begin

                @(vif.axi_drv_cb);

            end
            while(vif.axi_drv_cb.wready !== 1'b1);


            // Current data beat accepted

            vif.axi_drv_cb.wvalid <= 1'b0;

            vif.axi_drv_cb.wlast <= 1'b0;


            repeat(xtn.delay_cycles)
                @(vif.axi_drv_cb);


        end

    endtask



    // ------------------------------------------------
    // WRITE RESPONSE CHANNEL
    // ------------------------------------------------

    task write_response_channel(axi_xtn xtn);

        @(vif.axi_drv_cb);

        vif.axi_drv_cb.bready <= 1'b1;


        // CORRECTION 10:
        // Wait for BVALID at a clocking-block event.
        // BREADY remains HIGH until response arrives.

        do begin

            @(vif.axi_drv_cb);

        end
        while(vif.axi_drv_cb.bvalid !== 1'b1);


        // B response handshake completed

        vif.axi_drv_cb.bready <= 1'b0;


        repeat(xtn.delay_cycles)
            @(vif.axi_drv_cb);


    endtask



    // ------------------------------------------------
    // READ ADDRESS CHANNEL
    // ------------------------------------------------

    task read_address_channel(axi_xtn xtn);

        @(vif.axi_drv_cb);

        vif.axi_drv_cb.arvalid <= 1'b1;

        vif.axi_drv_cb.arid    <= xtn.arid;
        vif.axi_drv_cb.araddr  <= xtn.araddr;
        vif.axi_drv_cb.arlen   <= xtn.arlen;
        vif.axi_drv_cb.arsize  <= xtn.arsize;
        vif.axi_drv_cb.arburst <= xtn.arburst;


        // CORRECTION 11:
        // Reset assignment is intentionally not performed.
        // Your separate AXI reset agent controls aresetn.

        // vif.axi_drv_cb.aresetn <= xtn.aresetn;


        // CORRECTION 12:
        // Wait for clocked ARVALID && ARREADY handshake.

        do begin

            @(vif.axi_drv_cb);

        end
        while(vif.axi_drv_cb.arready !== 1'b1);


        // AR handshake completed

        vif.axi_drv_cb.arvalid <= 1'b0;


        repeat(xtn.delay_cycles)
            @(vif.axi_drv_cb);


    endtask



    // ------------------------------------------------
    // READ DATA CHANNEL
    // ------------------------------------------------

    task read_data_channel(axi_xtn xtn);

        // CORRECTION 13:
        // ARLEN is zero-based.
        // Total read beats = ARLEN + 1.

        for(int i = 0; i <= xtn.arlen; i++) begin

            @(vif.axi_drv_cb);

            vif.axi_drv_cb.rready <= 1'b1;


            // CORRECTION 14:
            // Hold RREADY HIGH until RVALID is sampled HIGH.
            // This completes one R-channel handshake.

            do begin

                @(vif.axi_drv_cb);

            end
            while(vif.axi_drv_cb.rvalid !== 1'b1);


            // CORRECTION 15:
            // Check RLAST on every beat.
            // RLAST must be HIGH only on the final beat.

            if(i == xtn.arlen) begin

                if(vif.axi_drv_cb.rlast !== 1'b1)

                    `uvm_error("AXI_DRIVER",
                               "RLAST should be HIGH on final beat")

            end
            else begin

                if(vif.axi_drv_cb.rlast !== 1'b0)

                    `uvm_error("AXI_DRIVER",
                               "RLAST should be LOW before final beat")

            end


            // Current read beat accepted

            vif.axi_drv_cb.rready <= 1'b0;


            repeat(xtn.delay_cycles)
                @(vif.axi_drv_cb);


        end

    endtask


endclass*/	
	

class axi_driver extends uvm_driver #(axi_xtn);

    `uvm_component_utils(axi_driver)

    axi_agent_config axi_agent_configh;

    virtual axi_if.AXI_DRV_MP vif;

    axi_xtn xtn;

    // ------------------------------------------------
    // FIVE QUEUES - RETAINED FROM YOUR ORIGINAL CODE
    // ------------------------------------------------

    axi_xtn q1[$], q2[$], q3[$], q4[$], q5[$];


    // ------------------------------------------------
    // EIGHT SEMAPHORES - RETAINED FROM YOUR ORIGINAL CODE
    // ------------------------------------------------

    semaphore sem1 = new(0);  // AW to W dependency
    semaphore sem2 = new(0);  // W to B dependency

    semaphore sem3 = new(1);  // Write address channel
    semaphore sem4 = new(1);  // Write data channel
    semaphore sem5 = new(1);  // Write response channel

    semaphore sem6 = new(0);  // AR to R dependency

    semaphore sem7 = new(1);  // Read address channel
    semaphore sem8 = new(1);  // Read data channel


    // ------------------------------------------------
    // CONSTRUCTOR
    // ------------------------------------------------

    function new(string name = "axi_driver",
                 uvm_component parent = null);

        super.new(name, parent);

    endfunction


    // ------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if(!uvm_config_db #(axi_agent_config)::get(
             this, "", "axi_agent_config", axi_agent_configh))

            `uvm_fatal("CONFIG",
                       "Cannot get axi_agent_config")

    endfunction


    // ------------------------------------------------
    // CONNECT PHASE
    // ------------------------------------------------

    function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);

        vif = axi_agent_configh.vif1;

        if(vif == null)
            `uvm_fatal("VIF", "AXI virtual interface is NULL")

    endfunction


    // ------------------------------------------------
    // RUN PHASE
    // ------------------------------------------------

    task run_phase(uvm_phase phase);

        // Initialize AXI driver outputs.
        // IMPORTANT: Do not drive aresetn here.
        // Your separate reset agent owns the reset.

        vif.axi_drv_cb.awvalid <= 1'b0;
        vif.axi_drv_cb.awid    <= '0;
        vif.axi_drv_cb.awaddr  <= '0;
        vif.axi_drv_cb.awlen   <= '0;
        vif.axi_drv_cb.awsize  <= '0;
        vif.axi_drv_cb.awburst <= '0;

        vif.axi_drv_cb.wvalid  <= 1'b0;
        vif.axi_drv_cb.wid     <= '0;
        vif.axi_drv_cb.wdata   <= '0;
        vif.axi_drv_cb.wstrb   <= '0;
        vif.axi_drv_cb.wlast   <= 1'b0;

        vif.axi_drv_cb.bready  <= 1'b0;

        vif.axi_drv_cb.arvalid <= 1'b0;
        vif.axi_drv_cb.arid    <= '0;
        vif.axi_drv_cb.araddr  <= '0;
        vif.axi_drv_cb.arlen   <= '0;
        vif.axi_drv_cb.arsize  <= '0;
        vif.axi_drv_cb.arburst <= '0;

        vif.axi_drv_cb.rready  <= 1'b0;


        // Wait for the first clocking event before
        // beginning transaction processing.

        @(vif.axi_drv_cb);


        forever begin

            seq_item_port.get_next_item(req);

            send_to_dut(req);

            seq_item_port.item_done();

        end

    endtask


    // ------------------------------------------------
    // SEND TO DUT
    // ------------------------------------------------

    task send_to_dut(axi_xtn xtn);

        `uvm_info(get_type_name(),
                  $sformatf("AXI transaction:\n%s",
                            xtn.sprint()),
                  UVM_MEDIUM)


        // Check that the write-data arrays match AWLEN.

        if(xtn.awvalid == 1'b1) begin

            if(xtn.wdata.size() != (xtn.awlen + 1))
                `uvm_fatal("AXI_DRIVER",
                           "WDATA size does not match AWLEN")

            if(xtn.wstrb.size() != (xtn.awlen + 1))
                `uvm_fatal("AXI_DRIVER",
                           "WSTRB size does not match AWLEN")

            // Store the same transaction handle in write queues.

            q1.push_back(xtn);
            q2.push_back(xtn);
            q3.push_back(xtn);

        end


        // Store read transaction in read queues.

        if(xtn.arvalid == 1'b1) begin

            q4.push_back(xtn);
            q5.push_back(xtn);

        end


        // Run all applicable AXI channels concurrently.

        fork

            // ----------------------------------------
            // WRITE ADDRESS CHANNEL
            // ----------------------------------------

            begin

                if(xtn.awvalid == 1'b1) begin

                    sem3.get(1);

                    write_address_channel(q1.pop_front());

                    sem1.put(1);

                    sem3.put(1);

                end

            end


            // ----------------------------------------
            // WRITE DATA CHANNEL
            // ----------------------------------------

            begin

                if(xtn.awvalid == 1'b1) begin

                    sem4.get(1);

                    sem1.get(1);

                    write_data_channel(q2.pop_front());

                    sem2.put(1);

                    sem4.put(1);

                end

            end


            // ----------------------------------------
            // WRITE RESPONSE CHANNEL
            // ----------------------------------------

            begin

                if(xtn.awvalid == 1'b1) begin

                    sem5.get(1);

                    sem2.get(1);

                    write_response_channel(q3.pop_front());

                    sem5.put(1);

                end

            end


            // ----------------------------------------
            // READ ADDRESS CHANNEL
            // ----------------------------------------

            begin

                if(xtn.arvalid == 1'b1) begin

                    sem7.get(1);

                    read_address_channel(q4.pop_front());

                    sem6.put(1);

                    sem7.put(1);

                end

            end


            // ----------------------------------------
            // READ DATA CHANNEL
            // ----------------------------------------

            begin

                if(xtn.arvalid == 1'b1) begin

                    sem8.get(1);

                    sem6.get(1);

                    read_data_channel(q5.pop_front());

                    sem8.put(1);

                end

            end

        join

    endtask


    // ------------------------------------------------
    // WRITE ADDRESS CHANNEL
    // ------------------------------------------------

    task write_address_channel(axi_xtn xtn);

        `uvm_info(get_type_name(),
                  "Entered WRITE ADDRESS CHANNEL",
                  UVM_LOW)

        @(vif.axi_drv_cb);

        // Drive address and control information.

        vif.axi_drv_cb.awvalid <= 1'b1;

        vif.axi_drv_cb.awid    <= xtn.awid;
        vif.axi_drv_cb.awaddr  <= xtn.awaddr;
        vif.axi_drv_cb.awlen   <= xtn.awlen;
        vif.axi_drv_cb.awsize  <= xtn.awsize;
        vif.axi_drv_cb.awburst <= xtn.awburst;


        // Wait until AWREADY is sampled high.

        do begin

            @(vif.axi_drv_cb);

        end
        while(vif.axi_drv_cb.awready !== 1'b1);
`uvm_info("AXI_DRV_DBG", $sformatf("AW handshake DONE @ %0t  awaddr=%0h", $time, xtn.awaddr), UVM_LOW)

        // Address handshake completed.

        vif.axi_drv_cb.awvalid <= 1'b0;

        repeat(xtn.delay_cycles)
            @(vif.axi_drv_cb);


    endtask


    // ------------------------------------------------
    // WRITE DATA CHANNEL
    // ------------------------------------------------

    task write_data_channel(axi_xtn xtn);

        `uvm_info(get_type_name(),
                  "Entered WRITE DATA CHANNEL",
                  UVM_LOW)

        foreach(xtn.wdata[i]) begin

            @(vif.axi_drv_cb);

            // Drive one write-data beat.

            vif.axi_drv_cb.wvalid <= 1'b1;

            vif.axi_drv_cb.wid    <= xtn.wid;

            vif.axi_drv_cb.wdata  <= xtn.wdata[i];

            vif.axi_drv_cb.wstrb  <= xtn.wstrb[i];


            // Generate WLAST on the final beat.

            if(i == xtn.awlen)
                vif.axi_drv_cb.wlast <= 1'b1;

            else
                vif.axi_drv_cb.wlast <= 1'b0;


            // Wait for WREADY handshake.

            do begin

                @(vif.axi_drv_cb);

            end
            while(vif.axi_drv_cb.wready !== 1'b1);
`uvm_info("AXI_DRV_DBG", $sformatf("W beat %0d DONE @ %0t  wdata=%0h", i, $time, xtn.wdata[i]), UVM_LOW)

            // Beat accepted.

            vif.axi_drv_cb.wvalid <= 1'b0;

            vif.axi_drv_cb.wlast <= 1'b0;


            repeat(xtn.delay_cycles)
                @(vif.axi_drv_cb);

        end

    endtask


    // ------------------------------------------------
    // WRITE RESPONSE CHANNEL
    // ------------------------------------------------

    task write_response_channel(axi_xtn xtn);

        `uvm_info(get_type_name(),
                  "Entered WRITE RESPONSE CHANNEL",
                  UVM_LOW)

        // Tell DUT that the driver is ready for B response.

        vif.axi_drv_cb.bready <= 1'b1;


        // Wait for BVALID.

        do begin

            @(vif.axi_drv_cb);

        end
        while(vif.axi_drv_cb.bvalid !== 1'b1);
`uvm_info("AXI_DRV_DBG", $sformatf("B response DONE @ %0t  bresp=%0b", $time, vif.axi_drv_cb.bresp), UVM_LOW)

        // Response handshake completed.

        vif.axi_drv_cb.bready <= 1'b0;


        repeat(xtn.delay_cycles)
            @(vif.axi_drv_cb);

    endtask


    // ------------------------------------------------
    // READ ADDRESS CHANNEL
    // ------------------------------------------------

    task read_address_channel(axi_xtn xtn);

        `uvm_info(get_type_name(),
                  "Entered READ ADDRESS CHANNEL",
                  UVM_LOW)

        @(vif.axi_drv_cb);

        // Drive read address and control information.

        vif.axi_drv_cb.arvalid <= 1'b1;

        vif.axi_drv_cb.arid    <= xtn.arid;
        vif.axi_drv_cb.araddr  <= xtn.araddr;
        vif.axi_drv_cb.arlen   <= xtn.arlen;
        vif.axi_drv_cb.arsize  <= xtn.arsize;
        vif.axi_drv_cb.arburst <= xtn.arburst;


        // Wait for ARREADY.

        do begin

            @(vif.axi_drv_cb);

        end
        while(vif.axi_drv_cb.arready !== 1'b1);
`uvm_info("AXI_DRV_DBG", $sformatf("AR handshake DONE @ %0t  araddr=%0h", $time, xtn.araddr), UVM_LOW)

        // Read address handshake completed.

        vif.axi_drv_cb.arvalid <= 1'b0;


        repeat(xtn.delay_cycles)
            @(vif.axi_drv_cb);

    endtask


    // ------------------------------------------------
    // READ DATA CHANNEL
    // ------------------------------------------------

    task read_data_channel(axi_xtn xtn);

        `uvm_info(get_type_name(),
                  "Entered READ DATA CHANNEL",
                  UVM_LOW)

        // Read exactly ARLEN + 1 beats.

        for(int i = 0; i <= xtn.arlen; i++) begin

            // Assert RREADY.

            vif.axi_drv_cb.rready <= 1'b1;


            // Wait until RVALID is sampled high.

            do begin

                @(vif.axi_drv_cb);

            end
            while(vif.axi_drv_cb.rvalid !== 1'b1);
`uvm_info("AXI_DRV_DBG", $sformatf("R beat %0d DONE @ %0t  rdata=%0h", i, $time, vif.axi_drv_cb.rdata), UVM_LOW)

            // Check RLAST on the expected beat.

            if(i == xtn.arlen) begin

                if(vif.axi_drv_cb.rlast !== 1'b1)
                    `uvm_error("AXI_DRIVER",
                               "RLAST missing on final read beat")

            end

            else begin

                if(vif.axi_drv_cb.rlast !== 1'b0)
                    `uvm_error("AXI_DRIVER",
                               "RLAST asserted before final read beat")

            end


            // Read data beat accepted.

            repeat(xtn.delay_cycles)
                @(vif.axi_drv_cb);

        end


        // Deassert RREADY after all beats.

        vif.axi_drv_cb.rready <= 1'b0;

    endtask


endclass	
	
	
	
	
	
