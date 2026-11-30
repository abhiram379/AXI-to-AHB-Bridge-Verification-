/*class axi_xtn extends uvm_sequence_item;
	`uvm_object_utils(axi_xtn)
	
	rand bit aresetn;
	
   //aw channel write address
   rand bit [7:0] awid;
   rand bit [31:0] awaddr;
   rand bit [7:0] awlen;
   rand bit [2:0] awsize;
   rand bit [1:0] awburst;
   rand bit awvalid;
   bit awready;
   //w channel write data
   rand bit [7:0] wid;
   rand bit [63:0] wdata[];
   rand bit [7:0] wstrb[];
   rand bit wlast;
   rand bit wvalid;
   bit wready;
   //ar channel read addr
   rand bit [7:0] arid;
   rand bit [31:0] araddr;
   rand bit [7:0] arlen;
   rand bit [2:0] arsize;
   rand bit [1:0] arburst;
   rand bit arvalid;
   bit arready;
   //b response write resp
   rand bit [7:0] bid;
   rand bit [1:0] bresp;
   rand bit bvalid;
   bit bready;
   //r response read data/read resp
   rand bit [7:0] rid;
   rand bit [63:0] rdata[];
   rand bit [1:0] rresp[];
   rand bit rlast;
   rand bit rvalid;
   bit rready;
	
function new(string name = "axi_xtn");
	super.new(name);
endfunction

	int delay_cycles;
	
	constraint write_id_c{awid == wid; bid == wid;}
	
	constraint read_id_c{rid == arid;}
	
	constraint arburst_c{arburst inside {0,1,2};}
	
	constraint awburst_c{awburst inside {0,1,2};}
	
	constraint arsize_c{arsize inside {0,1,2};}
	
	constraint awsize_c{awsize inside {0,1,2};}
	
	constraint write_align1_c{((awburst == 2'b10) && awsize == 1) -> awaddr%2 == 0;}

	constraint write_align2_c{((awburst == 2'b10) && awsize == 2) -> awaddr%4 == 0;}
	
	constraint write_align3_c{((awburst == 2'b10) && awsize == 3) -> awaddr%8 == 0;}
	
	constraint read_align1_c{((arburst == 2'b10) && arsize == 1) -> araddr%2 == 0;}

	constraint read_align2_c{((arburst == 2'b10) && arsize == 2) -> araddr%4 == 0;}
	
	constraint read_align3_c{((arburst == 2'b10) && arsize == 3) -> araddr%8 == 0;}
	
	constraint wdata_c{wdata.size == awlen+1;}
	
	function void post_randomize();
	
		int j = 0;
		bit[31:0] start_address = awaddr;
		int number_of_bytes = 2**(awsize);
		int burst_length = awlen+1;
		bit [31:0]aligned_address = (start_address/number_of_bytes)*number_of_bytes;
		wstrb = new[awlen+1];
		
		for(int i = (start_address%8);i<((aligned_address%8)+number_of_bytes);i++)
			begin
				wstrb[j][i] = 1'b1;
				
			end
		
		for(int l=1;l<burst_length;l++)
			begin
				aligned_address = aligned_address+number_of_bytes;
				j++;
				for(int k=(aligned_address%8);k<((aligned_address%8)+number_of_bytes);k++)
					wstrb[j][k] = 1'b1;
			end
	endfunction
		
		
function void do_print(uvm_printer printer);
	
	super.do_print(printer);
	
		printer.print_field("aresetn",this.aresetn,1,UVM_DEC);
		printer.print_field("awid",this.awid,8,UVM_DEC);
		printer.print_field("awaddr",this.awaddr,32,UVM_DEC);
		printer.print_field("awlen",this.awlen,8,UVM_DEC);
		printer.print_field("awsize",this.awsize,3,UVM_DEC);
		printer.print_field("awburst",this.awburst,2,UVM_DEC);
		printer.print_field("awvalid",this.awvalid,1,UVM_DEC);
		printer.print_field("awready",this.awready,1,UVM_DEC);
		
		printer.print_field("wid",this.wid,8,UVM_DEC);
		foreach (wdata[i])
			printer.print_field($sformatf("WDATA[%0d]",i),this.wdata[i],64,UVM_DEC);
		foreach (wstrb[i])
		begin
			printer.print_field($sformatf("WSTRB[%0d]",i),this.wstrb[i],8,UVM_DEC);
		end
		printer.print_field("wlast",this.wlast,1,UVM_DEC);
		printer.print_field("wvalid",this.wvalid,1,UVM_DEC);
		printer.print_field("wready",this.wready,1,UVM_DEC);
		
		printer.print_field("arid",this.arid,8,UVM_DEC);
		printer.print_field("araddr",this.araddr,32,UVM_DEC);
		printer.print_field("arlen",this.arlen,8,UVM_DEC);
		printer.print_field("arsize",this.arsize,3,UVM_DEC);
		printer.print_field("arburst",this.arburst,2,UVM_DEC);
		printer.print_field("arvalid",this.arvalid,1,UVM_DEC);
		printer.print_field("arready",this.arready,1,UVM_DEC);
		
		printer.print_field("bid",this.bid,8,UVM_DEC);
		printer.print_field("bresp",this.bresp,2,UVM_DEC);
		printer.print_field("bvalid",this.bvalid,1,UVM_DEC);
		printer.print_field("bready",this.bready,1,UVM_DEC);
		
		printer.print_field("rid",this.rid,8,UVM_DEC);
		foreach (rdata[i])
			printer.print_field($sformatf("RADATA[%0d]",i),this.rdata[i],64,UVM_DEC);
		foreach (rresp[i])
			printer.print_field($sformatf("RRESP[%0d]",i),this.rresp[i],2,UVM_DEC);
		printer.print_field("rlast",this.rlast,1,UVM_DEC);
		printer.print_field("rvalid",this.rvalid,1,UVM_DEC);
		printer.print_field("rready",this.rready,1,UVM_DEC);

endfunction

endclass*/

