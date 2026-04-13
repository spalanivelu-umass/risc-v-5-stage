module pc (
    input clk,
    input reset,
    input stall,
    input [31:0] pc_next,
    output reg [31:0] pc
);

always @(posedge clk or posedge reset) begin
    if (reset)
        pc <= 32'b0;
    else if (!stall)
        pc <= pc_next;
    // Note: If stall is 1, pc implicitly keeps its current value
end

endmodule