
`ifndef _MONITOR_REGMAP
`define _MONITOR_REGMAP

`include "transaction_regmap.sv"

class regmap_monitor extends uvm_monitor;

  `uvm_component_utils(regmap_monitor)

  virtual dut_if dut_vif;

  uvm_analysis_port #(regmap_transaction) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual dut_if)::get(
        this, "", "vif", dut_vif))
      `uvm_fatal("NOVIF", "Virtual interface not found")
  endfunction

  task run_phase(uvm_phase phase);

    regmap_transaction tr;

    forever begin

      @(posedge dut_vif.clk);

      if (dut_vif.reset_n && dut_vif.req) begin

        tr = regmap_transaction::type_id::create("tr");

        tr.wr_en   = dut_vif.wr_en;
        tr.addr    = dut_vif.addr;
        tr.wr_data = dut_vif.wr_data;
        tr.rd_data = dut_vif.rd_data;
        if (tr.wr_en)
          `uvm_info("REGMAP_MON",
            $sformatf("WRITE: addr=0x%02h wr_data=0x%02h",
                      tr.addr, tr.wr_data), UVM_LOW)
        else
          `uvm_info("REGMAP_MON",
            $sformatf("READ: addr=0x%02h rd_data=0x%02h",
                      tr.addr, tr.rd_data), UVM_LOW)



        ap.write(tr);

      end

    end

  endtask

endclass : regmap_monitor

`endif