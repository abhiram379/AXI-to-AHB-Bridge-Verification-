class axi_monitor extends uvm_monitor;
	`uvm_component_utils(axi_monitor)

	axi_agent_config axi_agent_configh;

	virtual axi_if.AXI_MON_MP vif;

	uvm_analysis_port #(axi_xtn) axi_monitor_port;
	uvm_analysis_port #(axi_xtn) axi_write_data_monitor_port;
	uvm_analysis_port #(axi_xtn) axi_read_data_monitor_port;

	axi_xtn axi_xtn1,axi_xtn2,axi_xtn3,axi_xtn4,axi_xtn5,axi_write_data,axi_read_data;
	axi_xtn q1[$],q2[$];

	semaphore sem1 = new();
	semaphore sem2 = new();
	semaphore sem3 = new(1);
	semaphore sem4 = new(1);
	semaphore sem5 = new(1);
	semaphore sem6 = new();
	semaphore sem7 = new(1);
	semaphore sem8 = new(1);

	function new(string name="axi_monitor",uvm_component parent);
		super.new(name,parent);

		axi_monitor_port=new("axi_monitor_port",this);
		axi_write_data_monitor_port=new("axi_write_data_monitor_port",this);
		axi_read_data_monitor_port=new("axi_read_data_monitor_port",this);

	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);

		if(!uvm_config_db #(axi_agent_config)::get(this,"","axi_agent_config",axi_agent_configh))
			`uvm_fatal("CONFIG","cannot get axi_agent_config")

	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
			vif=axi_agent_configh.vif1;
	endfunction

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
	//@(vif.axi_mon_cb);

//	phase.raise_objection(this);
	//	#20;
		forever
			begin
				$display("entered or not");
				collect_data();
				$display("entered");
			end
	//	#20
//	phase.drop_objection(this);
	endtask 

	task collect_data();
				
		axi_xtn1 = axi_xtn::type_id::create("axi_xtn1");
		fork
			begin
				$display("entered-----addr_wr");

				sem3.get(1);
				$display("got-----sem3");

				write_address_channel();
				sem1.put(1);
				$display("put-----sem1");

				sem3.put(1);
				$display("put-----sem3");

			end
			begin
				$display("entered----data_wr");
			
				sem4.get(1);
				$display("got-----sem4");

				sem1.get(1);
				$display("got-----sem1");

				write_data_channel(q1.pop_front());
				sem2.put(1);
				$display("put-----sem2");

				sem4.put(1);
				$display("put-----sem4");

			end 
			begin
				$display("entered------rsp_wr");
				
				sem5.get(1);
				$display("got-----sem5");

				sem2.get(1);
				$display("got-----sem2");

				write_response_channel(q1.pop_front());
				sem5.put(1);
				$display("put-----sem5");

			end
			begin
				$display("entered------addr_rd");

				sem7.get(1);
				$display("got-----sem7");

				read_address_channel();
				sem6.put(1);
				$display("put-----sem6");

				sem7.put(1);
				$display("put-----sem7");

			end
			begin
				$display("entered------data_rd");

				sem8.get(1);
				$display("got-----sem8");

				sem6.get(1);
				$display("got-----sem6");

				read_data_channel(q2.pop_front());
				sem8.put(1);
				$display("put-----sem8");

			end
		join_any
		axi_xtn1.print();
//	`uvm_info(get_full_name(),$sformatf("from the axi_monitor  \n %0s",axi_xtn1.sprint()),UVM_LOW);


	endtask

	task write_address_channel();
		$display("entered into wr_addr_channel---------------------");
		$display("awvalid=%0b awready=%0b",vif.axi_mon_cb.awvalid,vif.axi_mon_cb.awready);
		wait((vif.axi_mon_cb.awvalid===1) && (vif.axi_mon_cb.awready===1))
		$display("after wait statement in axi monitoe addrar channel");
		axi_xtn1.awid = vif.axi_mon_cb.awid;
		axi_xtn1.awvalid = vif.axi_mon_cb.awvalid;
		axi_xtn1.awready = vif.axi_mon_cb.awready;
		axi_xtn1.awaddr = vif.axi_mon_cb.awaddr;
		axi_xtn1.awlen = vif.axi_mon_cb.awlen;
		axi_xtn1.awsize = vif.axi_mon_cb.awsize;
		axi_xtn1.awburst = vif.axi_mon_cb.awburst;
		q1.push_back(axi_xtn1);
		@(vif.axi_mon_cb);
	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - WRITE ADDRESS CHANNEL \n %0s",axi_xtn1.sprint()),UVM_LOW);
	
