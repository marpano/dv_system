`ifndef _SCOREBOARD_REGMAP
`define _SCOREBOARD_REGMAP

`include "transaction_regmap.sv"

class regmap_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(regmap_scoreboard)

  uvm_analysis_imp #(regmap_transaction,
                     regmap_scoreboard) analysis_export;

  virtual dut_if dut_vif;

  // Reference model
  logic [7:0] expected_regs [0:4];

  int checked_reads = 0;
  int mismatches = 0;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    analysis_export = new("analysis_export", this);
    reset_model();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual dut_if)::get(
        this, "", "vif", dut_vif))
      `uvm_fatal("NOVIF", "Virtual interface not found")
  endfunction

  function void reset_model();

    expected_regs[0] = 8'h01;
    expected_regs[1] = 8'h00;
    expected_regs[2] = 8'h00;
    expected_regs[3] = 8'h00;
    expected_regs[4] = 8'h01;

  endfunction

  task run_phase(uvm_phase phase);

    forever begin
      @(negedge dut_vif.reset_n);
      reset_model();
    end

  endtask

  function void write(regmap_transaction tr);

    logic [7:0] expected_data;

    if (tr.wr_en) begin

      // Update reference model
      case (tr.addr)

        8'h00, 8'h01, 8'h02, 8'h03:
          expected_regs[tr.addr] = tr.wr_data;

        8'h04:
          expected_regs[4] = {6'b0, tr.wr_data[1:0]};

        default: begin
          // No readable storage to update
        end

      endcase

      `uvm_info("REGMAP_SB",
        $sformatf("WRITE: addr=0x%02h data=0x%02h",
                  tr.addr, tr.wr_data), UVM_LOW)

    end
    else begin

      // Calculate expected read data
      case (tr.addr)

        8'h00, 8'h01, 8'h02, 8'h03, 8'h04:
          expected_data = expected_regs[tr.addr];

        8'h05:
          expected_data = 8'hA5;

        8'h06:
          expected_data = 8'h00;

        8'h07:
          expected_data = dut_vif.I_adc_data;

        default:
          expected_data = 8'h00;

      endcase

      checked_reads++;

      // Compare expected and actual data
      if (tr.rd_data !== expected_data) begin

        mismatches++;

        `uvm_error("REGMAP_SB",
          $sformatf(
            "READ MISMATCH: addr=0x%02h expected=0x%02h actual=0x%02h",
            tr.addr, expected_data, tr.rd_data))

      end
      else begin

        `uvm_info("REGMAP_SB",
          $sformatf(
            "READ MATCH: addr=0x%02h expected=0x%02h actual=0x%02h",
            tr.addr, expected_data, tr.rd_data), UVM_LOW)

      end

    end

  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("REGMAP_SB",
      $sformatf("Checked reads: %0d | Mismatches: %0d",
                checked_reads, mismatches), UVM_LOW)

  endfunction

endclass : regmap_scoreboard

`endif