`ifndef _DUT_IF
`define _DUT_IF

interface dut_if();

  // Clock and reset
  logic clk;
  logic reset_n;

  // Register access signals
  logic req;
  logic wr_en;
  logic [7:0] addr;
  logic [7:0] wr_data;
  logic [7:0] rd_data;

  // ADC input data
  logic signed [7:0] I_adc_data;

  // Register outputs
  logic signed [7:0] O_coef0;
  logic signed [7:0] O_coef1;
  logic signed [7:0] O_coef2;
  logic signed [7:0] O_coef_div;
  logic [1:0] O_decimation_ratio;
  logic O_conv_en;

endinterface

`endif // _DUT_IF