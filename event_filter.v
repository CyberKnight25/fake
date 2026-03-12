`timescale 1ns/1ps

module event_filter (
    input  wire clk,
    input  wire rstn,
    input  wire signed [31:0] in_x,
    input  wire signed [31:0] in_y,
    input  wire in_valid,
    
    output reg  signed [31:0] out_x,
    output reg  signed [31:0] out_y,
    output reg  out_valid
);
    localparam signed [31:0] NOISE_THRESH = 32'd131072; 
    
    reg signed [31:0] last_x;
    reg signed [31:0] last_y;
    
    // VERILOG 2000 STRICT FIX: Combinational logic OUTSIDE the always block
    wire signed [31:0] dx;
    wire signed [31:0] dy;
    wire abs_dx;
    wire abs_dy;
    
    assign dx = in_x - last_x;
    assign dy = in_y - last_y;
    assign abs_dx = (dx > NOISE_THRESH) || (dx < -NOISE_THRESH);
    assign abs_dy = (dy > NOISE_THRESH) || (dy < -NOISE_THRESH);
    
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            last_x <= 32'd0; 
            last_y <= 32'd0;
            out_x <= 32'd0; 
            out_y <= 32'd0;
            out_valid <= 1'b0;
        end else if (in_valid) begin
            if (abs_dx || abs_dy) begin
                out_x <= in_x;
                out_y <= in_y;
                out_valid <= 1'b1;
                last_x <= in_x;
                last_y <= in_y;
            end else begin
                out_valid <= 1'b0; 
            end
        end else begin
            out_valid <= 1'b0;
        end
    end
endmodule