module instr_mem (
    input [31:0] addr,
    output [31:0] instr
);

reg [31:0] memory [0:255];

initial begin

    // --- 1. Load Initial Values ---
memory[0] = 32'h00002503; // lw x10, 0(x0)
    
    // 2. NOP (Mandatory for now because we don't have stalling logic yet)
    memory[1] = 32'h00000013; // addi x0, x0, 0
    
    // 3. Add 5 to the loaded value (Result should be 10 + 5 = 15 or 0xF)
    memory[2] = 32'h00550593; // addi x11, x10, 5
    
    // 4. More NOPs to clear the pipeline
    memory[3] = 32'h00000013;
    memory[4] = 32'h00000013;
end

// Word aligned access
assign instr = memory[addr[9:2]];

endmodule