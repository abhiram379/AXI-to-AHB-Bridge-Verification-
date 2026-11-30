class ahb_driver extends uvm_driver #(ahb_xtn);
	`uvm_component_utils(ahb_driver)
	
	ahb_xtn ahb_xtnh;
	ahb_agent_config ahb_agent_configh;
	//ahb_reset_agent_config ahb_reset_agent_configh;
	env_config env_configh;
	
	virtual ahb_if.AHB_DRV_MP vif;
	//virtual ahb_rst_if.AHB_RST_DRV_MP rst_vif;

	
function new(string name = "ahb_driver", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	
	if(!uvm_config_db #(ahb_agent_config)::get(this,"","ahb_agent_config",ahb_agent_configh))
		`uvm_fatal("CONFIG","cannot get ahb_agent_config")
		
		//if(!uvm_config_db #(ahb_reset_agent_config)::get(this,"","ahb_reset_agent_config",ahb_reset_agent_configh))
		//`uvm_fatal("CONFIG","cannot get ahb_reset_agent_config")
		
endfunction

function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	vif = ahb_agent_configh.vif;
	//rst_vif = ahb_reset_agent_configh.vif;
endfunction

task run_phase(uvm_phase phase);
	forever
		begin	
			seq_item_port.get_next_item(req);
			`uvm_info(get_type_name(),$sformatf("in ahb driver %d",req.sprint()),UVM_HIGH)
			send_to_dut(req);
			seq_item_port.item_done();
		end
endtask

task send_to_dut(ahb_xtn xtn);

	`uvm_info(get_full_name(),$sformatf("from ahb driver \n %s",xtn.sprint()),UVM_LOW);
		
	vif.ahb_drv_cb.hmaster <= 4'b0;
	if(xtn.resp == 0) //okay
		begin
			if(vif.ahb_drv_cb.hwrite == 1'b1)
				begin
					vif.ahb_drv_cb.hready <= 1'b1;
					vif.ahb_drv_cb.hresp <= 2'b0;
					@(vif.ahb_drv_cb);
					vif.ahb_drv_cb.hready <= 1'b1;
					vif.ahb_drv_cb.hresp <= 2'b0;
				end
		end
	else if(vif.ahb_drv_cb.hwrite == 1'b0)
		begin	
			vif.ahb_drv_cb.hready <= 1'b1;
			vif.ahb_drv_cb.hresp <= 2'b0;
			vif.ahb_drv_cb.hrdata <= xtn.hrdata;
			@(vif.ahb_drv_cb);
		end
	else if(xtn.resp == 1)
		begin
			if(vif.ahb_drv_cb.hwrite == 1'b1)
				begin
					vif.ahb_drv_cb.hready <= 1'b0;
					vif.ahb_drv_cb.hresp <= 2'b0;
					
					repeat(xtn.delay_cycles)
					@(vif.ahb_drv_cb);
					@(vif.ahb_drv_cb);
					
					vif.ahb_drv_cb.hready <= 1'b1;
					vif.ahb_drv_cb.hresp <= 2'b0;
					
					@(vif.ahb_drv_cb);
					
					vif.ahb_drv_cb.hready <= 1'b1;
					vif.ahb_drv_cb.hresp <= 2'b0;
					
					@(vif.ahb_drv_cb);
					
					vif.ahb_drv_cb.hready <= 1'b0;
					vif.ahb_drv_cb.hresp <= 2'b0;
				end
		end
				
			else if(vif.ahb_drv_cb.hwrite == 1'b0)
				begin	
					vif.ahb_drv_cb.hready <= 1'b0;
					
					repeat(xtn.delay_cycles)
					@(vif.ahb_drv_cb);
					
					vif.ahb_drv_cb.hready <= 1'b1;
					vif.ahb_drv_cb.hresp <= 2'b0;
					vif.ahb_drv_cb.hrdata <= xtn.hrdata;
				
					@(vif.ahb_drv_cb);				
 					vif.ahb_drv_cb.hready <= 1'b0;
				end
	
			else if(xtn.resp==2)//error
				begin
					if(vif.ahb_drv_cb.hwrite==1'b1)
						begin
							@(vif.ahb_drv_cb);
							if(vif.ahb_drv_cb.htrans ==2'b10) //non_seq
								begin

 									vif.ahb_drv_cb.hready <= 1'b0;
 									vif.ahb_drv_cb.hresp <= 2'b01;
	
									@(vif.ahb_drv_cb);
		
 									vif.ahb_drv_cb.hready <= 1'b1;
 									vif.ahb_drv_cb.hresp <= 2'b01;
		
									@(vif.ahb_drv_cb);
		
 									vif.ahb_drv_cb.hready <= 1'b0;
								end
							else
								begin
									@(vif.ahb_drv_cb);
									@(vif.ahb_drv_cb);
 									vif.ahb_drv_cb.hready <= 1'b1;
 									vif.ahb_drv_cb.hresp <= 2'b0;
									@(vif.ahb_drv_cb);
									@(vif.ahb_drv_cb);
 									vif.ahb_drv_cb.hready <= 1'b0;
								end
						end

				end
		
	endtask
			
endclass
