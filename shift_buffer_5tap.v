`timescale 1ns/1ps

module shift_buffer_5tap (
    input  wire clk,
    input  wire rstn,
    input  wire valid_in,
    input  wire signed [31:0] x_in,
    input  wire signed [31:0] y_in,
    
    output reg  valid_out,
    output reg  signed [31:0] x1,
    output reg  signed [31:0] y1, 
    output reg  signed [31:0] x2, 
    output reg  signed [31:0] y2, 
    output reg  signed [31:0] x3, 
    output reg  signed [31:0] y3, 
    output reg  signed [31:0] x4, 
    output reg  signed [31:0] y4, 
    output reg  signed [31:0] x5, 
    output reg  signed [31:0] y5
);
    reg [2:0] fill_count;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            x1 <= 32'd0; y1 <= 32'd0;
            x2 <= 32'd0; y2 <= 32'd0;
            x3 <= 32'd0; y3 <= 32'd0;
            x4 <= 32'd0; y4 <= 32'd0;
            x5 <= 32'd0; y5 <= 32'd0;
            valid_out <= 1'b0;
            fill_count <= 3'd0;
        end else if (valid_in) begin
            x1 <= x2; y1 <= y2;
            x2 <= x3; y2 <= y3;
            x3 <= x4; y3 <= y4;
            x4 <= x5; y4 <= y5;
            x5 <= x_in; y5 <= y_in; 
            
            if (fill_count < 3'd5) begin
                fill_count <= fill_count + 1'b1;
                valid_out <= 1'b0;
            end else begin
                valid_out <= 1'b1; 
            end
        end else begin
            valid_out <= 1'b0;
        end
    end
endmodule