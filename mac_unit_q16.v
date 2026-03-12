`timescale 1ns/1ps

module mac_unit_q16 (
    input  wire clk,
    input  wire rstn,
    input  wire clear,
    input  wire en,
    input  wire signed [31:0] a,
    input  wire signed [31:0] b,
    output reg  signed [31:0] acc
);
    wire signed [63:0] mult;
    assign mult = a * b;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            acc <= 32'd0;
        end else if (clear) begin
            acc <= 32'd0;
        end else if (en) begin
            // Shift by 16 to maintain Q16.16 format
            acc <= acc + mult[47:16]; 
        end
    end
endmodule