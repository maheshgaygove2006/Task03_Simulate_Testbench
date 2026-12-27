`timescale 1ns/1ns
// Registered output, synchronous active-high reset.
module controller (
    input  wire clk,
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output reg  y
);
    always @(posedge clk) begin
        if (reset)       y <= 1'b0;
        else if (enable) y <= input_a & input_b;
        else             y <= 1'b0;
    end
endmodule
