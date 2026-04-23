`timescale 1ns/1ps

module tb_pc_top;

reg clk;
reg reset;

pc_top uut (
    .clk(clk),
    .reset(reset)
);

// 100MHz clock (10ns period)
always #5 clk = ~clk;

initial begin
    // Initialize signals
    clk = 0;
    reset = 1;

    // Wait for the Gshare PHT and BTB to finish their internal initialization
    // 1024 cycles * 10ns = 10,240ns. Let's do 11,000ns to be safe.
    #11000 reset = 0;

    // Run the simulation for enough time to see the loop execute multiple times
    #2000; 
    
    $display("Simulation Finished. Check waveforms for flush and predict_taken.");
    $finish;
end

endmodule