`timescale 1ns/1ps

module tb_pc_top;

reg clk;
reg reset;

pc_top uut (
    .clk(clk),
    .reset(reset)
);

// clock
always #5 clk = ~clk;

initial begin
    clk = 0;
    reset = 1;

    #10 reset = 0;

    #80 $finish;
end

endmodule