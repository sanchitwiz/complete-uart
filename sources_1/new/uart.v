`timescale 1ns/1ps

module uart(
    input clk,
    input reset,
    input tx_start,
    input [7:0] din,

    output wire tx_done_tick,
    output wire rx_done_tick,
    output wire [7:0] dout
);

    wire tx;
    
    wire s_tick;

    baud_gen baud(
        .clk(clk),
        .reset(reset),
        .s_tick(s_tick)
    );

    // UART Transmitter
    uart_transmitter transmitter (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .s_tick(s_tick),      // <-- ADD THIS
        .din(din),
        .tx(tx),
        .tx_done_tick(tx_done_tick)
    );
    
    uart_reciever receiver (
        .clk(clk),
        .reset(reset),
        .rx(tx),
        .s_tick(s_tick),      // <-- ADD THIS
        .rx_done_tick(rx_done_tick),
        .dout(dout)
    );

endmodule