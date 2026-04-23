module if_id (
    input clk,
    input reset,
    input stall,
    input flush,

    input [31:0] pc_in,
    input [31:0] instr_in,
    input [9:0] index_in,          // NEW: Index from gshare_predictor

    output reg [31:0] pc_out,
    output reg [31:0] instr_out,
    output reg [9:0] index_out     // NEW: Index to be passed to id_ex
);

always @(posedge clk or posedge reset) begin
    if (reset) begin
        pc_out    <= 32'b0;
        instr_out <= 32'b0;
        index_out <= 10'b0;        // Reset the index
    end
    else if (flush) begin
        pc_out    <= 32'b0;
        instr_out <= 32'b0;        // Standard flush for branch misprediction
        index_out <= 10'b0;
    end
    else if (!stall) begin
        pc_out    <= pc_in;
        instr_out <= instr_in;
        index_out <= index_in;     // Pass the index to the next stage
    end
    // If stall is 1, all values are retained (held)
end

endmodule