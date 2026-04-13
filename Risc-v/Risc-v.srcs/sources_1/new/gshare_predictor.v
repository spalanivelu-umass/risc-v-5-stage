module gshare_predictor (
    input clk,
    input reset,
    input [31:0] pc_fetch,
    input [31:0] pc_ex,
    input branch_resolved,
    input branch_taken_ex,
    output predict_taken
);

    reg [9:0] ghr;
    reg [1:0] pht [1023:0];
    
    wire [9:0] fetch_index = pc_fetch[11:2] ^ ghr;
    wire [9:0] update_index = pc_ex[11:2] ^ ghr;

    assign predict_taken = pht[fetch_index][1];

    integer i;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            ghr <= 10'b0;
            for (i = 0; i < 1024; i = i + 1) pht[i] <= 2'b01;
        end else if (branch_resolved) begin
            if (branch_taken_ex && pht[update_index] < 2'b11)
                pht[update_index] <= pht[update_index] + 1;
            else if (!branch_taken_ex && pht[update_index] > 2'b00)
                pht[update_index] <= pht[update_index] - 1;

            ghr <= {ghr[8:0], branch_taken_ex};
        end
    end
endmodule