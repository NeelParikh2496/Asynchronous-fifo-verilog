module fifo_memory(wclk,rclk,w_en,r_en,rst,full,empty,b_rptr,b_wptr,data_in,data_out);

input wclk , rclk;
input w_en , r_en;
input rst;
input full , empty;
input [3:0] b_rptr , b_wptr;
input [7:0] data_in;
output reg [7:0] data_out;

reg [7:0] fifo_mem [0:7];

integer i;

always @(posedge wclk or negedge rst) begin
    if(!rst) begin
        for(i=0;i<8;i=i+1)
            fifo_mem[i] <= 8'b0;
    end
    else if(w_en && !full) begin
        fifo_mem[b_wptr[2:0]] <= data_in;
    end
end

always @(posedge rclk or negedge rst) begin
    if(!rst) begin
        data_out <= 8'b0;
    end
    else if(r_en && !empty) begin
        data_out <= fifo_mem[b_rptr[2:0]];
    end
end

endmodule