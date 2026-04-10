module forwarding_unit (
    input [4:0] rs1_ex,        // From ID/EX register
    input [4:0] rs2_ex,        // From ID/EX register
    input [4:0] rd_mem,        // From EX/MEM register
    input [4:0] rd_wb,         // From MEM/WB register
    input reg_write_mem,       // Is the MEM stage instruction writing to a reg?
    input reg_write_wb,        // Is the WB stage instruction writing to a reg?
    
    output reg [1:0] forwardA, // Mux control for ALU input A
    output reg [1:0] forwardB  // Mux control for ALU input B
);

    always @(*) begin
        // --- Forward A (Operand 1) ---
        // Priority 1: EX/MEM Hazard (The most recent instruction)
        if (reg_write_mem && (rd_mem != 5'b0) && (rd_mem == rs1_ex))
            forwardA = 2'b10;
        // Priority 2: MEM/WB Hazard (Two instructions ago)
        else if (reg_write_wb && (rd_wb != 5'b0) && (rd_wb == rs1_ex))
            forwardA = 2'b01;
        else
            forwardA = 2'b00; // No forwarding (use Register File)

        // --- Forward B (Operand 2) ---
        if (reg_write_mem && (rd_mem != 5'b0) && (rd_mem == rs2_ex))
            forwardB = 2'b10;
        else if (reg_write_wb && (rd_wb != 5'b0) && (rd_wb == rs2_ex))
            forwardB = 2'b01;
        else
            forwardB = 2'b00;
    end
endmodule