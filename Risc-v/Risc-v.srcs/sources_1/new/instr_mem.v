module instr_mem (
    input [31:0] addr,
    output [31:0] instr
);

reg [31:0] memory [0:255];

initial begin

    // --- 1. Load Initial Values ---
    memory[0] = 32'h00A00093; // addi x1, x0, 10      (x1 = 10)
    memory[1] = 32'h00000013; // NOP
    memory[2] = 32'h00000013; // NOP
    memory[3] = 32'h00000013; // NOP
    
    memory[4] = 32'h00300113; // addi x2, x0, 3       (x2 = 3)
    memory[5] = 32'h00000013; // NOP
    memory[6] = 32'h00000013; // NOP
    memory[7] = 32'h00000013; // NOP

    // --- 2. Test R-Type Math (ADD & SUB) ---
    memory[8] = 32'h002081b3; // add x3, x1, x2       (x3 = 10 + 3 = 13)
    memory[9] = 32'h00000013; // NOP
    memory[10]= 32'h00000013; // NOP
    memory[11]= 32'h00000013; // NOP

    memory[12]= 32'h40208233; // sub x4, x1, x2       (x4 = 10 - 3 = 7)
    memory[13]= 32'h00000013; // NOP
    memory[14]= 32'h00000013; // NOP
    memory[15]= 32'h00000013; // NOP

    // --- 3. Test Logic (AND & XOR) ---
    memory[16]= 32'h0020f2b3; // and x5, x1, x2       (x5 = 10 & 3 = 2)
    memory[17]= 32'h00000013; // NOP
    memory[18]= 32'h00000013; // NOP
    memory[19]= 32'h00000013; // NOP

    memory[20]= 32'h0020c333; // xor x6, x1, x2       (x6 = 10 ^ 3 = 9)
    memory[21]= 32'h00000013; // NOP
    memory[22]= 32'h00000013; // NOP
    memory[23]= 32'h00000013; // NOP

    // --- 4. Test Shifts & Comparison ---
    memory[24]= 32'h002093b3; // sll x7, x1, x2       (x7 = 10 << 3 = 80)
    memory[25]= 32'h00000013; // NOP
    memory[26]= 32'h00000013; // NOP
    memory[27]= 32'h00000013; // NOP

    memory[28]= 32'h00112433; // slt x8, x2, x1
end

// Word aligned access
assign instr = memory[addr[9:2]];

endmodule