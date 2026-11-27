
`ifndef _DRIVER_REGMAP
`define _DRIVER_REGMAP

`include "transaction_regmap.sv"

class regmap_driver extends uvm_driver #(regmap_transaction);

  `uvm_component_utils(regmap_driver)

  virtual dut_if dut_vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual dut_if)::get(
        this, "", "vif", dut_vif))
      `uvm_fatal("NOVIF", "Virtual interface not found")
  endfunction

  task run_phase(uvm_phase phase);

    regmap_transaction tr;

    wait(dut_vif.reset_n == 1'b1);

    forever begin

      seq_item_port.get_next_item(tr);

      drive_transaction(tr);

      seq_item_port.item_done();

    end

  endtask

  task drive_transaction(regmap_transaction tr);

    @(negedge dut_vif.clk);

    dut_vif.req     = 1'b1;
    dut_vif.wr_en   = tr.wr_en;
    dut_vif.addr    = tr.addr;
    dut_vif.wr_data = tr.wr_data;

    @(posedge dut_vif.clk);

    if (!tr.wr_en)
      tr.rd_data = dut_vif.rd_data;

    @(negedge dut_vif.clk);

    dut_vif.req     = 1'b0;
    dut_vif.wr_en   = 1'b0;
    dut_vif.addr    = 8'h00;
    dut_vif.wr_data = 8'h00;

  endtask

endclass : regmap_driver

`endif