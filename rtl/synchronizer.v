module synchronizer(clk,reset,d,q);

input clk , reset;
input [3:0] d;
output reg [3:0] q;

reg [3:0] d1;

always @(posedge clk or negedge reset) begin
    if(!reset) begin
        d1 <= 4'b0;
        q  <= 4'b0;
    end
    else begin
        d1 <= d;
        q  <= d1;
    end
end

endmodule
