module hazard_detection (
    input [4:0] rs1_id,
    input [4:0] rs2_id,
    input [4:0] rd_ex,
    input mem_read_ex,
    output reg stall
);

always @(*) begin
    if (mem_read_ex && (rd_ex != 5'b0) &&
        (((rd_ex == rs1_id) && (rs1_id != 5'b0)) ||
         ((rd_ex == rs2_id) && (rs2_id != 5'b0)))) begin
        stall = 1'b1;
    end else begin
        stall = 1'b0;
    end
end

endmodule