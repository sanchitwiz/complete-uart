`timescale 1ns/1ps

module baud_gen
#(
    parameter DVSR = 10   // for simulation keep small
)
(
    input clk,
    input reset,
    output reg s_tick
);

reg [15:0] count;

always @(posedge clk or posedge reset)
begin
    if(reset)
    begin
        count <= 0;
        s_tick <= 0;
    end
    else
    begin
        if(count == DVSR-1)
        begin
            count <= 0;
            s_tick <= 1'b1;
        end 
        else
        begin
            count <= count + 1;
            s_tick <= 1'b0;
        end
    end
end

endmodule