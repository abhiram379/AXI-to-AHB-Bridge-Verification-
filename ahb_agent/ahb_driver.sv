class ahb_driver extends uvm_driver #(ahb_xtn);

	`uvm_component_utils(ahb_driver)

	ahb_agent_config ahb_agent_configh;

	virtual ahb_if.AHB_DRV_MP vif;

	function new(string name = "ahb_driver", uvm_component parent);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(ahb_agent_config)::get(this, "", "ahb_agent_config", ahb_agent_configh))
			`uvm_fatal(get_type_name(), "Cannot get config")
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = ahb_agent_configh.vif;
	endfunction

	task run_phase(uvm_phase phase);
		// ADDED: idle state so hready/hgrant are never X, even before the first item
		vif.ahb_drv_cb.hready  <= 1'b1;
		vif.ahb_drv_cb.hresp   <= 2'b0;
		vif.ahb_drv_cb.hgrant  <= 1'b1;
		vif.ahb_drv_cb.hmaster <= 4'b0;

		forever begin
			seq_item_port.get_next_item(req);
			send_to_dut(req);
			seq_item_port.item_done();
		end
	endtask

	task send_to_dut(ahb_xtn xtn);

		time start_t = $time;     // remember when this item started

		vif.ahb_drv_cb.hmaster <= 4'b0;
		vif.ahb_drv_cb.hgrant  <= 1'b1;   // always grant the bus to the bridge

		if(xtn.resp == 0) begin    // OKAY
			if(vif.ahb_drv_cb.hwrite == 1'b1) begin
				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b0;
				@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b0;
			end
			else if(vif.ahb_drv_cb.hwrite == 1'b0) begin
				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b0;
				vif.ahb_drv_cb.hrdata <= xtn.hrdata;
				@(vif.ahb_drv_cb);
			end
		end
		else if(xtn.resp == 1) begin    // OKAY with wait states
			if(vif.ahb_drv_cb.hwrite == 1'b1) begin
				vif.ahb_drv_cb.hready <= 1'b0;
				vif.ahb_drv_cb.hresp  <= 2'b0;
				repeat(xtn.delay_cycles)
					@(vif.ahb_drv_cb);
				@(vif.ahb_drv_cb);

				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b0;

				@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b0;

				@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;   // leave the slave ready (idle state)
				vif.ahb_drv_cb.hresp  <= 2'b0;
			end
			else if(vif.ahb_drv_cb.hwrite == 1'b0) begin
				vif.ahb_drv_cb.hready <= 1'b0;
				repeat(xtn.delay_cycles)
					@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b0;
				vif.ahb_drv_cb.hresp  <= 2'b0;
				vif.ahb_drv_cb.hrdata <= xtn.hrdata;
				@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b0;
				vif.ahb_drv_cb.hrdata <= xtn.hrdata;
				@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;   // leave the slave ready (idle state)
			end
		end
		else if(xtn.resp == 2) begin    // ERROR
			if(vif.ahb_drv_cb.hwrite == 1'b1) begin
				@(vif.ahb_drv_cb);
				if(vif.ahb_drv_cb.htrans == 2'b10) begin    // NONSEQ
					vif.ahb_drv_cb.hready <= 1'b0;
					vif.ahb_drv_cb.hresp  <= 2'b1;

					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b1;
					vif.ahb_drv_cb.hresp  <= 2'b1;
					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b1;   // back to ready
					vif.ahb_drv_cb.hresp  <= 2'b0;   // back to OKAY
				end
			end
		end

		// hwrite is X around reset, so no branch above may have run. Without this,
		// item_done() returns in zero time and the next item loops forever.
		if($time == start_t)
			@(vif.ahb_drv_cb);

	endtask

endclass
