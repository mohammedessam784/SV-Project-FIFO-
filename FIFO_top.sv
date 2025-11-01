
module FIFO_top();
// 1. Generate the clock
bit clk;
initial begin
    clk=0;
    forever begin
       #5 clk=~clk;
    end

   end 
// 2. instantiate the interface, and pass the clock
FIFO_if  F_if (.clk(clk));

// 3. instantiate the tb, DUT, monitor, and pass the interface
FIFO  DUT (
    .clk         (F_if.clk),
    .rst_n       (F_if.rst_n),
    .wr_en       (F_if.wr_en),
    .rd_en       (F_if.rd_en),
    .data_in     (F_if.data_in),
    .data_out    (F_if.data_out),
    .wr_ack      (F_if.wr_ack),
    .overflow    (F_if.overflow),
    .full        (F_if.full),
    .empty       (F_if.empty),
    .almostfull  (F_if.almostfull),
    .almostempty (F_if.almostempty),
    .underflow   (F_if.underflow)
);
FIFO_tb TEST(F_if);
FIFO_monitor MONITOR(F_if); 

always_comb begin 
if(!F_if.rst_n) 
assert_reset_behavior: assert final 
        (F_if.data_out == '0 &&
         F_if.wr_ack    == 0  &&
         F_if.overflow  == 0  &&
         F_if.full      == 0  &&
         F_if.empty     == 1  && // empty should be high after reset
         F_if.almostfull  == 0 &&
         F_if.almostempty == 0 &&
         F_if.underflow   == 0) ;

end 

endmodule
