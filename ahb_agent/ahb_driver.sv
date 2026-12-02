// =====================================================================
// AHB DRIVER  (reactive slave)
//
// The bridge is the AHB master. This driver acts as the slave:
//   1. Keeps hgrant = 1 (bus always granted to the bridge, hmaster = 0)
//   2. For every item from the sequence:
//        - waits until the bridge starts a transfer (htrans = NONSEQ/SEQ)
//        - answers it with OKAY / OKAY + wait states / ERROR
//
// One sequence item = the response to ONE AHB transfer.
// =====================================================================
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
		if(vif == null)
			`uvm_fatal("VIF", "AHB virtual interface is NULL")
	endfunction

	// -----------------------------------------------------------------
	// RUN PHASE
	// -----------------------------------------------------------------
	task run_phase(uvm_phase phase);
		// Bus always granted to the bridge, slave idle + ready
		vif.ahb_drv_cb.hgrant  <= 1'b1;
		vif.ahb_drv_cb.hmaster <= 4'b0;
		vif.ahb_drv_cb.hready  <= 1'b1;
		vif.ahb_drv_cb.hresp   <= 2'b00;
		vif.ahb_drv_cb.hrdata  <= '0;

		forever begin
			seq_item_port.get_next_item(req);
			wait_for_transfer();
			send_response(req);
			seq_item_port.item_done();
		end
	endtask

	// -----------------------------------------------------------------
	// Wait until the bridge puts a real transfer on the bus
	// (htrans = 2'b10 NONSEQ or 2'b11 SEQ)
	// -----------------------------------------------------------------
	task wait_for_transfer();
		@(vif.ahb_drv_cb);
		vif.ahb_drv_cb.hready <= 1'b1;     // back to normal after any
		vif.ahb_drv_cb.hresp  <= 2'b00;    // previous wait/error response

		while(!(vif.ahb_drv_cb.htrans == 2'b10 || vif.ahb_drv_cb.htrans == 2'b11))
			@(vif.ahb_drv_cb);
	endtask

	// -----------------------------------------------------------------
	// Answer the transfer (this is the AHB data phase)
	// -----------------------------------------------------------------
	task send_response(ahb_xtn xtn);
		bit is_write;
		is_write = vif.ahb_drv_cb.hwrite;

		`uvm_info("AHB_DRV",
		          $sformatf("Transfer seen: %s haddr=%0h -> response=%s delay=%0d",
		                    is_write ? "WRITE" : "READ", vif.ahb_drv_cb.haddr,
		                    xtn.resp.name(), xtn.delay_cycles),
		          UVM_LOW)

		case(xtn.resp)

			// ---------------- OKAY, no wait ----------------
			ahb_xtn::okay: begin
				vif.ahb_drv_cb.hready <= 1'b1;
				vif.ahb_drv_cb.hresp  <= 2'b00;
				if(!is_write)
					vif.ahb_drv_cb.hrdata <= xtn.hrdata;
			end

			// ---------------- OKAY after wait states ----------------
			ahb_xtn::okay_with_wait_state: begin
				vif.ahb_drv_cb.hready <= 1'b0;              // "not ready yet"
				vif.ahb_drv_cb.hresp  <= 2'b00;
				repeat(xtn.delay_cycles == 0 ? 1 : xtn.delay_cycles)
					@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;              // now ready
				if(!is_write)
					vif.ahb_drv_cb.hrdata <= xtn.hrdata;
			end

			// ---------------- ERROR (2-cycle response) ----------------
			ahb_xtn::error: begin
				vif.ahb_drv_cb.hready <= 1'b0;              // cycle 1: hready=0, hresp=ERROR
				vif.ahb_drv_cb.hresp  <= 2'b01;
				@(vif.ahb_drv_cb);
				vif.ahb_drv_cb.hready <= 1'b1;              // cycle 2: hready=1, hresp=ERROR
				vif.ahb_drv_cb.hresp  <= 2'b01;
			end

		endcase
	endtask

endclass
