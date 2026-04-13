module hazard_detection (
    input [4:0] rs1_id,
    input [4:0] rs2_id,
    input [4:0] rd_ex,
    input mem_read_ex,
    output reg stall
);
    always @(*) begin
        // If the instruction in EX is a LOAD (mem_read == 1)
        // AND its destination (rd) is a source we need in ID (rs1 or rs2)
        if (mem_read_ex && ((rd_ex == rs1_id) || (rd_ex == rs2_id)) && (rd_ex != 0)) begin
            stall = 1'b1; // Trigger the pause
        end else begin
            stall = 1'b0; // Keep running
        end
    end
endmodule