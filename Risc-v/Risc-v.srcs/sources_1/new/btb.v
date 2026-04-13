module btb (
    input clk,
    input reset,
    input [31:0] pc_fetch,
    input [31:0] pc_ex,
    input [31:0] target_ex,
    input branch_resolved,
    input branch_taken_ex,
    output [31:0] target_pred,
    output hit
);

    reg [31:0] btb_tag [15:0];
    reg [31:0] btb_target [15:0];
    reg btb_valid [15:0];

    wire [3:0] fetch_idx = pc_fetch[5:2];
    wire [3:0] update_idx = pc_ex[5:2];

    assign hit = btb_valid[fetch_idx] && (btb_tag[fetch_idx] == pc_fetch);
    assign target_pred = btb_target[fetch_idx];

    integer i;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1) btb_valid[i] <= 1'b0;
        end else if (branch_resolved && branch_taken_ex) begin
            btb_tag[update_idx] <= pc_ex;
            btb_target[update_idx] <= target_ex;
            btb_valid[update_idx] <= 1'b1;
        end
    end
endmodule