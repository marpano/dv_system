
`include "agent_regmap.sv"
`include "scoreboard_regmap.sv"
`include "coverage_regmap.sv"

class environment extends uvm_env;

  `uvm_component_utils(environment)

  virtual dut_if dut_vif;

  regmap_agent regmap_agt;
  regmap_scoreboard regmap_sb;
  regmap_coverage regmap_cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual dut_if)::get(
        this, "", "vif", dut_vif))
      `uvm_fatal("NOVIF", "Virtual interface not found")

    regmap_agt = regmap_agent::type_id::create(
        "regmap_agt", this);

    regmap_sb = regmap_scoreboard::type_id::create(
        "regmap_sb", this);

    regmap_cov = regmap_coverage::type_id::create(
      "regmap_cov", this);

  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    regmap_agt.ap.connect(regmap_sb.analysis_export);
    regmap_agt.ap.connect(regmap_cov.analysis_export);

  endfunction

endclass : environment

