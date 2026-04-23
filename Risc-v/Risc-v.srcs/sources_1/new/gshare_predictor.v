module gshare_predictor (
    input clk,
    input reset,
    input [31:0] pc_fetch,
    input [9:0] index_ex,      // Pass the index from ID/EX register
    input branch_resolved,
    input branch_taken_ex,
    output [9:0] index_fetch,  // Output this to be registered in IF/ID
    output predict_taken
);

    reg [9:0] ghr;
    reg [1:0] pht [1023:0];
    
    // XOR the current GHR with the Fetch PC
    assign index_fetch = pc_fetch[11:2] ^ ghr;
    assign predict_taken = pht[index_fetch][1];

    integer i;
    always @(posedge clk) begin // Synchronous reset is safer for large arrays
        if (reset) begin
            ghr <= 10'b0;
            for (i = 0; i < 1024; i = i + 1) pht[i] <= 2'b01;
        end else if (branch_resolved) begin
            // Use index_ex (the index saved when this branch was fetched)
            if (branch_taken_ex && pht[index_ex] < 2'b11)
                pht[index_ex] <= pht[index_ex] + 1;
            else if (!branch_taken_ex && pht[index_ex] > 2'b00)
                pht[index_ex] <= pht[index_ex] - 1;

            ghr <= {ghr[8:0], branch_taken_ex};
        end
    end
endmodule