//	axi_xtn.print();	
	endtask

	task write_data_channel(axi_xtn axi_xtn2);
		$display("entered into wr_data_channel---------------------");

		axi_xtn2 = axi_xtn::type_id::create("axi_xtn2");
		axi_xtn2 = axi_xtn1;
		axi_xtn2.wdata = new[axi_xtn2.awlen+1];
		axi_xtn2.wstrb = new[axi_xtn2.awlen+1];
		foreach(axi_xtn2.wdata[i])
			begin
				wait((vif.axi_mon_cb.wvalid===1'b1)&&(vif.axi_mon_cb.wready===1'b1))
				$display("entered to wait statement in w channel");
				axi_write_data = axi_xtn::type_id::create("axi_write_data");
				
				axi_xtn2.wready = vif.axi_mon_cb.wready;
				axi_xtn2.wvalid = vif.axi_mon_cb.wvalid;
				axi_xtn2.wid = vif.axi_mon_cb.wid;
				axi_xtn2.wdata[i] = vif.axi_mon_cb.wdata;
/*
				axi_write_data.temp_wdata[7:0] = vif.axi_mon_cb.wstrb[0]?vif.axi_mon_cb.wdata[7:0]:8'b0000_0000;
				//$display("axi_write_data.temp_data=%h",axi_write_data.temp_wdata);
				axi_write_data.temp_wdata[15:8] = vif.axi_mon_cb.wstrb[1]?vif.axi_mon_cb.wdata[15:8]:8'b0000_0000;
				axi_write_data.temp_wdata[23:16] = vif.axi_mon_cb.wstrb[2]?vif.axi_mon_cb.wdata[23:16]:8'b0000_0000;
				$display("axi_mon_cb.wdata[2]=%h",vif.axi_mon_cb.wdata);
				$display("axi_write_data.temp_data[2]=%h",axi_write_data.temp_wdata);
				//`uvm_info("AXI_MASTER_MONITOR",$sformatf("axi_write_data.temp_wdata=%h",axi_write_data.temp_wdata),UVM_LOW)
				axi_write_data.temp_wdata[31:24] = vif.axi_mon_cb.wstrb[3]?vif.axi_mon_cb.wdata[31:24]:8'b0000_0000;
				$display("axi_write_data.temp_data[3]=%h",axi_write_data.temp_wdata);
				//`uvm_info("AXI_MASTER_MONITOR",$sformatf("axi_write_data.temp_wdata=%h",axi_write_data.temp_wdata),UVM_LOW)
				axi_write_data.temp_wdata[39:32] = vif.axi_mon_cb.wstrb[4]?vif.axi_mon_cb.wdata[39:34]:8'b0000_0000;
				axi_write_data.temp_wdata[47:40] = vif.axi_mon_cb.wstrb[5]?vif.axi_mon_cb.wdata[47:40]:8'b0000_0000;
				axi_write_data.temp_wdata[55:48] = vif.axi_mon_cb.wstrb[6]?vif.axi_mon_cb.wdata[55:48]:8'b0000_0000;
				axi_write_data.temp_wdata[63:56] = vif.axi_mon_cb.wstrb[7]?vif.axi_mon_cb.wdata[63:56]:8'b0000_0000;
*/
				axi_xtn2.wstrb[i] = vif.axi_mon_cb.wstrb;
				if(i==(axi_xtn2.wdata.size-1))
					axi_xtn2.wlast = vif.axi_mon_cb.wlast;
				@(vif.axi_mon_cb);
			//	axi_write_data_monitor_port.write(axi_write_data);
			end
//	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - WR_DATA_CHANNEL \n %0s",axi_xtn1.sprint()),UVM_LOW);

			q1.push_back(axi_xtn2);
	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - WR_DATA_CHANNEL \n %0s",axi_xtn2.sprint()),UVM_LOW);
