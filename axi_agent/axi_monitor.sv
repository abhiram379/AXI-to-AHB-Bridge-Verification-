// AXI monitor - one free-running thread per channel.
//
// Fixes versus the old version:
//  * no fork/join_any inside a forever loop (that spawned a new set of 6 threads
//    every iteration and left the old ones running -> duplicate captures)
//  * no shared semaphores or shared class-member transaction handles
//  * every handshake is detected once, on a clock edge (valid && ready)
//  * each transaction is a separate object (the old axi_xtn2 = axi_xtn1 only
//    copied the handle, so AW/W/B all pointed at the same object)
//  * the analysis ports are actually written
//
// Port meaning (check this against your scoreboard):
//   axi_monitor_port            : completed WRITE  (AW + W + B)
//   axi_write_data_monitor_port : write after its last W beat (AW + W, no B yet)
//   axi_read_data_monitor_port  : completed READ   (AR + R)
//
// Assumes AW arrives before the last W beat, which is what your driver does.
// UNTESTED - no simulator or interface file was available.

class axi_monitor extends uvm_monitor;

	`uvm_component_utils(axi_monitor)

	axi_agent_config axi_agent_configh;

	virtual axi_if.AXI_MON_MP vif;

	uvm_analysis_port #(axi_xtn) axi_monitor_port;
	uvm_analysis_port #(axi_xtn) axi_write_data_monitor_port;
	uvm_analysis_port #(axi_xtn) axi_read_data_monitor_port;

	axi_xtn aw_q[$];   // AW seen, waiting for last W beat
	axi_xtn b_q[$];    // AW + W seen, waiting for B
	axi_xtn ar_q[$];   // AR seen, waiting for last R beat

	bit [63:0] wdata_beats[$];
	bit [7:0]  wstrb_beats[$];
	bit [63:0] rdata_beats[$];
	bit [1:0]  rresp_beats[$];

	function new(string name = "axi_monitor", uvm_component parent);
		super.new(name, parent);
		axi_monitor_port            = new("axi_monitor_port", this);
		axi_write_data_monitor_port = new("axi_write_data_monitor_port", this);
		axi_read_data_monitor_port  = new("axi_read_data_monitor_port", this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_agent_config)::get(this, "", "axi_agent_config", axi_agent_configh))
			`uvm_fatal("CONFIG", "cannot get axi_agent_config")
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		vif = axi_agent_configh.vif1;
		if(vif == null)
			`uvm_fatal("VIF", "AXI virtual interface is NULL")
	endfunction

	task run_phase(uvm_phase phase);
		fork
			mon_aw();
			mon_w();
			mon_b();
			mon_ar();
			mon_r();
		join
	endtask

	// ------------------------------------------------
	// helper: independent copy (axi_xtn has no do_copy)
	// ------------------------------------------------
	function axi_xtn dup(axi_xtn s);
		axi_xtn d = axi_xtn::type_id::create("axi_xtn_copy");
		d.awid = s.awid;   d.awaddr = s.awaddr;   d.awlen = s.awlen;
		d.awsize = s.awsize; d.awburst = s.awburst;
		d.awvalid = s.awvalid; d.awready = s.awready;
		d.wid = s.wid;     d.wdata = s.wdata;     d.wstrb = s.wstrb;
		d.wlast = s.wlast; d.wvalid = s.wvalid;   d.wready = s.wready;
		d.bid = s.bid;     d.bresp = s.bresp;
		d.bvalid = s.bvalid; d.bready = s.bready;
		d.arid = s.arid;   d.araddr = s.araddr;   d.arlen = s.arlen;
		d.arsize = s.arsize; d.arburst = s.arburst;
		d.arvalid = s.arvalid; d.arready = s.arready;
		d.rid = s.rid;     d.rdata = s.rdata;     d.rresp = s.rresp;
		d.rlast = s.rlast; d.rvalid = s.rvalid;   d.rready = s.rready;
		return d;
	endfunction

	// ------------------------------------------------
	// WRITE ADDRESS
	// ------------------------------------------------
	task mon_aw();
		axi_xtn xtn;
		forever begin
			@(vif.axi_mon_cb);
			if(vif.axi_mon_cb.awvalid === 1'b1 && vif.axi_mon_cb.awready === 1'b1) begin
				xtn = axi_xtn::type_id::create("aw_xtn");
				xtn.awid    = vif.axi_mon_cb.awid;
				xtn.awaddr  = vif.axi_mon_cb.awaddr;
				xtn.awlen   = vif.axi_mon_cb.awlen;
				xtn.awsize  = vif.axi_mon_cb.awsize;
				xtn.awburst = vif.axi_mon_cb.awburst;
				xtn.awvalid = 1'b1;
				xtn.awready = 1'b1;
				aw_q.push_back(xtn);
				`uvm_info(get_type_name(),
				          $sformatf("AW handshake awaddr=%0h awlen=%0d", xtn.awaddr, xtn.awlen),
				          UVM_MEDIUM)
			end
		end
	endtask

	// ------------------------------------------------
	// WRITE DATA
	// ------------------------------------------------
	task mon_w();
		axi_xtn xtn;
		bit [7:0] last_wid;
		forever begin
			@(vif.axi_mon_cb);
			if(vif.axi_mon_cb.wvalid === 1'b1 && vif.axi_mon_cb.wready === 1'b1) begin
				wdata_beats.push_back(vif.axi_mon_cb.wdata);
				wstrb_beats.push_back(vif.axi_mon_cb.wstrb);
				last_wid = vif.axi_mon_cb.wid;

				if(vif.axi_mon_cb.wlast === 1'b1) begin
					if(aw_q.size() == 0)
						`uvm_error("AXI_MON", "last W beat seen with no matching AW")
					else begin
						xtn = aw_q.pop_front();
						xtn.wid    = last_wid;
						xtn.wdata  = wdata_beats;
						xtn.wstrb  = wstrb_beats;
						xtn.wlast  = 1'b1;
						xtn.wvalid = 1'b1;
						xtn.wready = 1'b1;
						b_q.push_back(xtn);
						axi_write_data_monitor_port.write(dup(xtn));
						`uvm_info(get_type_name(),
						          $sformatf("W done, %0d beat(s)", xtn.wdata.size()),
						          UVM_MEDIUM)
					end
					wdata_beats.delete();
					wstrb_beats.delete();
				end
			end
		end
	endtask

	// ------------------------------------------------
	// WRITE RESPONSE
	// ------------------------------------------------
	task mon_b();
		axi_xtn xtn;
		forever begin
			@(vif.axi_mon_cb);
			if(vif.axi_mon_cb.bvalid === 1'b1 && vif.axi_mon_cb.bready === 1'b1) begin
				if(b_q.size() == 0)
					`uvm_error("AXI_MON", "B response with no outstanding write")
				else begin
					xtn = b_q.pop_front();
					xtn.bid    = vif.axi_mon_cb.bid;
					xtn.bresp  = vif.axi_mon_cb.bresp;
					xtn.bvalid = 1'b1;
					xtn.bready = 1'b1;
					axi_monitor_port.write(xtn);
					`uvm_info(get_type_name(),
					          $sformatf("B handshake bresp=%0d, write complete\n%s", xtn.bresp, xtn.sprint()),
					          UVM_MEDIUM)
				end
			end
		end
	endtask

	// ------------------------------------------------
	// READ ADDRESS
	// ------------------------------------------------
	task mon_ar();
		axi_xtn xtn;
		forever begin
			@(vif.axi_mon_cb);
			if(vif.axi_mon_cb.arvalid === 1'b1 && vif.axi_mon_cb.arready === 1'b1) begin
				xtn = axi_xtn::type_id::create("ar_xtn");
				xtn.arid    = vif.axi_mon_cb.arid;
				xtn.araddr  = vif.axi_mon_cb.araddr;
				xtn.arlen   = vif.axi_mon_cb.arlen;
				xtn.arsize  = vif.axi_mon_cb.arsize;
				xtn.arburst = vif.axi_mon_cb.arburst;
				xtn.arvalid = 1'b1;
				xtn.arready = 1'b1;
				ar_q.push_back(xtn);
				`uvm_info(get_type_name(),
				          $sformatf("AR handshake araddr=%0h arlen=%0d", xtn.araddr, xtn.arlen),
				          UVM_MEDIUM)
			end
		end
	endtask

	// ------------------------------------------------
	// READ DATA
	// ------------------------------------------------
	task mon_r();
		axi_xtn xtn;
		forever begin
			@(vif.axi_mon_cb);
			if(vif.axi_mon_cb.rvalid === 1'b1 && vif.axi_mon_cb.rready === 1'b1) begin
				rdata_beats.push_back(vif.axi_mon_cb.rdata);
				rresp_beats.push_back(vif.axi_mon_cb.rresp);

				if(vif.axi_mon_cb.rlast === 1'b1) begin
					if(ar_q.size() == 0)
						`uvm_error("AXI_MON", "last R beat seen with no matching AR")
					else begin
						xtn = ar_q.pop_front();
						xtn.rid    = vif.axi_mon_cb.rid;
						xtn.rdata  = rdata_beats;
						xtn.rresp  = rresp_beats;
						xtn.rlast  = 1'b1;
						xtn.rvalid = 1'b1;
						xtn.rready = 1'b1;
						axi_read_data_monitor_port.write(xtn);
						`uvm_info(get_type_name(),
						          $sformatf("R done, %0d beat(s), read complete", xtn.rdata.size()),
						          UVM_MEDIUM)
					end
					rdata_beats.delete();
					rresp_beats.delete();
				end
			end
		end
	endtask

endclass
