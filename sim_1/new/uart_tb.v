`timescale 1ns/1ps

module uart_tb;

    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] din;

    wire tx_done_tick;
    wire rx_done_tick;
    wire [7:0] dout;

    //----------------------------------------------------------
    // DUT
    //----------------------------------------------------------
    uart dut(
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .din(din),
        .tx_done_tick(tx_done_tick),
        .rx_done_tick(rx_done_tick),
        .dout(dout)
    );

    //----------------------------------------------------------
    // Clock Generation (100 MHz)
    //----------------------------------------------------------
    initial
        clk = 0;

    always #5 clk = ~clk;

    //----------------------------------------------------------
    // Monitor
    //----------------------------------------------------------
    initial begin
        $display("-------------------------------------------------------------");
        $display("Time\tDIN\tDOUT\tTX_DONE\tRX_DONE");
        $display("-------------------------------------------------------------");
                 
        $monitor("T=%0t  tx_start=%b  tx=%b  TX_DONE=%b  RX_DONE=%b  DIN=%h  DOUT=%h",
         $time,
         tx_start,
         dut.tx,
         tx_done_tick,
         rx_done_tick,
         din,
         dout);
    end

    //----------------------------------------------------------
    // Task to send one byte
    //----------------------------------------------------------
    //----------------------------------------------------------
// Task to send one byte
//----------------------------------------------------------
task send_byte;
    input [7:0] data;
begin
    // Start transmission
    @(posedge clk);
    din = data;
    tx_start = 1'b1;

    @(posedge clk);
    tx_start = 1'b0;

@(posedge rx_done_tick);
@(posedge tx_done_tick);

    // Allow one clock for dout to settle
    @(posedge clk);

    if (dout == data)
        $display("[%0t] PASS : Sent = %h  Received = %h",
                 $time, data, dout);
    else
        $display("[%0t] FAIL : Sent = %h  Received = %h",
                 $time, data, dout);

    // Keep line idle before next byte
    repeat(50) @(posedge clk);
end
endtask

    //----------------------------------------------------------
    // Stimulus
    //----------------------------------------------------------
    initial begin

        reset = 1;
        tx_start = 0;
        din = 8'h00;

        repeat(5) @(posedge clk);

        reset = 0;

        send_byte(8'h55);
        send_byte(8'hA5);
        send_byte(8'h3C);
        send_byte(8'hF0);
        send_byte(8'h00);
        send_byte(8'hFF);

        #100000;

        $display("\nSimulation Finished Successfully.");
        
        $finish;

    end

endmodule