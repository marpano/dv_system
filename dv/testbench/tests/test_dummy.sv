
class test_dummy extends base_test;

  `uvm_component_utils(test_dummy)

  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction

  task run_phase(uvm_phase phase);

    regmap_sequence seq;

    phase.raise_objection(this);

    `uvm_info(get_name(), "  ** TEST **", UVM_LOW)

    wait_reset();

    seq = regmap_sequence::type_id::create("seq");

    // Write operation
    seq.wr_en   = 1'b1;
    seq.addr    = 8'h00;
    seq.wr_data = 8'h25;

    seq.start(env.regmap_agt.sqr);

    `uvm_info("TEST", "Write operation completed", UVM_LOW)

    // Read operation
    seq.wr_en   = 1'b0;
    seq.addr    = 8'h00;
    seq.wr_data = 8'h00;

    seq.start(env.regmap_agt.sqr);

    `uvm_info("TEST",
      $sformatf("Read data: 0x%02h", seq.rd_data),
      UVM_LOW)

    // Check result
    if (seq.rd_data !== 8'h25)
      `uvm_fatal("TEST", "Read data does not match written data")
    else
      `uvm_info("TEST", "Register access successful", UVM_LOW)

    // Read CONTROL
    seq.wr_en   = 1'b0;
    seq.addr    = 8'h06;
    seq.wr_data = 8'h00;
    seq.start(env.regmap_agt.sqr);

    // Read CHIP_ID
    seq.wr_en   = 1'b0;
    seq.addr    = 8'h05;
    seq.wr_data = 8'h00;
    seq.start(env.regmap_agt.sqr);

    // Read CIC_COEF
    seq.wr_en   = 1'b0;
    seq.addr    = 8'h04;
    seq.wr_data = 8'h00;
    seq.start(env.regmap_agt.sqr);

    #100us;

    phase.drop_objection(this);

  endtask

endclass : test_dummy
