module Top;

import uvm_pkg::*;
import test_pkg::*;

`include "uvm_macros.svh"

bit clock;
always #5 clock = ~clock;

axi_if in0(clock);
axi_rst_if in1(clock);

ahb_if in2(clock);
ahb_rst_if in3(clock);

axi2ahb_bridge_top duv(
			.aclk(in0.clock),
			.aresetn(in1.aresetn),
			.hclk(in2.clock),
			.hresetn(in3.hresetn),

			//axi side
			//aw channel write address 
			.awid(in0.awid),
			.awaddr(in0.awaddr),
			.awlen(in0.awlen),
			.awsize(in0.awsize),
			.awburst(in0.awburst),
			.awvalid(in0.awvalid),
			.awready(in0.awready),
			//w channel write data
			.wid(in0.wid),
			.wdata(in0.wdata),
			.wstrb(in0.wstrb),
			.wlast(in0.wlast),
			.wvalid(in0.wvalid),
			.wready(in0.wready),
			//ar channel write resp
			.arid(in0.arid),
			.araddr(in0.araddr),
			.arlen(in0.arlen),
			.arsize(in0.arsize),
			.arburst(in0.arburst),
			.arvalid(in0.arvalid),
			.arready(in0.arready),
			//b response
			.bid(in0.bid),
			.bresp(in0.bresp),
			.bvalid(in0.bvalid),
			.bready(in0.bready),
			//r response
			.rid(in0.rid),
			.rdata(in0.rdata),
			.rresp(in0.rresp),
			.rlast(in0.rlast),
			.rvalid(in0.rvalid),
			.rready(in0.rready),

			//ahb_side
			//ahb OUTPUT
			 .haddr(in2.haddr),
			 .htrans(in2.htrans),
			 .hwrite(in2.hwrite),
			 .hsize(in2.hsize),
			 .hburst(in2.hburst),
			 .hwdata(in2.hwdata),
			 .hbusreq(in2.hbusreq),
			 .hlock(in2.hlock),
			//ahb INPUT
			 .hrdata(in2.hrdata),
			 .hready(in2.hready),
			 .hresp(in2.hresp),
			 .hgrant(in2.hgrant),
			 .hmaster(in2.hmaster)
		);

initial
	begin 
	
		uvm_config_db#(virtual axi_if)::set(null,"*","axi_if",in0);
		
		uvm_config_db#(virtual axi_rst_if)::set(null,"*","axi_rst_if",in1);
		
		uvm_config_db#(virtual ahb_if)::set(null,"*","ahb_if",in2);
		
		uvm_config_db#(virtual ahb_rst_if)::set(null,"*","ahb_rst_if",in3);
		
		run_test();
		
	end
	
	// CHANGED: $fsdb tasks only exist in VCS/Verdi, Questa errors on them.
	// Questa already saves waves to wave_file2.wlf. Uncomment when using VCS.
	//initial begin
	//    $fsdbDumpfile("wave2.fsdb");
	//    $fsdbDumpvars(0, Top);
	//end
	
endmodule
