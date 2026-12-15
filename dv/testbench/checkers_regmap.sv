`ifndef _CHECKERS_REGMAP
`define _CHECKERS_REGMAP

module checkers_regmap(dut_if vif);

  import uvm_pkg::*;

  // Checker 1: CONTROL read value
  Reading_always_0_CONTROL:
    assert property (
      @(posedge vif.clk)
      disable iff (!vif.reset_n)
      (vif.req && !vif.wr_en && vif.addr == 8'h06)
      |-> (vif.rd_data === 8'h00)
    )
    else
      `uvm_error("CHECKER_CONTROL",
                 "CONTROL read value must be 0x00")

  // Checker 2: CHIP_ID read value
  Reading_always_0xA5_CHIP_ID:
    assert property (
      @(posedge vif.clk)
      disable iff (!vif.reset_n)
      (vif.req && !vif.wr_en && vif.addr == 8'h05)
      |-> (vif.rd_data === 8'hA5)
    )
    else
      `uvm_error("CHECKER_CHIP_ID",
                 "CHIP_ID read value must be 0xA5")

  // Checker 3: CIC_COEF valid read range
  Reading_always_0_up_to_3_CIC_COEF:
    assert property (
      @(posedge vif.clk)
      disable iff (!vif.reset_n)
      (vif.req && !vif.wr_en && vif.addr == 8'h04)
      |-> (vif.rd_data inside {[8'h00:8'h03]})
    )
    else
      `uvm_error("CHECKER_CIC_COEF",
                 "CIC_COEF read value must be between 0 and 3")

endmodule : checkers_regmap

`endif