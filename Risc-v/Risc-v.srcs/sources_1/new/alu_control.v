module alu_control (
    input [6:0] opcode,
    input [2:0] funct3,
    input [6:0] funct7,
    output reg [3:0] alu_ctrl
);

always @(*) begin
    case (opcode)
        7'b0110011: begin
            case ({funct7, funct3})
                {7'b0000000, 3'b000}: alu_ctrl = 4'b0000; // ADD
                {7'b0100000, 3'b000}: alu_ctrl = 4'b1000; // SUB
                {7'b0000000, 3'b111}: alu_ctrl = 4'b0111; // AND
                {7'b0000000, 3'b110}: alu_ctrl = 4'b0110; // OR
                {7'b0000000, 3'b100}: alu_ctrl = 4'b0100; // XOR
                {7'b0000000, 3'b001}: alu_ctrl = 4'b0001; // SLL
                {7'b0000000, 3'b101}: alu_ctrl = 4'b0101; // SRL
                {7'b0100000, 3'b101}: alu_ctrl = 4'b1101; // SRA
                {7'b0000000, 3'b010}: alu_ctrl = 4'b0010; // SLT
                {7'b0000000, 3'b011}: alu_ctrl = 4'b0011; // SLTU
                default:              alu_ctrl = 4'b0000;
            endcase
        end
        7'b0010011: begin
            case (funct3)
                3'b000: alu_ctrl = 4'b0000; // ADDI
                3'b111: alu_ctrl = 4'b0111; // ANDI
                3'b110: alu_ctrl = 4'b0110; // ORI
                3'b100: alu_ctrl = 4'b0100; // XORI
                3'b001: alu_ctrl = 4'b0001; // SLLI
                3'b101: begin
                    if (funct7 == 7'b0000000)
                        alu_ctrl = 4'b0101; // SRLI
                    else
                        alu_ctrl = 4'b1101; // SRAI
                end
                3'b010: alu_ctrl = 4'b0010; // SLTI
                3'b011: alu_ctrl = 4'b0011; // SLTIU
                default: alu_ctrl = 4'b0000;
            endcase
        end
        7'b0000011: alu_ctrl = 4'b0000; // LW  -> ADD
        7'b0100011: alu_ctrl = 4'b0000; // SW  -> ADD
        7'b1100011: alu_ctrl = 4'b1000; // BEQ -> SUB
        default:    alu_ctrl = 4'b0000;
    endcase
end

endmodule 