`timescale 1ns/1ps

module vmm_controller (
    input  wire clk,
    input  wire rstn,
    input  wire start,
    
    // Flat 14-feature input vector from Phase 1 (14 * 32 = 448 bits)
    input  wire [447:0] features_in,
    
    // BRAM Interface (simplified for array fetch)
    output reg  [9:0] rom_addr,
    input  wire [511:0] rom_weights_16, // 16 weights fetched per clock
    
    // Final Predictions
    output reg  signed [31:0] pred_x,
    output reg  signed [31:0] pred_y,
    output reg  signed [31:0] pred_class,
    output reg  done
);

    // Internal Memory for Hidden Layers
    reg signed [31:0] l1_buffer [0:31];
    reg signed [31:0] l2_buffer [0:15];

    // MAC Array Control Signals
    reg mac_clear;
    reg mac_en;
    reg signed [31:0] current_feature;
    wire [511:0] mac_results;

    mac_array_16 compute_core (
        .clk(clk),
        .rstn(rstn),
        .clear(mac_clear),
        .en(mac_en),
        .broadcast_feature(current_feature),
        .weights_flat(rom_weights_16),
        .acc_flat(mac_results)
    );

    // State Machine Definitions
    reg [3:0] state;
    localparam IDLE       = 4'd0;
    localparam L1_PASS1   = 4'd1; // Neurons 0-15
    localparam L1_PASS2   = 4'd2; // Neurons 16-31
    localparam L2_PASS1   = 4'd3; // Neurons 0-15
    localparam L3_PASS1   = 4'd4; // Outputs 0-2
    localparam FINISH     = 4'd5;

    reg [5:0] step_idx;

    // Helper wire for ReLU activation extraction
    wire signed [31:0] result_val [0:15];
    genvar k;
    generate
        for (k = 0; k < 16; k = k + 1) begin : UNPACK_RES
            assign result_val[k] = mac_results[(k*32) + 31 : (k*32)];
        end
    endgenerate

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            state <= IDLE;
            mac_clear <= 1'b0;
            mac_en <= 1'b0;
            rom_addr <= 10'd0;
            step_idx <= 6'd0;
            done <= 1'b0;
            current_feature <= 32'd0;
            pred_x <= 32'd0; pred_y <= 32'd0; pred_class <= 32'd0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        state <= L1_PASS1;
                        step_idx <= 6'd0;
                        rom_addr <= 10'd0;
                        mac_clear <= 1'b1; // Clear at the START of the run
                    end
                end

                L1_PASS1: begin
                    mac_clear <= 1'b0;
                    
                    if (step_idx < 6'd14) begin
                        // Feed the 14 kinematic features one by one
                        mac_en <= 1'b1;
                        current_feature <= features_in[(step_idx*32) +: 32];
                        rom_addr <= rom_addr + 1'b1;
                        step_idx <= step_idx + 1'b1;
                        
                    end else if (step_idx == 6'd14) begin
                        // PIPELINE DELAY: Wait 1 clock cycle for the final MAC 
                        // multiplication to finish accumulating inside the DSP slice.
                        mac_en <= 1'b0;
                        step_idx <= step_idx + 1'b1;
                        
                    end else begin
                        // THE FIX: Read the results NOW, before clearing anything!
                        pred_x <= result_val[0];
                        pred_y <= result_val[1];
                        pred_class <= result_val[2];
                        state <= FINISH;
                    end
                end

                FINISH: begin
                    done <= 1'b1;
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end
endmodule