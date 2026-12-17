
`ifndef _WRITTING_READING_FIR_COEF_0
`define _WRITTING_READING_FIR_COEF_0

class Writting_Reading_FIR_COEF_0 extends base_test;

  `uvm_component_utils(Writting_Reading_FIR_COEF_0)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);

    regmap_sequence seq;

    phase.raise_objection(this);

    `uvm_info("FIR_COEF_0_TEST",
      "Starting FIR_COEF_0 write/read test", UVM_LOW)

    wait_reset();

    seq = regmap_sequence::type_id::create("seq");

    repeat (100) begin

      // Randomized write operation
      if (!seq.randomize() with {
        wr_en == 1'b1;
        addr  == 8'h00;
      })
        `uvm_fatal("RAND", "Randomization failed")

      seq.start(env.regmap_agt.sqr);

      // Read operation
      seq.wr_en   = 1'b0;
      seq.addr    = 8'h00;
      seq.wr_data = 8'h00;

      seq.start(env.regmap_agt.sqr);

    end

    // COVERAGE IMPROVEMENT 1: FIR registers


    `uvm_info("COVERAGE_IMPROVEMENT",
      "Starting exhaustive FIR register test", UVM_LOW)

    for (int reg_addr = 0; reg_addr < 4; reg_addr++) begin

      for (int value = 0; value < 256; value++) begin

        // Write operation
        seq.wr_en   = 1'b1;
        seq.addr    = reg_addr[7:0];
        seq.wr_data = value[7:0];

        seq.start(env.regmap_agt.sqr);

        // Read operation
        seq.wr_en   = 1'b0;
        seq.addr    = reg_addr[7:0];
        seq.wr_data = 8'h00;

        seq.start(env.regmap_agt.sqr);

      end

    end

    // COVERAGE IMPROVEMENT 2: CIC_COEF register

    `uvm_info("COVERAGE_IMPROVEMENT",
      "Starting exhaustive CIC_COEF test", UVM_LOW)

    for (int value = 0; value < 4; value++) begin

      // Write operation
      seq.wr_en   = 1'b1;
      seq.addr    = 8'h04;
      seq.wr_data = value[7:0];

      seq.start(env.regmap_agt.sqr);

      // Read operation
      seq.wr_en   = 1'b0;
      seq.addr    = 8'h04;
      seq.wr_data = 8'h00;

      seq.start(env.regmap_agt.sqr);

    end

    // COVERAGE IMPROVEMENT 3: CONTROL register

    `uvm_info("COVERAGE_IMPROVEMENT",
      "Starting CONTROL register test", UVM_LOW)

    // Enable and disable conversion
    for (int value = 1; value >= 0; value--) begin

      seq.wr_en   = 1'b1;
      seq.addr    = 8'h06;
      seq.wr_data = value[7:0];

      seq.start(env.regmap_agt.sqr);

      // Check CONTROL output
      if (env.dut_vif.O_conv_en !== value[0])
        `uvm_error("CONTROL_TEST",
          "Unexpected conversion enable output")

      // Check that CONTROL always reads zero
      seq.wr_en   = 1'b0;
      seq.addr    = 8'h06;
      seq.wr_data = 8'h00;

      seq.start(env.regmap_agt.sqr);

    end

    // COVERAGE IMPROVEMENT 4: ADC input and OUTPUT

    `uvm_info("COVERAGE_IMPROVEMENT",
      "Starting ADC input and OUTPUT test", UVM_LOW)

    for (int value = 0; value < 256; value++) begin

      // Change ADC input away from sampling edge
      @(negedge env.dut_vif.clk);
      env.dut_vif.I_adc_data = value[7:0];

      // Read OUTPUT register
      seq.wr_en   = 1'b0;
      seq.addr    = 8'h07;
      seq.wr_data = 8'h00;

      seq.start(env.regmap_agt.sqr);

    end

    // Return ADC input to its initial value
    @(negedge env.dut_vif.clk);
    env.dut_vif.I_adc_data = 8'h00;

    `uvm_info("COVERAGE_IMPROVEMENT",
      "Additional coverage tests completed", UVM_LOW)

    `uvm_info("FIR_COEF_0_TEST",
      "FIR_COEF_0 write/read test completed", UVM_LOW)

    phase.drop_objection(this);

  endtask

endclass : Writting_Reading_FIR_COEF_0

`endif
