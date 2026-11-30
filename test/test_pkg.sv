package test_pkg;

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "axi_xtn.sv"
`include "axi_agent_config.sv"

`include "ahb_agent_config.sv"

`include "axi_reset_agent_config.sv" 
`include "ahb_reset_agent_config.sv"

//`include "RAL.sv"
//`include "reg_block.sv"

`include "env_config.sv"
`include "axi_driver.sv"
`include "axi_monitor.sv"
`include "axi_sequencer.sv"
`include "axi_agent.sv"
`include "axi_agent_top.sv"
`include "axi_sequence.sv"

`include "ahb_xtn.sv"
`include "ahb_sequence.sv"

`include "ahb_driver.sv"
`include "ahb_monitor.sv"
`include "ahb_sequencer.sv"
`include "ahb_agent.sv"
`include "ahb_agent_top.sv"

`include "axi_reset_agent_xtn.sv"
`include "axi_reset_agent_driver.sv"
`include "axi_reset_agent_monitor.sv"
`include "axi_reset_agent_sequencer.sv"
`include "axi_reset_agent.sv"
`include "axi_reset_agent_top.sv"
`include "axi_reset_agent_sequence.sv"

`include "ahb_reset_agent_xtn.sv"
`include "ahb_reset_agent_driver.sv"
`include "ahb_reset_agent_monitor.sv"
`include "ahb_reset_agent_sequencer.sv"
`include "ahb_reset_agent.sv"
`include "ahb_reset_agent_top.sv"
`include "ahb_reset_agent_sequence.sv"


//`include "virtual_sequencer.sv"
//`include "virtual_sequence.sv"
`include "scoreboard.sv"
`include "env.sv"

`include "test.sv"

endpackage    
