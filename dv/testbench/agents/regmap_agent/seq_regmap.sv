


`ifndef _SEQ_REGMAP
`define _SEQ_REGMAP

`include "transaction_regmap.sv"

// Sequencer
typedef uvm_sequencer #(regmap_transaction) regmap_sequencer;

// Basic register access sequence
class regmap_sequence extends uvm_sequence #(regmap_transaction);

  `uvm_object_utils(regmap_sequence)

  rand bit wr_en;
  rand bit [7:0] addr;
  rand bit [7:0] wr_data;

  logic [7:0] rd_data;

  function new(string name = "regmap_sequence");
    super.new(name);
  endfunction

  task body();

    regmap_transaction tr;

    tr = regmap_transaction::type_id::create("tr");

    start_item(tr);

    tr.wr_en   = wr_en;
    tr.addr    = addr;
    tr.wr_data = wr_data;

    finish_item(tr);

    if (!wr_en)
      rd_data = tr.rd_data;

  endtask

endclass : regmap_sequence

`endif
