`timescale 1ns/1ps

interface fifo_if;

    logic wclk;
    logic rclk;

    logic w_en;
    logic r_en;

    logic wrst_n;
    logic rrst_n;
    logic rst;

    logic [7:0] data_in;

    logic [7:0] data_out;

    logic full;
    logic empty;

endinterface



class transaction;

    bit write;
    bit read;

    bit [7:0] data;

    bit [7:0] rdata;

    function void display(string name);

        $display("[%s] WRITE=%0b READ=%0b DATA_IN=%0h DATA_OUT=%0h TIME=%0t",
                  name, write, read, data, rdata, $time);

    endfunction

endclass



class generator;

    transaction tr;

    mailbox #(transaction) gen2drv;

    function new(mailbox #(transaction) gen2drv);

        this.gen2drv = gen2drv;

    endfunction

    task run();

        repeat(8) begin

            tr = new();

            tr.write = 1;
            tr.read  = 0;

            tr.data = $urandom_range(1,255);

            gen2drv.put(tr);

            tr.display("GEN_WRITE");

        end

        repeat(8) begin

            tr = new();

            tr.write = 0;
            tr.read  = 1;

            gen2drv.put(tr);

            tr.display("GEN_READ");

        end

        repeat(5) begin

            tr = new();

            if($urandom_range(0,1)) begin
                tr.write = 1;
                tr.read  = 0;
            end
            else begin
                tr.write = 0;
                tr.read  = 1;
            end

            tr.data = $urandom_range(1,255);

            gen2drv.put(tr);

            tr.display("GEN_RANDOM");

        end

    endtask

endclass



class driver;

    transaction tr;

    mailbox #(transaction) gen2drv;

    virtual fifo_if vif;

    function new(mailbox #(transaction) gen2drv,
                 virtual fifo_if vif);

        this.gen2drv = gen2drv;

        this.vif = vif;

    endfunction

    task reset();

        vif.w_en = 0;
        vif.r_en = 0;

        vif.wrst_n = 0;
        vif.rrst_n = 0;
        vif.rst = 0;

        vif.data_in = 0;

        repeat(5) @(posedge vif.wclk);

        vif.wrst_n = 1;
        vif.rrst_n = 1;
        vif.rst = 1;

        $display("[DRIVER] RESET DONE");

    endtask

    task run();

        forever begin

            gen2drv.get(tr);

            if(tr.write && !vif.full) begin

                @(posedge vif.wclk);

                vif.w_en = 1;
                vif.r_en = 0;

                vif.data_in = tr.data;

                @(posedge vif.wclk);

                vif.w_en = 0;

                $display("[DRIVER] WRITE DATA = %0h TIME=%0t",
                           tr.data, $time);

            end

            if(tr.read && !vif.empty) begin

                @(posedge vif.rclk);

                vif.r_en = 1;
                vif.w_en = 0;

                @(posedge vif.rclk);

                vif.r_en = 0;

                $display("[DRIVER] READ ENABLE TIME=%0t", $time);

            end

        end

    endtask

endclass



class monitor;

    transaction tr;

    mailbox #(transaction) mon2scb;

    virtual fifo_if vif;

    function new(mailbox #(transaction) mon2scb,
                 virtual fifo_if vif);

        this.mon2scb = mon2scb;

        this.vif = vif;

    endfunction

    task run();

        forever begin

            @(posedge vif.wclk or posedge vif.rclk);

            tr = new();

            tr.write = vif.w_en;
            tr.read  = vif.r_en;

            tr.data  = vif.data_in;
            tr.rdata = vif.data_out;

            mon2scb.put(tr);

            tr.display("MONITOR");

        end

    endtask

endclass



class scoreboard;

    transaction tr;

    mailbox #(transaction) mon2scb;

    bit [7:0] queue[$];

    bit [7:0] expected_data;

    function new(mailbox #(transaction) mon2scb);

        this.mon2scb = mon2scb;

    endfunction

    task run();

        forever begin

            mon2scb.get(tr);

            if(tr.write) begin

                queue.push_back(tr.data);

                $display("[SCOREBOARD] DATA STORED = %0h", tr.data);

            end

            if(tr.read) begin

                expected_data = queue.pop_front();

                if(expected_data == tr.rdata)
                    $display("[SCOREBOARD] PASS EXPECTED=%0h RECEIVED=%0h",
                              expected_data, tr.rdata);

                else
                    $display("[SCOREBOARD] FAIL EXPECTED=%0h RECEIVED=%0h",
                              expected_data, tr.rdata);

            end

        end

    endtask

endclass



class environment;

    generator gen;
    driver drv;
    monitor mon;
    scoreboard scb;

    mailbox #(transaction) gen2drv;
    mailbox #(transaction) mon2scb;

    virtual fifo_if vif;

    function new(virtual fifo_if vif);

        this.vif = vif;

        gen2drv = new();

        mon2scb = new();

        gen = new(gen2drv);

        drv = new(gen2drv, vif);

        mon = new(mon2scb, vif);

        scb = new(mon2scb);

    endfunction

    task run();

        drv.reset();

        fork

            gen.run();
            drv.run();
            mon.run();
            scb.run();

        join_any

    endtask

endclass



module tb_async_fifo;

    fifo_if vif();

    environment env;

    Asynchronous_fifo dut(
        .w_en(vif.w_en),
        .r_en(vif.r_en),
        .wclk(vif.wclk),
        .rclk(vif.rclk),
        .wrst_n(vif.wrst_n),
        .rrst_n(vif.rrst_n),
        .rst(vif.rst),
        .data_in(vif.data_in),
        .data_out(vif.data_out),
        .full(vif.full),
        .empty(vif.empty)
    );

    initial begin

        vif.wclk = 0;

        forever #5 vif.wclk = ~vif.wclk;

    end

    initial begin

        vif.rclk = 0;

        forever #7 vif.rclk = ~vif.rclk;

    end

    initial begin

        env = new(vif);

        env.run();

    end

    initial begin

        $dumpfile("async_fifo_sv.vcd");

        $dumpvars;

    end

    initial begin

        #3000;

        $finish;

    end

    always @(posedge vif.wclk) begin

        if(vif.full && vif.w_en)
            $error("WRITE WHEN FIFO FULL");

    end

    always @(posedge vif.rclk) begin

        if(vif.empty && vif.r_en)
            $error("READ WHEN FIFO EMPTY");

    end

endmodule