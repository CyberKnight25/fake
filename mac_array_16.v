`timescale 1ns/1ps

module mac_array_16 (
    input  wire clk,
    input  wire rstn,
    input  wire clear,
    input  wire en,
    input  wire signed [31:0] broadcast_feature,
    // 16 flat weights (16 * 32 = 512 bits)
    input  wire [511:0] weights_flat, 
    // 16 flat accumulators (16 * 32 = 512 bits)
    output wire [511:0] acc_flat 
);
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : MAC_GEN
            wire signed [31:0] w_in;
            assign w_in = weights_flat[(i*32) + 31 : (i*32)];
            
            wire signed [31:0] acc_out;
            assign acc_flat[(i*32) + 31 : (i*32)] = acc_out;

            mac_unit_q16 mac_inst (
                .clk(clk),
                .rstn(rstn),
                .clear(clear),
                .en(en),
                .a(broadcast_feature),
                .b(w_in),
                .acc(acc_out)
            );
        end
    endgenerate
endmodule