module FIFO_tb (FIFO_if.TEST F_if);

  // ======================================
  // 1. Imports
  // ======================================
  import FIFO_transaction_pkg::*;
  import shared_pkg::*;

  // ======================================
  // 2. Create a transaction object
  // ======================================
  FIFO_transaction F_txn;

  // ======================================
  // 3. Initialize and reset DUT
  // ======================================
  initial begin
    F_txn = new();      // Create transaction object

    // Initialize signals
    F_if.rst_n    = 0;
    F_if.wr_en    = 0;
    F_if.rd_en    = 0;
    F_if.data_in  = 0;

    test_finished = 0;
    correct_count = 0;
    error_count   = 0;
    // Apply reset
     ->event_tb;
    repeat (3) @(negedge F_if.clk);
    F_if.rst_n = 1;
    F_if.wr_en    = 0;
    F_if.rd_en    = 0;
    $display("[%0t]  DUT Reset complete", $time);

    // ======================================
    // 4. Start random stimulus generation
    // ======================================
      assert(F_txn.randomize()) ;
      // Apply randomized inputs to the interface
      F_if.rst_n   = F_txn.rst_n;
      F_if.wr_en   = 1;
      F_if.rd_en   = 0;
      F_if.data_in = F_txn.data_in;
      ->event_tb;
      @(negedge F_if.clk);
    repeat (2000) begin   // run 200 random cycles (you can adjust)
      // Randomize transaction object

      

      assert(F_txn.randomize()) ;
      // Apply randomized inputs to the interface
      F_if.rst_n   = F_txn.rst_n;
      F_if.wr_en   = F_txn.wr_en;
      F_if.rd_en   = F_txn.rd_en;
      F_if.data_in = F_txn.data_in;
      ->event_tb;
      @(negedge F_if.clk);
      
    end

    // ======================================
    // 5. End of test
    // ======================================
  
    
    test_finished = 1;
    ->event_tb;
  
    
  end

endmodule
