
`ifndef _TRANSACTION_REGMAP
`define _TRANSACTION_REGMAP

class regmap_transaction extends uvm_sequence_item;

  rand bit wr_en;
  rand bit [7:0] addr;
  rand bit [7:0] wr_data;

  logic [7:0] rd_data;

  `uvm_object_utils_begin(regmap_transaction)
    `uvm_field_int(wr_en, UVM_ALL_ON)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(wr_data, UVM_ALL_ON)
    `uvm_field_int(rd_data, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "regmap_transaction");
    super.new(name);
  endfunction

endclass : regmap_transaction

`endif