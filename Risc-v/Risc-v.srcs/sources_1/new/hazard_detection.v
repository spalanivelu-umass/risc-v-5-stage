module hazard_detection (
    input [4:0] rs1_id,        // From Decode stage
    input [4:0] rs2_id,        // From Decode stage
    input [4:0] rd_ex,         // From Execute stage
    input mem_read_ex,         // High if instruction in EX is a LW
    
    output reg stall           // High when we need to freeze
);

    always @(*) begin
        // If the EX stage is a LOAD and it's writing to a reg we need NOW:
        if (mem_read_ex && ((rd_ex == rs1_id) || (rd_ex == rs2_id))) begin
            stall = 1'b1;      // STALL
        end else begin
            stall = 1'b0;      // Normal operation
        end
    end
endmodule