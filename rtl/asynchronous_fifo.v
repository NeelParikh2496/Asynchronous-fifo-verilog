module Asynchronous_fifo(w_en,r_en,wclk,rclk,wrst_n,rrst_n,rst,data_in,data_out,full,empty);
  input w_en , r_en;
  input wclk , rclk;
  input wrst_n , rrst_n , rst;
  input [7:0] data_in;
  output [7:0] data_out;
  output full;
  output empty;

  wire [3:0] b_rptr , b_wptr;
  wire [3:0] g_rptr , g_wptr;

  wire [3:0] g_sync_wptr , g_sync_rptr;

fifo_memory f1(.wclk(wclk), .rclk(rclk), .w_en(w_en), .r_en(r_en), .rst(rst), .full(full), .empty(empty), .b_rptr(b_rptr), .b_wptr(b_wptr), .data_in(data_in), .data_out(data_out));

synchronizer writeside (.clk(wclk), .reset(wrst_n), .d(g_rptr), .q(g_sync_rptr));

synchronizer readside(.clk(rclk), .reset(rrst_n), .d(g_wptr), .q(g_sync_wptr));

write_handler w1 (.w_en(w_en), .wclk(wclk), .wrst_n(wrst_n), .g_sync_rptr(g_sync_rptr), .b_wptr(b_wptr), .g_wptr(g_wptr), .full(full));

read_handler r1 (.r_en(r_en), .rclk(rclk), .rrst_n(rrst_n), .g_sync_wptr(g_sync_wptr), .b_rptr(b_rptr), .g_rptr(g_rptr), .empty(empty));

endmodule