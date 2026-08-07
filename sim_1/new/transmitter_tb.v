`timescale 1ns/1ps

module transmitter_tb;

    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] din;

    wire tx;
    wire tx_done_tick;

    //---------------------------------------------------------
    // DUT
    //---------------------------------------------------------
    uart_transmitter dut(
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .din(din),
        .tx(tx),
        .tx_done_tick(tx_done_tick)
    );

    //---------------------------------------------------------
    // Clock Generation (100 MHz)
    //---------------------------------------------------------
    initial
        clk = 0;

    always #5 clk = ~clk;

    //---------------------------------------------------------
    // Monitor
    //---------------------------------------------------------
    initial begin
        $monitor("T=%0t  tx=%b  done=%b  start=%b  data=%h",
                  $time, tx, tx_done_tick, tx_start, din);
    end

    //---------------------------------------------------------
    // Stimulus
    //---------------------------------------------------------
    initial begin

        reset = 1;
        tx_start = 0;
        din = 8'h00;

        #30;
        reset = 0;

        //-----------------------------------------------------
        // Send 0xA5
        //-----------------------------------------------------
        @(posedge clk);
        din = 8'hA5;
        tx_start = 1;

        @(posedge clk);
        tx_start = 0;

        // Wait until transmission completes
        @(posedge tx_done_tick);

        #100;

        //-----------------------------------------------------
        // Send 0x3C
        //-----------------------------------------------------
        @(posedge clk);
        din = 8'h3C;
        tx_start = 1;

        @(posedge clk);
        tx_start = 0;

        @(posedge tx_done_tick);

        #100;

        //-----------------------------------------------------
        // Send 0xFF
        //-----------------------------------------------------
        @(posedge clk);
        din = 8'hFF;
        tx_start = 1;

        @(posedge clk);
        tx_start = 0;

        @(posedge tx_done_tick);

        #100;

        $finish;

    end

endmodule