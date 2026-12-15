`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "dut_if.sv"
`include "lib_test.sv"
`include "checkers_regmap.sv"

module top;

  // Interface instantiation
  dut_if dut_if();

checkers_regmap regmap_chk(dut_if);

  // DUT instantiation
  reg_block dut(
    .clk(dut_if.clk),
    .rst_n(dut_if.reset_n),
    .req(dut_if.req),
    .wr_en(dut_if.wr_en),
    .addr(dut_if.addr),
    .wr_data(dut_if.wr_data),
    .rd_data(dut_if.rd_data),
    .I_adc_data(dut_if.I_adc_data),
    .O_coef0(dut_if.O_coef0),
    .O_coef1(dut_if.O_coef1),
    .O_coef2(dut_if.O_coef2),
    .O_coef_div(dut_if.O_coef_div),
    .O_decimation_ratio(dut_if.O_decimation_ratio),
    .O_conv_en(dut_if.O_conv_en)
  );

  // Clock generation: period = 2 ns
  initial begin
    dut_if.clk = 0;
    forever #1 dut_if.clk = ~dut_if.clk;
  end

  // Reset and input initialization
  initial begin
    dut_if.reset_n = 0;
    dut_if.req = 0;
    dut_if.wr_en = 0;
    dut_if.addr = 0;
    dut_if.wr_data = 0;
    dut_if.I_adc_data = 0;

    repeat (5) @(negedge dut_if.clk);
    dut_if.reset_n = 1;
  end

  // Waveform generation
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
    $shm_open("waves.shm");
    $shm_probe("ASM");
  end

  // UVM initialization
  initial begin
    uvm_config_db#(virtual dut_if)::set(
      null, "*", "vif", dut_if
    );

    run_test();
  end

endmodule : top