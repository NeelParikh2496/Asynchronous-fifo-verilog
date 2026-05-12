module write_handler(w_en,wclk,wrst_n,g_sync_rptr,b_wptr,g_wptr,full);

input w_en , wclk;
input wrst_n;
input [3:0] g_sync_rptr;
output reg [3:0] b_wptr;
output reg [3:0] g_wptr;
output reg full;

wire [3:0] next_b_wptr;
wire [3:0] next_g_wptr;

wire wfull;

assign next_b_wptr = b_wptr + (w_en && !full);
assign next_g_wptr = next_b_wptr ^ (next_b_wptr >> 1);

always @(posedge wclk or negedge wrst_n) begin
    if(!wrst_n) begin
        b_wptr <= 4'b0000;
        g_wptr <= 4'b0000;
    end
    else begin
        b_wptr <= next_b_wptr;
        g_wptr <= next_g_wptr;
    end
end

assign wfull = (next_g_wptr == {~g_sync_rptr[3:2], g_sync_rptr[1:0]});

always @(posedge wclk or negedge wrst_n) begin
    if(!wrst_n)
        full <= 1'b0;
    else
        full <= wfull;
end

endmodule