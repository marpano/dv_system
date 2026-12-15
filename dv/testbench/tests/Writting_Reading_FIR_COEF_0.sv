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

    `uvm_info("FIR_COEF_0_TEST",
      "FIR_COEF_0 write/read test completed", UVM_LOW)

    phase.drop_objection(this);

  endtask

endclass : Writting_Reading_FIR_COEF_0

`endif