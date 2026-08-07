`timescale 1ns / 1ps
/*
module uart_tx #(
    parameter DBIT = 8,
                SB_TICK = 16
    ) (
        input clk, reset, 
        input tx_start, s_tick,
        input [7:0] din,
        output tx,
        output reg tx_done_tick
    );
*/
module uart_transmitter(
    input clk, reset, tx_start, s_tick,
    input [7:0] din,
    output wire tx, 
    output wire tx_done_tick
    
);    

//    wire s_tick;
    
    uart_tx transmitter (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .s_tick(s_tick),
        .din(din),
        .tx(tx),
        .tx_done_tick(tx_done_tick)
        
    );

//    baud_gen #(
//        .DVSR(3)
//    ) baud_trans (
//        .clk(clk),
//        .reset(reset),
//        .s_tick(s_tick)
//    );

endmodule
