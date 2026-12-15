`ifndef _WRITTTING_UNREGISTERED
`define _WRITTTING_UNREGISTERED

class Writtting_Unregistered extends base_test;

  `uvm_component_utils(Writtting_Unregistered)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);

    regmap_sequence seq;
    bit [7:0] unregistered_addr;

    phase.raise_objection(this);

    `uvm_info("UNREGISTERED_TEST",
      "Starting unregistered addresses test", UVM_LOW)

    wait_reset();

    seq = regmap_sequence::type_id::create("seq");

    repeat (100) begin

      // Randomized write to an unimplemented address
      if (!seq.randomize() with {
        wr_en == 1'b1;
        addr inside {[8'h08:8'hFF]};
      })
        `uvm_fatal("RAND", "Randomization failed")

      unregistered_addr = seq.addr;

      seq.start(env.regmap_agt.sqr);

      // Read the same unimplemented address
      seq.wr_en   = 1'b0;
      seq.addr    = unregistered_addr;
      seq.wr_data = 8'h00;

      seq.start(env.regmap_agt.sqr);

      // Check that implemented register read values
      // have not changed
      for (int i = 0; i < 8; i++) begin

        seq.wr_en   = 1'b0;
        seq.addr    = i[7:0];
        seq.wr_data = 8'h00;

        seq.start(env.regmap_agt.sqr);

      end

      // Check the write-only CONTROL output
      if (env.dut_vif.O_conv_en !== 1'b0)
        `uvm_error("UNREGISTERED_TEST",
          "CONTROL output changed unexpectedly")

    end

    `uvm_info("UNREGISTERED_TEST",
      "Unregistered addresses test completed", UVM_LOW)

    phase.drop_objection(this);

  endtask

endclass : Writtting_Unregistered

`endif