module pc_adder (
    input [31:0] pc,
    input [31:0] pc_ex,
    input [31:0] target_ex,
    input [31:0] target_pred,
    input predict_taken,
    input btb_hit,
    input flush,
    input branch_taken_ex,
    output [31:0] pc_next
);

    // Priority 1: Flush (Correction from Execute stage)
    // Priority 2: Prediction (Guess from Fetch stage)
    // Priority 3: Normal increment (PC + 4)
    assign pc_next = (flush) ? (branch_taken_ex ? target_ex : pc_ex + 4) : 
                     (predict_taken && btb_hit) ? target_pred : (pc + 4);

endmodule