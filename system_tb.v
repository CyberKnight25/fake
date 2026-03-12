`timescale 1ns/1ps

module system_tb();

    // Clock and Reset
    reg clk;
    reg rstn;
    
    // DUT Inputs
    reg signed [31:0] raw_x;
    reg signed [31:0] raw_y;
    reg raw_valid;
    
    // DUT Outputs (Final AI Predictions)
    wire signed [31:0] pred_x;
    wire signed [31:0] pred_y;
    wire signed [31:0] pred_class;
    wire done;
    
    // Instantiate the FULL System Wrapper
    system_top dut (
        .clk(clk),
        .rstn(rstn),
        .raw_x(raw_x),
        .raw_y(raw_y),
        .raw_valid(raw_valid),
        .pred_x(pred_x),
        .pred_y(pred_y),
        .pred_class(pred_class),
        .done(done)
    );
    
    // Clock Generation (100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;
    
    // Memory Array for Python Data
    reg [31:0] test_memory [0:44]; 
    integer i;

    // Test Sequence
    initial begin
        $readmemh("test_trajectories.mem", test_memory);
        
        rstn = 0; raw_x = 0; raw_y = 0; raw_valid = 0;
        
        #20;
        rstn = 1;
        #20;
        
        $display("--- STARTING SYSTEM INGESTION ---");

        for (i = 0; i < 15; i = i + 1) begin
            @(posedge clk);
            raw_valid = 1;
            raw_x = test_memory[i*3];     
            raw_y = test_memory[(i*3)+1]; 
            
            @(posedge clk);
            raw_valid = 0;
            
            #1000; 
        end
        
        $display("--- ALL TARGETS INJECTED ---");
        
        #5000; // Wait for final VMM computation to finish
        $finish;
    end
    
    // Monitor the AI Output Trigger
    always @(posedge clk) begin
        if (done) begin
            $display(">> AI INFERENCE COMPLETE | Pred X: %h, Pred Y: %h, Class: %h", pred_x, pred_y, pred_class);
        end
    end

endmodule