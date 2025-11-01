////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(data_in, wr_en, rd_en, clk, rst_n, full, empty, almostfull, almostempty, wr_ack, overflow, underflow, data_out);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
input [FIFO_WIDTH-1:0] data_in;
input clk, rst_n, wr_en, rd_en;
output reg [FIFO_WIDTH-1:0] data_out;
output reg wr_ack, overflow, underflow;
output full, empty, almostfull, almostempty;
 
localparam max_fifo_addr = $clog2(FIFO_DEPTH);//3

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		wr_ptr <= 0;
        overflow <= 0;
        wr_ack <= 0;
	end
	else if (wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= data_in;
		wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		wr_ack <= 0; 
		if (full & wr_en)
			overflow <= 1;
		else
			overflow <= 0;
	end
end

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		rd_ptr <= 0;
        underflow <= 0;
        data_out <=0;
	end
	else if (rd_en && count != 0) begin
		data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
    end
    else begin
     //underflow = (empty && rd_en)
        if (empty && rd_en)
			underflow <= 1;
		else
			underflow <= 0;
     end       
	
end

always @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({wr_en, rd_en} == 2'b10) && !full) begin
			count <= count + 1;
        end  
		else if ( ({wr_en, rd_en} == 2'b01) && !empty) begin
			  count <= count - 1;
        end 
        else if	( ({wr_en, rd_en} == 2'b11) && full) begin
			count <= count - 1;
        end  
		else if ( ({wr_en, rd_en} == 2'b11) && empty) begin
			  count <= count + 1;
        end

	end
end

assign full = (count == FIFO_DEPTH)? 1 : 0;
assign empty = (count == 0)? 1 : 0;
assign almostfull = (count == FIFO_DEPTH-1)? 1 : 0; //edited
assign almostempty = (count == 1)? 1 : 0;



`ifdef SIM

always_comb begin 
if(!rst_n) 
a_reset: assert final(wr_ptr==0 && rd_ptr==0 && count==0); 
end 
assert_Wr_Ack: assert property (@(posedge clk)
  disable iff(!rst_n)  wr_en && !full  |=>  wr_ack
) ;

assert_overflow_flag: assert property ( @(posedge clk)
   disable iff(!rst_n)   (full && wr_en)  |=>(overflow == 1)) ;


 assert_underflow_flag: assert property ( @(posedge clk)
    disable iff(!rst_n)  (empty && rd_en)  |=>(underflow == 1)) ;    
 always_comb begin
    if ($time > 10) begin
  assert_count_range: assert((count <= FIFO_DEPTH) && (count >= 0));
  assert_full_flag:    assert (full == (count == FIFO_DEPTH));
  assert_empty_flag:       assert (empty == (count == 0));
  assert_almostfull_flag:  assert (almostfull == (count == FIFO_DEPTH-1));
  assert_almostempty_flag: assert (almostempty == (count == 1));
 end 
end 
assert_wr_ptr_wrap: assert property (@(posedge clk)
    disable iff (!rst_n)
    (wr_en && !full && wr_ptr == FIFO_DEPTH-1) |=> (wr_ptr == 0)
) ;

// Read pointer wraparound
assert_rd_ptr_wrap: assert property (@(posedge clk)
    disable iff (!rst_n)
    (rd_en && !empty && rd_ptr == FIFO_DEPTH-1) |=> (rd_ptr == 0)
) ;


`endif  // SIM

endmodule

// ASSERTIONS (Only active in simulation)
/*
`ifdef SIM

always_comb begin 
if(!rst_n) 
a_reset: assert final(wr_ptr==0 && rd_ptr==0 && count==0); 
end 

assert_Wr_Ack: assert property (@(posedge clk)
  disable iff(!rst_n)  wr_en && full  |=>  wr_ack
) ;


assert_count_range: assert property (@(posedge clk)
    (count <= FIFO_DEPTH) && (count >= 0)
) 

assert_full_flag: assert property (@(posedge clk)
    full == (count == FIFO_DEPTH)
)


`endif  // SIM

endmodule
*/
/*

assert_full_flag: assert property (@(posedge clk)
    full == (count == FIFO_DEPTH)
) 

// ------------------------------
// Check empty flag correctness
// ------------------------------
assert_empty_flag: assert property (@(posedge clk)
    empty == (count == 0)
) else $error("❌ empty flag mismatch! count=%0d empty=%b", count, empty);

// ------------------------------
// Check almostfull correctness
// ------------------------------
assert_almostfull_flag: assert property (@(posedge clk)
    almostfull == (count == FIFO_DEPTH-2)
) else $error("❌ almostfull flag mismatch! count=%0d almostfull=%b", count, almostfull);

// ------------------------------
// Check almostempty correctness
// ------------------------------
assert_almostempty_flag: assert property (@(posedge clk)
    almostempty == (count == 1)
) else $error("❌ almostempty flag mismatch! count=%0d almostempty=%b", count, almostempty);

// ------------------------------
// Check underflow correctness
// ------------------------------
assert_underflow_flag: assert property (@(posedge clk)
    underflow == (empty && rd_en)
) else $error("❌ underflow flag mismatch! empty=%b rd_en=%b underflow=%b", empty, rd_en, underflow);

// ------------------------------
// Check overflow correctness
// ------------------------------
assert_overflow_flag: assert property (@(posedge clk)
    overflow == (full && wr_en)
) else $error("❌ overflow flag mismatch! full=%b wr_en=%b overflow=%b", full, wr_en, overflow);
*/
/*
module FIFO(
    data_in, wr_en, rd_en, clk, rst_n,
    full, empty, almostfull, almostempty,
    wr_ack, overflow, underflow, data_out
);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;

input  [FIFO_WIDTH-1:0] data_in;
input  clk, rst_n, wr_en, rd_en;
output reg [FIFO_WIDTH-1:0] data_out;
output reg wr_ack, overflow;
output full, empty, almostfull, almostempty, underflow;

localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];
reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

// ============================================
// WRITE LOGIC
// ============================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        wr_ptr <= 0;
    end
    else if (wr_en && count < FIFO_DEPTH) begin
        mem[wr_ptr] <= data_in;
        wr_ack <= 1;
        wr_ptr <= wr_ptr + 1;
    end
    else begin 
        wr_ack <= 0; 
        if (full & wr_en)
            overflow <= 1;
        else
            overflow <= 0;
    end
end

// ============================================
// READ LOGIC
// ============================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        rd_ptr <= 0;
    end
    else if (rd_en && count != 0) begin
        data_out <= mem[rd_ptr];
        rd_ptr <= rd_ptr + 1;
    end
end

// ============================================
// COUNT LOGIC
// ============================================
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        count <= 0;
    end
    else begin
        if   (({wr_en, rd_en} == 2'b10) && !full) 
            count <= count + 1;
        else if (({wr_en, rd_en} == 2'b01) && !empty)
            count <= count - 1;
    end
end

// ============================================
// FLAGS
// ============================================
assign full         = (count == FIFO_DEPTH);
assign empty        = (count == 0);
assign underflow    = (empty && rd_en);
assign almostfull   = (count == FIFO_DEPTH-2);
assign almostempty  = (count == 1);

// ============================================
// ASSERTIONS (Only active in simulation)
// ============================================
`ifdef SIM

// ------------------------------
// Check internal count range
// ------------------------------
assert_count_range: assert property (@(posedge clk)
    (count <= FIFO_DEPTH) && (count >= 0)
) else $error("❌ Count out of valid range! count=%0d", count);

// ------------------------------
// Check full flag correctness
// ------------------------------
assert_full_flag: assert property (@(posedge clk)
    full == (count == FIFO_DEPTH)
) else $error("❌ full flag mismatch! count=%0d full=%b", count, full);

// ------------------------------
// Check empty flag correctness
// ------------------------------
assert_empty_flag: assert property (@(posedge clk)
    empty == (count == 0)
) else $error("❌ empty flag mismatch! count=%0d empty=%b", count, empty);

// ------------------------------
// Check almostfull correctness
// ------------------------------
assert_almostfull_flag: assert property (@(posedge clk)
    almostfull == (count == FIFO_DEPTH-2)
) else $error("❌ almostfull flag mismatch! count=%0d almostfull=%b", count, almostfull);

// ------------------------------
// Check almostempty correctness
// ------------------------------
assert_almostempty_flag: assert property (@(posedge clk)
    almostempty == (count == 1)
) else $error("❌ almostempty flag mismatch! count=%0d almostempty=%b", count, almostempty);

// ------------------------------
// Check underflow correctness
// ------------------------------
assert_underflow_flag: assert property (@(posedge clk)
    underflow == (empty && rd_en)
) else $error("❌ underflow flag mismatch! empty=%b rd_en=%b underflow=%b", empty, rd_en, underflow);

// ------------------------------
// Check overflow correctness
// ------------------------------
assert_overflow_flag: assert property (@(posedge clk)
    overflow == (full && wr_en)
) else $error("❌ overflow flag mismatch! full=%b wr_en=%b overflow=%b", full, wr_en, overflow);

`endif  // SIM

endmodule
-*/