`ifndef _COVERAGE_REGMAP
`define _COVERAGE_REGMAP

`include "transaction_regmap.sv"

class regmap_coverage extends uvm_subscriber #(regmap_transaction);

  `uvm_component_utils(regmap_coverage)

  // Coverage 1: Escribir a direcciones no implementadas
  covergroup Cover_Register_add with function sample(
    bit [7:0] addr,
    bit wr_en
  );

    option.per_instance = 1;

    cp_addr: coverpoint addr iff (wr_en) {
      bins unregistered_addresses[] = {[8'h08:8'hFF]};
      ignore_bins registered_addresses = {[8'h00:8'h07]};
    }

  endgroup


  // Coverage 2: Acceder a direcciones no implementadas
  covergroup Cover_NoRegistered with function sample(
    bit [7:0] addr,
    bit wr_en
  );

    option.per_instance = 1;

    cp_addr: coverpoint addr {
      bins unregistered_addresses[] = {[8'h08:8'hFF]};
      ignore_bins registered_addresses = {[8'h00:8'h07]};
    }

    cp_operation: coverpoint wr_en {
      bins read_access  = {0};
      bins write_access = {1};
    }

    cross_addr_operation: cross cp_addr, cp_operation;

  endgroup


  // Coverage 3: Rangos
  covergroup Cover_Max_Min_Values with function sample(
    bit [7:0] addr,
    bit wr_en,
    bit [7:0] wr_data
  );

    option.per_instance = 1;

    cp_fir_coef0: coverpoint wr_data
      iff (wr_en && addr == 8'h00) {
        bins values[] = {[8'h00:8'hFF]};
      }

    cp_fir_coef1: coverpoint wr_data
      iff (wr_en && addr == 8'h01) {
        bins values[] = {[8'h00:8'hFF]};
      }

    cp_fir_coef2: coverpoint wr_data
      iff (wr_en && addr == 8'h02) {
        bins values[] = {[8'h00:8'hFF]};
      }

    cp_fir_div: coverpoint wr_data
      iff (wr_en && addr == 8'h03) {
        bins values[] = {[8'h00:8'hFF]};
      }

    cp_cic_coef: coverpoint wr_data[1:0]
      iff (wr_en && addr == 8'h04) {
        bins values[] = {[0:3]};
      }

  endgroup


  function new(string name, uvm_component parent);

    super.new(name, parent);

    Cover_Register_add   = new();
    Cover_NoRegistered   = new();
    Cover_Max_Min_Values = new();

  endfunction


  function void write(regmap_transaction t);

    Cover_Register_add.sample(
      t.addr,
      t.wr_en
    );

    Cover_NoRegistered.sample(
      t.addr,
      t.wr_en
    );

    Cover_Max_Min_Values.sample(
      t.addr,
      t.wr_en,
      t.wr_data
    );

  endfunction


  function void report_phase(uvm_phase phase);

    super.report_phase(phase);

    `uvm_info("REGMAP_COV",
      $sformatf("Cover_Register_add: %0.2f%%",
        Cover_Register_add.get_inst_coverage()),
      UVM_LOW)

    `uvm_info("REGMAP_COV",
      $sformatf("Cover_NoRegistered: %0.2f%%",
        Cover_NoRegistered.get_inst_coverage()),
      UVM_LOW)

    `uvm_info("REGMAP_COV",
      $sformatf("Cover_Max_Min_Values: %0.2f%%",
        Cover_Max_Min_Values.get_inst_coverage()),
      UVM_LOW)

  endfunction

endclass : regmap_coverage

`endif