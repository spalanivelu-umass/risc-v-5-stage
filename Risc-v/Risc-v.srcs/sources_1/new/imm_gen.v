module imm_gen (
    input [31:0] instr,
    output reg [31:0] imm_out
);

always @(*) begin
    case (instr[6:0])  // opcode

        // I-type (ADDI, ANDI, ORI, etc.)
        7'b0010011: begin
            imm_out = {{20{instr[31]}}, instr[31:20]};
        end 

        // Load instructions (future use)
        7'b0000011: begin
            imm_out = {{20{instr[31]}}, instr[31:20]};
        end

        // Store instructions (future use)
        7'b0100011: begin
            imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};
        end

        default: begin
            imm_out = 32'b0;
        end
    endcase
end

endmodule