class axi_xtn extends uvm_sequence_item;

    `uvm_object_utils(axi_xtn)

    //================================================
    // WRITE ADDRESS CHANNEL (AW)
    //================================================

    rand bit [7:0]  awid;
    rand bit [31:0] awaddr;
    rand bit [7:0]  awlen;
    rand bit [2:0]  awsize;
    rand bit [1:0]  awburst;
    rand bit        awvalid;

    bit awready;


    //================================================
    // WRITE DATA CHANNEL (W)
    //================================================

    rand bit [7:0]  wid;
    rand bit [63:0] wdata[];
    rand bit [7:0]  wstrb[];
    rand bit        wlast;
    rand bit        wvalid;

    bit wready;


    //================================================
    // WRITE RESPONSE CHANNEL (B)
    //================================================

    bit [7:0] bid;
    bit [1:0] bresp;
    bit       bvalid;

    rand bit bready;


    //================================================
    // READ ADDRESS CHANNEL (AR)
    //================================================

    rand bit [7:0]  arid;
    rand bit [31:0] araddr;
    rand bit [7:0]  arlen;
    rand bit [2:0]  arsize;
    rand bit [1:0]  arburst;
    rand bit        arvalid;

    bit arready;


    //================================================
    // READ DATA CHANNEL (R)
    //================================================

    bit [7:0]  rid;
    bit [63:0] rdata[];
    bit [1:0]  rresp[];
    bit        rlast;
    bit        rvalid;

    rand bit rready;


    //================================================
    // ADDITIONAL CONTROL VARIABLES
    //================================================

    rand bit aresetn;
    rand bit [1:0] delay_cycles;


    //================================================
    // CONSTRAINTS
    //================================================

    // Generate a legal single-beat write transaction.
    constraint c_write {

        awlen == 0;

        awburst == 2'b01;       // INCR burst

        awsize == 3'd2;         // 4 bytes per transfer

        awaddr[2:0] == 3'b000;  // 8-byte aligned address

        awvalid == 1'b1;

        wvalid == 1'b1;

        wdata.size() == 1;      // One data beat

        wstrb.size() == 1;      // One strobe entry

        wstrb[0] == 8'h0F;       // Four active byte lanes

        wid == awid;
    }


    // Generate a legal single-beat read transaction.
    constraint c_read {

        arlen == 0;

        arburst == 2'b01;       // INCR burst

        arsize == 3'd2;         // 4 bytes per transfer

        araddr[2:0] == 3'b000;  // 8-byte aligned address

        arvalid == 1'b1;
    }


    // Keep delay small during initial debugging.
    constraint c_delay {

        delay_cycles inside {[0:2]};
    }


    //================================================
    // CONSTRUCTOR
    //================================================

    function new(string name = "axi_xtn");

        super.new(name);

    endfunction


    //================================================
    // DO PRINT
    //================================================

    function void do_print(uvm_printer printer);

        super.do_print(printer);

        printer.print_field("awid", awid, 8, UVM_HEX);
        printer.print_field("awaddr", awaddr, 32, UVM_HEX);
        printer.print_field("awlen", awlen, 8, UVM_DEC);
        printer.print_field("awsize", awsize, 3, UVM_DEC);
        printer.print_field("awburst", awburst, 2, UVM_BIN);
        printer.print_field("awvalid", awvalid, 1, UVM_BIN);

        printer.print_field("wid", wid, 8, UVM_HEX);
        printer.print_field("wdata_size", wdata.size(), 32, UVM_DEC);
        printer.print_field("wstrb_size", wstrb.size(), 32, UVM_DEC);
        printer.print_field("wlast", wlast, 1, UVM_BIN);
        printer.print_field("wvalid", wvalid, 1, UVM_BIN);

        printer.print_field("bready", bready, 1, UVM_BIN);

        printer.print_field("arid", arid, 8, UVM_HEX);
        printer.print_field("araddr", araddr, 32, UVM_HEX);
        printer.print_field("arlen", arlen, 8, UVM_DEC);
        printer.print_field("arsize", arsize, 3, UVM_DEC);
        printer.print_field("arburst", arburst, 2, UVM_BIN);
        printer.print_field("arvalid", arvalid, 1, UVM_BIN);

        printer.print_field("rready", rready, 1, UVM_BIN);
        printer.print_field("delay_cycles", delay_cycles, 2, UVM_DEC);

    endfunction

endclass
	
	
	
	
	
	
	
	
	
	
	
	
	
	
