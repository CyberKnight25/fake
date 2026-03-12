`timescale 1ns/1ps

module kinematic_extractor (
    input  wire signed [31:0] x3,
    input  wire signed [31:0] y3, 
    input  wire signed [31:0] x4, 
    input  wire signed [31:0] y4, 
    input  wire signed [31:0] x5, 
    input  wire signed [31:0] y5,
    output wire signed [31:0] vx,
    output wire signed [31:0] vy,
    output wire signed [31:0] ax,
    output wire signed [31:0] ay
);
    wire signed [31:0] vx_old;
    wire signed [31:0] vy_old;

    assign vx = x5 - x4;
    assign vy = y5 - y4;
    
    assign vx_old = x4 - x3;
    assign vy_old = y4 - y3;
    
    assign ax = vx - vx_old;
    assign ay = vy - vy_old;
endmodule