
interface FIFO_if(clk);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
 // ===== Signals =====
   bit rst_n;
   bit wr_en, rd_en;
   bit [FIFO_WIDTH-1:0] data_in;
   bit [FIFO_WIDTH-1:0] data_out;
   bit wr_ack, overflow;
   bit full, empty, almostfull, almostempty, underflow;
    input bit  clk;
    // ===== Modports =====
    // DUT: signals driven by DUT (outputs) and received by DUT (inputs)
    modport DUT (
        input  clk, rst_n, wr_en, rd_en, data_in,
        output data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow
    );

    // TEST: signals driven by testbench (inputs to DUT)
    modport TEST (
        output rst_n, wr_en, rd_en, data_in,
        input  data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow, clk
    );

    // MONITOR: observes everything (read-only)
    modport MONITOR (
        input clk, rst_n, wr_en, rd_en, data_in,
              data_out, wr_ack, overflow, full, empty, almostfull, almostempty, underflow
    );

endinterface
