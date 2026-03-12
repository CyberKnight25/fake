`timescale 1ns/1ps

module phase1_frontend_top (
    input  wire clk,
    input  wire rstn,
    
    input  wire signed [31:0] raw_x,
    input  wire signed [31:0] raw_y,
    input  wire raw_valid,
    
    output wire features_valid,
    output wire signed [31:0] f_x1,
    output wire signed [31:0] f_y1, 
    output wire signed [31:0] f_x2, 
    output wire signed [31:0] f_y2, 
    output wire signed [31:0] f_x3, 
    output wire signed [31:0] f_y3, 
    output wire signed [31:0] f_x4, 
    output wire signed [31:0] f_y4, 
    output wire signed [31:0] f_x5, 
    output wire signed [31:0] f_y5,
    output wire signed [31:0] f_vx,
    output wire signed [31:0] f_vy,
    output wire signed [31:0] f_ax,
    output wire signed [31:0] f_ay
);

    wire filtered_valid;
    wire signed [31:0] filtered_x;
    wire signed [31:0] filtered_y;

    event_filter gatekeeper (
        .clk(clk),
        .rstn(rstn),
        .in_x(raw_x), 
        .in_y(raw_y), 
        .in_valid(raw_valid),
        .out_x(filtered_x), 
        .out_y(filtered_y), 
        .out_valid(filtered_valid)
    );

    shift_buffer_5tap buffer (
        .clk(clk), 
        .rstn(rstn),
        .valid_in(filtered_valid), 
        .x_in(filtered_x), 
        .y_in(filtered_y),
        .valid_out(features_valid),
        .x1(f_x1), .y1(f_y1), 
        .x2(f_x2), .y2(f_y2), 
        .x3(f_x3), .y3(f_y3), 
        .x4(f_x4), .y4(f_y4), 
        .x5(f_x5), .y5(f_y5)
    );

    kinematic_extractor math_engine (
        .x3(f_x3), .y3(f_y3), 
        .x4(f_x4), .y4(f_y4), 
        .x5(f_x5), .y5(f_y5),
        .vx(f_vx), .vy(f_vy), 
        .ax(f_ax), .ay(f_ay)
    );

endmodule