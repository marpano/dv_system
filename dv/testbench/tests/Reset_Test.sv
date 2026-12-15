`ifndef _RESET_TEST
`define _RESET_TEST

class Reset_Test extends base_test;

  `uvm_component_utils(Reset_Test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);

    regmap_sequence seq;

    phase.raise_objection(this);

    `uvm_info("RESET_TEST",
      "Starting register reset test", UVM_LOW)

    wait_reset();

    seq = regmap_sequence::type_id::create("seq");

    // Read all implemented registers after reset
    for (int i = 0; i < 8; i++) begin

      seq.wr_en   = 1'b0;
      seq.addr    = i[7:0];
      seq.wr_data = 8'h00;

      seq.start(env.regmap_agt.sqr);

      `uvm_info("RESET_TEST",
        $sformatf("Register 0x%02h: read value = 0x%02h",
                  seq.addr, seq.rd_data),
        UVM_LOW)

    end

    `uvm_info("RESET_TEST",
      "Register reset test completed", UVM_LOW)

    phase.drop_objection(this);

  endtask

endclass : Reset_Test

`endif