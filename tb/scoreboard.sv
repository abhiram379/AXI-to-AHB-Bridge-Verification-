class scoreboard extends uvm_scoreboard;
	`uvm_component_utils(scoreboard)
	
uvm_tlm_analysis_fifo#(ahb_xtn) fifo_ahb;
uvm_tlm_analysis_fifo#(axi_xtn) fifo_axi;

uvm_tlm_analysis_fifo#(ahb_reset_agent_xtn) fifo_ahb_reset_agent;
uvm_tlm_analysis_fifo#(axi_reset_agent_xtn) fifo_axi_reset_agent;


function new(string name  = "scoreboard", uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase); 
	super.build_phase(phase); 

		fifo_ahb = new("fifo_ahb", this); 

		fifo_axi = new("fifo_axi", this); 
		
		fifo_ahb_reset_agent = new("fifo_ahb_reset_agent",this);
		
		fifo_axi_reset_agent = new("fifo_axi_reset_agent",this);
endfunction

endclass


