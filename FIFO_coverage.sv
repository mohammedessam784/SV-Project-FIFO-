package FIFO_coverage_pkg;

  // ==========================================
  // a) Import the previous transaction package
  // ==========================================
  import FIFO_transaction_pkg::*;

  // ==========================================
  // b) Define the coverage class
  // ==========================================
  class FIFO_coverage;

    // Object of FIFO_transaction to hold sampled data
    FIFO_transaction F_cvg_txn;

    // ------------------------------------------
    // c & d) Define the covergroup inside the constructor
    // ------------------------------------------
    covergroup FIFO_cg ;

      // ------------- Coverpoints -------------

      // Control signals
      cp_wr_en   : coverpoint F_cvg_txn.wr_en;
      cp_rd_en   : coverpoint F_cvg_txn.rd_en;

      // Output control signals (excluding data_out)
      cp_wr_ack      : coverpoint F_cvg_txn.wr_ack;
      cp_overflow    : coverpoint F_cvg_txn.overflow;
      cp_full        : coverpoint F_cvg_txn.full;
      cp_empty       : coverpoint F_cvg_txn.empty;
      cp_almostfull  : coverpoint F_cvg_txn.almostfull;
      cp_almostempty : coverpoint F_cvg_txn.almostempty;
      cp_underflow   : coverpoint F_cvg_txn.underflow;

      // ------------- Cross Coverage -------------
      // Cross coverage between write/read enable and each control signal
      cross_wr_rd_wr_ack      : cross cp_wr_en, cp_rd_en, cp_wr_ack
      {
        ignore_bins wr_ack_1 = binsof(cp_wr_en )intersect{0} && binsof(cp_wr_ack)intersect{1} ;
      }
      cross_wr_rd_overflow    : cross cp_wr_en, cp_rd_en, cp_overflow
      {
        ignore_bins overflow_1 = binsof(cp_wr_en )intersect{0} && binsof(cp_overflow)intersect{1} ;
      }
      cross_wr_rd_full        : cross cp_wr_en, cp_rd_en, cp_full
      {
         ignore_bins full_1 = binsof(cp_rd_en)intersect{1} && binsof(cp_full)intersect{1} ;
      }
      cross_wr_rd_empty       : cross cp_wr_en, cp_rd_en, cp_empty;
      cross_wr_rd_almostfull  : cross cp_wr_en, cp_rd_en, cp_almostfull;
      cross_wr_rd_almostempty : cross cp_wr_en, cp_rd_en, cp_almostempty;
      cross_wr_rd_underflow   : cross cp_wr_en, cp_rd_en, cp_underflow
      {
        ignore_bins underflow_1 = binsof(cp_rd_en)intersect{0} && binsof(cp_underflow)intersect{1};
      }

    endgroup : FIFO_cg


    // ------------------------------------------
    // d) Constructor
    // ------------------------------------------
    function new();
      // Create the covergroup instance
      FIFO_cg = new();
    endfunction


    // ------------------------------------------
    // e) Sampling function
    // ------------------------------------------
    function void sample_data(FIFO_transaction F_txn);
      // 1. Assign input transaction to internal object
      this.F_cvg_txn = F_txn;

      // 2. Trigger the sampling
      //if(F_txn.rst_n)
      FIFO_cg.sample();

    endfunction

  endclass : FIFO_coverage

endpackage : FIFO_coverage_pkg
