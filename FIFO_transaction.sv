package FIFO_transaction_pkg;

  // ===============================
  // FIFO Transaction Class
  // ===============================
  class FIFO_transaction;

    // ------------------------------------
    // FIFO inputs and outputs (as variables)
    // ------------------------------------
    rand bit              rst_n;
    rand bit              wr_en;
    rand bit              rd_en;
    rand bit [15:0]       data_in;    // assuming FIFO_WIDTH = 16
         bit [15:0]       data_out;
         bit              wr_ack;
         bit              overflow;
         bit              full;
         bit              empty;
         bit              almostfull;
         bit              almostempty;
         bit              underflow;

    // ------------------------------------
    // Additional control variables
    // ------------------------------------
    int RD_EN_ON_DIST;   // distribution percentage for read enable = 1
    int WR_EN_ON_DIST;   // distribution percentage for write enable = 1

    // ------------------------------------
    // Constructor
    // ------------------------------------
    function new(int rd_dist = 30, int wr_dist = 70);
      this.RD_EN_ON_DIST = rd_dist;
      this.WR_EN_ON_DIST = wr_dist;
    endfunction

    // ------------------------------------
    // Constraints
    // ------------------------------------

    // (1) Assert reset less often
    constraint c_rst_n_low {
      rst_n dist { 0 := 5, 1 := 95 };  
    }

    // (2) Constrain write enable (wr_en)
    constraint c_wr_en {
      wr_en dist { 1 := WR_EN_ON_DIST, 0 := (100 - WR_EN_ON_DIST) };
    }

    // (3) Constrain read enable (rd_en)
    constraint c_rd_en {
      rd_en dist { 1 := RD_EN_ON_DIST, 0 := (100 - RD_EN_ON_DIST) };
    }

  endclass : FIFO_transaction

endpackage : FIFO_transaction_pkg
