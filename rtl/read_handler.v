module read_handler(r_en,rclk,rrst_n,g_sync_wptr,b_rptr,g_rptr,empty);

input r_en , rclk;
input rrst_n;
input [3:0] g_sync_wptr;
output reg [3:0] b_rptr;
output reg [3:0] g_rptr;
output reg empty;

wire [3:0] next_b_rptr;
wire [3:0] next_g_rptr;

wire rempty;

assign next_b_rptr = b_rptr + (r_en && !empty);
assign next_g_rptr = next_b_rptr ^ (next_b_rptr >> 1);

always @(posedge rclk or negedge rrst_n) begin
    if(!rrst_n) begin
        b_rptr <= 4'b0000;
        g_rptr <= 4'b0000;
    end
    else begin
        b_rptr <= next_b_rptr;
        g_rptr <= next_g_rptr;
    end
end

assign rempty = (next_g_rptr == g_sync_wptr);

always @(posedge rclk or negedge rrst_n) begin
    if(!rrst_n)
        empty <= 1'b1;
    else
        empty <= rempty;
end

endmodule