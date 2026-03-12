`timescale 1ns/1ps

module system_top (
    input  wire clk,
    input  wire rstn,
    
    // Raw Radar Stream
    input  wire signed [31:0] raw_x,
    input  wire signed [31:0] raw_y,
    input  wire raw_valid,
    
    // Final AI Predictions
    output wire signed [31:0] pred_x,
    output wire signed [31:0] pred_y,
    output wire signed [31:0] pred_class,
    output wire done
);

    // --- Phase 1: Kinematic Extractor Interconnects ---
    wire features_valid;
    wire signed [31:0] f_x1, f_y1, f_x2, f_y2, f_x3, f_y3, f_x4, f_y4, f_x5, f_y5;
    wire signed [31:0] f_vx, f_vy, f_ax, f_ay;

    phase1_frontend_top frontend (
        .clk(clk),
        .rstn(rstn),
        .raw_x(raw_x),
        .raw_y(raw_y),
        .raw_valid(raw_valid),
        .features_valid(features_valid),
        .f_x1(f_x1), .f_y1(f_y1), .f_x2(f_x2), .f_y2(f_y2),
        .f_x3(f_x3), .f_y3(f_y3), .f_x4(f_x4), .f_y4(f_y4),
        .f_x5(f_x5), .f_y5(f_y5),
        .f_vx(f_vx), .f_vy(f_vy), .f_ax(f_ax), .f_ay(f_ay)
    );

    // Pack the 14 features into a flat 448-bit bus for the VMM
    // The VMM reads from LSB to MSB, so x1 must be at the very bottom [31:0]
    wire [447:0] features_flat;
    assign features_flat = {
        f_ay, f_ax, f_vy, f_vx, 
        f_y5, f_x5, f_y4, f_x4, 
        f_y3, f_x3, f_y2, f_x2, 
        f_y1, f_x1
    };

    // --- Phase 2: Weight Memory ---
    wire [9:0] rom_addr;
    wire [511:0] rom_data;

    weights_rom brain_memory (
        .clk(clk),
        .addr(rom_addr),
        .data_out(rom_data)
    );

    // --- Phase 2: VMM AI Engine ---
    vmm_controller ai_brain (
        .clk(clk),
        .rstn(rstn),
        .start(features_valid),
        .features_in(features_flat),
        .rom_addr(rom_addr),
        .rom_weights_16(rom_data),
        .pred_x(pred_x),
        .pred_y(pred_y),
        .pred_class(pred_class),
        .done(done)
    );

endmodule