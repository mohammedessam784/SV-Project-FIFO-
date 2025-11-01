

module FIFO_monitor (FIFO_if.MONITOR F_if);

 // ========================================
  // 1. Create objects of 3 different classes
  // ========================================
  import FIFO_transaction_pkg::*;
  import FIFO_scoreboard_pkg::*;
  import FIFO_coverage_pkg::*;
  import shared_pkg::*;

  FIFO_transaction F_mon_txn;
  FIFO_scoreboard  F_sb;
  FIFO_coverage    F_cvg;

  // ========================================
  // 2. Initial block to sample interface data
  // ========================================
  initial begin
    // Create class objects
    F_mon_txn = new();
    F_sb      = new();
    F_cvg     = new();

    forever begin
      // Wait for negative edge of clock
      wait (event_tb.triggered);
      @(negedge F_if.clk);
      // Sample input and output signals from the interface
      F_mon_txn.data_in      = F_if.data_in;
      F_mon_txn.wr_en        = F_if.wr_en;
      F_mon_txn.rd_en        = F_if.rd_en;
      F_mon_txn.rst_n        = F_if.rst_n;
/////////////////// 
      F_mon_txn.data_out     = F_if.data_out;
      F_mon_txn.wr_ack       = F_if.wr_ack;
      F_mon_txn.overflow     = F_if.overflow;
      F_mon_txn.full         = F_if.full;
      F_mon_txn.empty        = F_if.empty;
      F_mon_txn.almostfull   = F_if.almostfull;
      F_mon_txn.almostempty  = F_if.almostempty;
      F_mon_txn.underflow    = F_if.underflow;

      // ========================================
      // fork-join for coverage + scoreboard check
      // ========================================
      fork
        begin
          F_cvg.sample_data(F_mon_txn);
        end
        begin
          F_sb.check_data(F_mon_txn);
        end
      join

      // ========================================
      // 4. Check for test_finished signal
      // ========================================
      if (test_finished) begin
        $display("==============================================");
        $display("Simulation finished!");
        $display("Correct transactions : %0d", correct_count);
        $display("Error transactions   : %0d", error_count);
        $display("==============================================");
        $stop;
      end
    end
  end

endmodule
