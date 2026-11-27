`ifndef _AGENT_REGMAP
`define _AGENT_REGMAP

`include "transaction_regmap.sv"
`include "driver_regmap.sv"
`include "seq_regmap.sv"
`include "monitor_regmap.sv"

class regmap_agent extends uvm_agent;

  `uvm_component_utils(regmap_agent)

  regmap_driver    drv;
  regmap_sequencer sqr;
  regmap_monitor   mon;

  uvm_analysis_port #(regmap_transaction) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    mon = regmap_monitor::type_id::create("mon", this);

    if (get_is_active() == UVM_ACTIVE) begin

      drv = regmap_driver::type_id::create("drv", this);
      sqr = regmap_sequencer::type_id::create("sqr", this);

    end

  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (get_is_active() == UVM_ACTIVE) begin

      drv.seq_item_port.connect(sqr.seq_item_export);

    end

    mon.ap.connect(ap);

  endfunction

endclass : regmap_agent

`endif