//axi_xtn2.print();

	endtask

	task write_response_channel(axi_xtn axi_xtn2);
		$display("entered into wr_rsp_channel---------------------");

		axi_xtn2 = axi_xtn::type_id::create("axi_xtn1");
		axi_xtn3 = axi_xtn2;
		wait((vif.axi_mon_cb.bvalid)&&(vif.axi_mon_cb.bready))

		axi_xtn2.bvalid = vif.axi_mon_cb.bvalid;
		axi_xtn2.bready = vif.axi_mon_cb.bready;
		axi_xtn3.bid = vif.axi_mon_cb.bid;
		axi_xtn3.bresp = vif.axi_mon_cb.bresp;
		axi_xtn3.bvalid = vif.axi_mon_cb.bvalid;
		
				@(vif.axi_mon_cb);
				
	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - WRITE RESPONSE CHANNEL \n %0s",axi_xtn3.sprint()),UVM_LOW);

	//	axi_monitor_port.write(axi_xtn3);
//	axi_xtn3.print();
		
	endtask

	task read_address_channel();
		$display("entered into rd_addr_channel---------------------");
	//	$display("arvalid=%od arready=%0d",arvalid,arready);

		axi_xtn4 = axi_xtn::type_id::create("axi_xtn4");
		@(vif.axi_mon_cb);
		$display("arvalid=%0b arready=%0b",vif.axi_mon_cb.arvalid,vif.axi_mon_cb.arready);

		wait((vif.axi_mon_cb.arvalid)&&(vif.axi_mon_cb.arready))
	
		axi_xtn4.arid = vif.axi_mon_cb.arid;
		axi_xtn4.arready = vif.axi_mon_cb.arready;
		axi_xtn4.arvalid = vif.axi_mon_cb.arvalid;
		axi_xtn4.araddr = vif.axi_mon_cb.araddr;
		axi_xtn4.arlen = vif.axi_mon_cb.arlen;
		axi_xtn4.arsize = vif.axi_mon_cb.arsize;
		axi_xtn4.arburst = vif.axi_mon_cb.arburst;
		
		@(vif.axi_mon_cb);
		
//	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - READ ADDRESS CHANNEL\n %0s",axi_xtn4.sprint()),UVM_LOW);

		q2.push_back(axi_xtn4);

	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - READ ADDRESS CHANNEL\n %0s",axi_xtn4.sprint()),UVM_LOW);
//axi_xtn3.print();
	endtask

	task read_data_channel(axi_xtn axi_xtn4);

	//	$display("entered into rd_data_channel---------------------");

		bit a;
		axi_xtn5 = axi_xtn::type_id::create("axi_xtn5");
		axi_xtn5 = axi_xtn4;
		axi_xtn5.rdata = new[axi_xtn5.arlen+1];
		axi_xtn5.rresp=new[axi_xtn5.arlen+1];
		foreach(axi_xtn5.rdata[i])
			begin
				wait((vif.axi_mon_cb.rvalid)&&(vif.axi_mon_cb.rready))
				axi_read_data = axi_xtn::type_id::create("axi_read_data");
				axi_xtn5.rid = vif.axi_mon_cb.rid;
				axi_xtn5.rvalid = vif.axi_mon_cb.rvalid;
				axi_xtn5.rready = vif.axi_mon_cb.rready;
				axi_xtn5.rdata[i] = vif.axi_mon_cb.rdata;
				//axi_read_data.temp_rdata =vif.axi_mon_cb.rdata;
				axi_xtn5.rresp[i] = vif.axi_mon_cb.rresp;
			//	axi_read_data.temp_rdata=vif.axi_mon_cb.rdata;
				if(i==(axi_xtn5.rdata.size()-1))
				begin
					axi_xtn5.rlast = vif.axi_mon_cb.rlast;
					a = vif.axi_mon_cb.rlast;
				end
				@(vif.axi_mon_cb);
	//`uvm_info(get_full_name(),$sformatf("from the axi_monitor - READ DATA CHANNEL \n %0s",axi_xtn5.sprint()),UVM_LOW);

			//	axi_read_data_monitor_port.write(axi_read_data);
			end
	//	axi_monitor_port.write(axi_xtn5);
	`uvm_info(get_full_name(),$sformatf("from the axi_monitor - READ DATA CHANNEL \n %0s",axi_xtn5.sprint()),UVM_LOW);
	endtask 

endclass
