package FIFO_scoreboard_pkg;

  // ========================================
  // a) Import the FIFO_transaction package
  // ========================================
  import FIFO_transaction_pkg::*;
  import shared_pkg::*; // for error_count and correct_count

  
  class FIFO_scoreboard;

    bit [15:0] data_out_ref;
    
    bit empty_ref=1;
    bit full_ref;
    bit [15:0] fifo_mem[$]; 
    int FIFO_DEPTH = 8;

    
    task check_data(FIFO_transaction tr);
      // Step 1: update reference model
       reference_model(tr);
      // Step 2: compare only data_out (flags already asserted inside DUT)
      if (tr.data_out != data_out_ref) begin
        error_count++;
        $display("[%0t][ERROR][SCOREBOARD] Data mismatch! Expected = %0h, Got = %0h",
                  $time, data_out_ref, tr.data_out);
      end 
      else begin
        correct_count++;
        $display("[%0t][SCOREBOARD] Data match!  Got = %0h",
                  $time, tr.data_out);
      end
      
    endtask


    // ----------------------------------------
    // c.2) reference_model method
    // ----------------------------------------
    function void reference_model(FIFO_transaction tr);
      // Simulate FIFO behavior in SystemVerilog queue
       if (!tr.rst_n) begin 
                fifo_mem.delete(); 
                 data_out_ref =0;
       end 
       else begin

      // Write operation
     if (tr.wr_en) begin
        if (!full_ref) begin
          fifo_mem.push_back(tr.data_in);
        end
        // else: overflow (ignored here — design assertions will catch)
      end

      // Read operation
      if (tr.rd_en) begin
        if (!empty_ref) begin
          data_out_ref = fifo_mem.pop_front();
        end 
      end
     end
     empty_ref=fifo_mem.size()?0:1;
     full_ref=(fifo_mem.size()==8);
    endfunction

  endclass : FIFO_scoreboard

endpackage : FIFO_scoreboard_pkg


/*package FIFO_scoreboard_pkg;

  // ========================================
  // a) Import the FIFO_transaction package
  // ========================================
  import FIFO_transaction_pkg::*;
  import shared_pkg::*; //  error_count  correct_count

  // ========================================
  // FIFO Scoreboard Class Definition
  // ========================================
  class FIFO_scoreboard;

    // ----------------------------------------
    // b) Reference model variables
    // ----------------------------------------
    bit [15:0] data_out_ref;
    bit        wr_ack_ref;
    bit        overflow_ref;
    bit        full_ref;
    bit        empty_ref;
    bit        almostfull_ref;
    bit        almostempty_ref;
    bit        underflow_ref;

    // Internal state variables for the model
    bit [15:0] fifo_mem[$]; // queue FIFO
    int        FIFO_DEPTH = 8;

    // ----------------------------------------
    // c.1) check_data method
    // ----------------------------------------
    function void check_data(FIFO_transaction tr);
      // Call reference model
      reference_model(tr);

      // Compare DUT outputs with reference outputs
      if ((tr.data_out     !== data_out_ref)   //  ||
          // (tr.wr_ack       !== wr_ack_ref)       ||
          // (tr.overflow     !== overflow_ref)     ||
          // (tr.full         !== full_ref)         ||
          // (tr.empty        !== empty_ref)        ||
          // (tr.almostfull   !== almostfull_ref)   ||
          // (tr.almostempty  !== almostempty_ref)  ||
          // (tr.underflow    !== underflow_ref)
          )begin

        error_count++;
        $display("[ERROR] @%0t FIFO mismatch! Expected: data_out=%0h full=%0b empty=%0b, Got: data_out=%0h full=%0b empty=%0b",
                  $time, data_out_ref, full_ref, empty_ref,
                  tr.data_out, tr.full, tr.empty);
      end
      else begin
        correct_count++;
      end
    endfunction


    // ----------------------------------------
    // c.2) reference_model method
    // ----------------------------------------
    function void reference_model(FIFO_transaction tr);
      // Default outputs
      wr_ack_ref       = 0;
      overflow_ref     = 0;
      underflow_ref    = 0;

      // Write logic
      if (tr.wr_en) begin
        if (fifo_mem.size() < FIFO_DEPTH) begin
          fifo_mem.push_back(tr.data_in);
          wr_ack_ref = 1;
        end
        else begin
          overflow_ref = 1;
        end
      end

      // Read logic
      if (tr.rd_en) begin
        if (fifo_mem.size() > 0) begin
          data_out_ref = fifo_mem.pop_front();
        end
        else begin
          underflow_ref = 1;
        end
      end
      else if (fifo_mem.size() > 0) begin
        data_out_ref = fifo_mem[0];
      end
      else begin
        data_out_ref = '0;
      end

      // Status flags
      full_ref        = (fifo_mem.size() == FIFO_DEPTH);
      empty_ref       = (fifo_mem.size() == 0);
      almostfull_ref  = (fifo_mem.size() == FIFO_DEPTH - 1);
      almostempty_ref = (fifo_mem.size() == 1);
    endfunction

  endclass : FIFO_scoreboard

endpackage : FIFO_scoreboard_pkg
*/