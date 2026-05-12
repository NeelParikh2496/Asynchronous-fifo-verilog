`timescale 1ns/1ps

module tb_async_fifo;

reg w_en;
reg r_en;

reg wclk;
reg rclk;

reg wrst_n;
reg rrst_n;
reg rst;

reg [7:0] data_in;

wire [7:0] data_out;
wire full;
wire empty;

Asynchronous_fifo dut(
    .w_en(w_en),
    .r_en(r_en),
    .wclk(wclk),
    .rclk(rclk),
    .wrst_n(wrst_n),
    .rrst_n(rrst_n),
    .rst(rst),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty)
);

initial begin
    wclk = 0;
    forever #5 wclk = ~wclk;
end

initial begin
    rclk = 0;
    forever #7 rclk = ~rclk;
end

initial begin

    w_en = 0;
    r_en = 0;

    wrst_n = 0;
    rrst_n = 0;
    rst = 0;

    data_in = 8'h00;

    #20;

    wrst_n = 1;
    rrst_n = 1;
    rst = 1;

    @(posedge wclk);
    w_en = 1;

    data_in = 8'h11; @(posedge wclk);
    data_in = 8'h22; @(posedge wclk);
    data_in = 8'h33; @(posedge wclk);
    data_in = 8'h44; @(posedge wclk);
    data_in = 8'h55; @(posedge wclk);
    data_in = 8'h66; @(posedge wclk);
    data_in = 8'h77; @(posedge wclk);
    data_in = 8'h88; @(posedge wclk);

    w_en = 0;

    #40;

    @(posedge rclk);
    r_en = 1;

    repeat(8)
        @(posedge rclk);

    r_en = 0;

    #40;

    fork

        begin
            @(posedge wclk);
            w_en = 1;

            data_in = 8'hA1; @(posedge wclk);
            data_in = 8'hA2; @(posedge wclk);
            data_in = 8'hA3; @(posedge wclk);

            w_en = 0;
        end

        begin
            #20;

            @(posedge rclk);
            r_en = 1;

            repeat(3)
                @(posedge rclk);

            r_en = 0;
        end

    join

    #100;

    $finish;

end

initial begin
    $monitor("TIME=%0t W_EN=%b R_EN=%b DATA_IN=%h DATA_OUT=%h FULL=%b EMPTY=%b",
              $time,w_en,r_en,data_in,data_out,full,empty);
end

initial begin
    $dumpfile("async_fifo.vcd");
    $dumpvars;
end

endmodule