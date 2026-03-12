`timescale 1ns/1ps

module weights_rom (
    input  wire clk,
    input  wire [9:0] addr,
    output reg  [511:0] data_out
);
    // 1024 deep by 512-bit wide memory
    reg [511:0] memory [0:1023];

    initial begin
        // You will create this file later. For now, Vivado will just fill it with 0s/Xs 
        // if the file doesn't exist, but it allows the RTL to compile.
        $readmemh("vmm_weights.mem", memory);
    end

    always @(posedge clk) begin
        data_out <= memory[addr];
    end
endmodule