`timescale 1ns / 1ps

module top(
    input clk, start, rx,
    input [7:0] txin,
    output [7:0] rxout,
    output reg tx,
    output rxdone, txdone
    );

    // NOTE: clk_value must be your ACTUAL system clock frequency in Hz
    // (e.g. 100_000_000 for a 100 MHz clock). The original value of
    // 100_000 gave a wait_count of only ~10 clocks per bit, which is
    // almost certainly wrong unless your clock really is 100 kHz.
    parameter clk_value = 100_000_000;
    parameter baud      = 9600;

    localparam wait_count = (clk_value / baud) - 1; // clk cycles per bit period

    //=====================================================================
    // TRANSMITTER
    //=====================================================================
    localparam TX_IDLE = 2'd0, TX_SEND = 2'd1, TX_CHECK = 2'd2;

    reg [1:0] tx_state = TX_IDLE;
    reg [9:0] txData;        // {stop, txin[7:0], start}
    reg [3:0] bitIndex = 0;  // 0..9
    integer   tx_count = 0;
    reg       tx_bitDone = 0;

    // TX-only baud tick generator (no longer shared with RX)
    always @(posedge clk) begin
        if (tx_state == TX_IDLE) begin
            tx_count   <= 0;
            tx_bitDone <= 0;
        end
        else if (tx_count == wait_count) begin
            tx_count   <= 0;
            tx_bitDone <= 1'b1;
        end
        else begin
            tx_count   <= tx_count + 1;
            tx_bitDone <= 1'b0;
        end
    end

    always @(posedge clk) begin
        case (tx_state)
            TX_IDLE: begin
                tx       <= 1'b1;   // line idle high
                bitIndex <= 0;
                if (start) begin
                    txData   <= {1'b1, txin, 1'b0}; // stop, data(MSB..LSB), start
                    tx_state <= TX_SEND;
                end
            end

            TX_SEND: begin
                tx       <= txData[bitIndex];
                tx_state <= TX_CHECK;
            end

            TX_CHECK: begin
                if (tx_bitDone) begin
                    if (bitIndex == 9)
                        tx_state <= TX_IDLE;
                    else begin
                        bitIndex <= bitIndex + 1;
                        tx_state <= TX_SEND;
                    end
                end
            end

            default: tx_state <= TX_IDLE;
        endcase
    end

    assign txdone = (tx_state == TX_CHECK) && (bitIndex == 9) && tx_bitDone;

    //=====================================================================
    // RECEIVER
    //=====================================================================
    localparam RX_IDLE = 2'd0, RX_START = 2'd1, RX_DATA = 2'd2, RX_STOP = 2'd3;

    reg [1:0] rx_state    = RX_IDLE;
    integer   rx_count    = 0;
    reg [2:0] rx_bitIndex = 0;
    reg [7:0] rx_shift    = 0;
    reg       rx_done_reg = 0;

    // RX has its own independent baud counter/state, entirely
    // decoupled from the transmitter.
    always @(posedge clk) begin
        rx_done_reg <= 1'b0; // default: 1-cycle pulse only

        case (rx_state)
            RX_IDLE: begin
                rx_count    <= 0;
                rx_bitIndex <= 0;
                if (rx == 1'b0)          // falling edge = start bit
                    rx_state <= RX_START;
            end

            RX_START: begin
                // wait to the middle of the start bit to confirm it
                // and align every future sample to bit centers
                if (rx_count == wait_count/2) begin
                    rx_count <= 0;
                    if (rx == 1'b0)
                        rx_state <= RX_DATA;   // valid start bit
                    else
                        rx_state <= RX_IDLE;   // false start (glitch)
                end
                else
                    rx_count <= rx_count + 1;
            end

            RX_DATA: begin
                // sample once per FULL bit period -> stays centered
                if (rx_count == wait_count) begin
                    rx_count <= 0;
                    rx_shift <= {rx, rx_shift[7:1]}; // LSB first
                    if (rx_bitIndex == 7)
                        rx_state <= RX_STOP;
                    else
                        rx_bitIndex <= rx_bitIndex + 1;
                end
                else
                    rx_count <= rx_count + 1;
            end

            RX_STOP: begin
                if (rx_count == wait_count) begin
                    rx_count    <= 0;
                    rx_done_reg <= 1'b1;
                    rx_state    <= RX_IDLE;
                end
                else
                    rx_count <= rx_count + 1;
            end

            default: rx_state <= RX_IDLE;
        endcase
    end

    assign rxout  = rx_shift;
    assign rxdone = rx_done_reg;

endmodule