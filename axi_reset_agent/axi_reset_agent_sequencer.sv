class axi_reset_agent_sequncer extends uvm_sequencer #(axi_reset_agent_xtn);
	`uvm_component_utils(axi_reset_agent_sequncer)
	
function new(string name = "axi_reset_agent_sequncer",uvm_component parent);
	super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
	super.build_phase(phase);
endfunction


endclass


