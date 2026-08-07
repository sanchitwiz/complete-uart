`timescale 1ns / 1ps

module reciever_tb;

    // Inputs to the receiver
    reg clk;
    reg reset;
    reg rx;

    // Outputs from the receiver
    wire rx_done_tick;
    wire [7:0] dout;

    // Connect the testbench to your receiver module
    uart_reciever uut (
        .clk(clk),
        .reset(reset),
        .rx(rx),
        .rx_done_tick(rx_done_tick),
        .dout(dout)
    );

    // 1. Generate the clock signal (toggle every 5ns = 10ns total clock cycle)
    always begin
        #5 clk = ~clk;
    end

    // 2. Main test process
    initial begin
        // Setup initial states
        clk = 0;
        reset = 1;
        rx = 1;        // UART line stays high when it is idle
        
        #50 reset = 0; // Release reset after 50ns
        #50;           // Wait a bit before starting

        // --- SENDING THE TEXT BYTE: 0x85 (Binary: 10000101) ---
        // Remember: UART sends the Least Significant Bit (LSB) first!
        
        rx = 0; #640;  // START BIT (always 0)
        
        rx = 1; #640;  // Data Bit 0 (1)
        rx = 0; #640;  // Data Bit 1 (0)
        rx = 1; #640;  // Data Bit 2 (1)
        rx = 0; #640;  // Data Bit 3 (0)
        rx = 0; #640;  // Data Bit 4 (0)
        rx = 0; #640;  // Data Bit 5 (0)
        rx = 0; #640;  // Data Bit 6 (0)
        rx = 1; #640;  // Data Bit 7 (1)
        
        rx = 1; #640;  // STOP BIT (always 1)

        // Wait a little bit for the receiver to process everything, then end
        #15000;
        $finish;
    end
      
endmodule