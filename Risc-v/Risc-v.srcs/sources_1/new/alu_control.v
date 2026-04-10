module alu_control (
    input [6:0] opcode,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] alu_ctrl
);

always @(*) begin
    case (opcode)

        // =====================
        // R-TYPE instructions
        // =====================
        7'b0110011: begin
            case ({funct7, funct3})
                {7'b0000000,3'b000}: alu_ctrl = 4'b0000; // ADD
                {7'b0100000,3'b000}: alu_ctrl = 4'b0001; // SUB
                {7'b0000000,3'b111}: alu_ctrl = 4'b0010; // AND
                {7'b0000000,3'b110}: alu_ctrl = 4'b0011; // OR
                {7'b0000000,3'b100}: alu_ctrl = 4'b0100; // XOR
                {7'b0000000,3'b001}: alu_ctrl = 4'b0101; // SLL
                {7'b0000000,3'b101}: alu_ctrl = 4'b0110; // SRL
                {7'b0100000,3'b101}: alu_ctrl = 4'b0111; // SRA
                {7'b0000000,3'b010}: alu_ctrl = 4'b1000; // SLT
                {7'b0000000,3'b011}: alu_ctrl = 4'b1001; // SLTU
                default: alu_ctrl = 4'b0000;
            endcase
        end

        // =====================
        // I-TYPE instructions
        // =====================
        7'b0010011: begin
            case (funct3)
                3'b000: alu_ctrl = 4'b0000; // ADDI
                3'b111: alu_ctrl = 4'b0010; // ANDI
                3'b110: alu_ctrl = 4'b0011; // ORI
                3'b100: alu_ctrl = 4'b0100; // XORI
                3'b001: alu_ctrl = 4'b0101; // SLLI

                3'b101: begin
                    if (funct7 == 7'b0000000)
                        alu_ctrl = 4'b0110; // SRLI
                    else
                        alu_ctrl = 4'b0111; // SRAI
                end

                3'b010: alu_ctrl = 4'b1000; // SLTI
                3'b011: alu_ctrl = 4'b1001; // SLTIU

                default: alu_ctrl = 4'b0000;
            endcase
        end

        // =====================
        // Default
        // =====================
        default: alu_ctrl = 4'b0000;
    endcase
end

endmodule