class ahb_monitor extends uvm_monitor;

	`uvm_component_utils(ahb_monitor)

	ahb_agent_config ahb_agent_configh;

	virtual ahb_if.AHB_MON_MP vif;

	uvm_analysis_port #(ahb_xtn) monitor_port;

	function new(string name = "ahb_monitor", uvm_component parent);
		super.new(name, parent);
		monitor_port = new("monitor_port", this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(ahb_agent_config)::get(this, "", "ahb_agent_config", ahb_agent_configh))
			`uvm_fatal("CONFIG", "cannot get ahb_agent_config")
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = ahb_agent_configh.vif;
		if(vif == null)
			`uvm_fatal("VIF", "AHB virtual interface is NULL")
	endfunction

	task run_phase(uvm_phase phase);
		forever
			collect_data();
	endtask

	task collect_data();
		ahb_xtn xtn;
		xtn = ahb_xtn::type_id::create("xtn");

		// ---------------- ADDRESS PHASE ----------------
		while(!((vif.ahb_mon_cb.hready === 1'b1) &&
		        (vif.ahb_mon_cb.htrans === 2'b10 || vif.ahb_mon_cb.htrans === 2'b11)))
			@(vif.ahb_mon_cb);

		xtn.haddr  = vif.ahb_mon_cb.haddr;
		xtn.htrans = vif.ahb_mon_cb.htrans;
		xtn.hburst = vif.ahb_mon_cb.hburst;
		xtn.hsize  = vif.ahb_mon_cb.hsize;
		xtn.hwrite = vif.ahb_mon_cb.hwrite;

		// ---------------- DATA PHASE ----------------
		// always consumes at least one clock, so time moves forward every call
		@(vif.ahb_mon_cb);
		while(vif.ahb_mon_cb.hready !== 1'b1)
			@(vif.ahb_mon_cb);

		xtn.hready = vif.ahb_mon_cb.hready;
		xtn.hresp  = vif.ahb_mon_cb.hresp;

		if(xtn.hwrite === 1'b1)
			xtn.hwdata = vif.ahb_mon_cb.hwdata;
		else
			xtn.hrdata = vif.ahb_mon_cb.hrdata;

		`uvm_info("AHB_SLAVE_MONITOR",
		          $sformatf("FROM AHB_MONITOR\n%s", xtn.sprint()),
		          UVM_LOW)

		// If the scoreboard is not ready yet and misbehaves, comment this line out.
		monitor_port.write(xtn);
	endtask

endclass
