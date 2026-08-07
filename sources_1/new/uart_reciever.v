`timescale 1ns / 1ps
/*

module uart_rx #(
    parameter DBIT = 8, // data bits
    SB_TICK = 16 // ticks to stop bit
    )
(
    input clk, reset, rx, s_tick,
    output reg rx_done_tick, 
    output [7:0] dout
    );
    
    module baud_gen
#(
    parameter DVSR = 10   // for simulation keep small
)
(
    input clk,
    input reset,
    output reg s_tick
);
*/
module uart_reciever(
    input clk, reset, rx, s_tick,
    output wire rx_done_tick,
    output wire [7:0] dout    
);
//    wire s_tick;
    
    uart_rx receiver (
        .clk(clk),
        .reset(reset),
        .rx(rx),
        .s_tick(s_tick),
        .rx_done_tick(rx_done_tick),
        .dout(dout)
        );
        
        
//    baud_gen #(
//        .DVSR(3)
//    ) baud_rec (
//        .clk(clk),
//        .reset(reset),
//        .s_tick(s_tick)
//    );
    
    
endmodule
