module instr_mem (
    input [31:0] addr,
    output [31:0] instr
);

reg [31:0] memory [0:255];

initial begin

    // 1. Load value from address 0 into x1
    memory[0] = 32'h00002083; // lw x1, 0(x0)
    
    // 2. Use x1 immediately (This SHOULD trigger the stall)
    memory[1] = 32'h00108133; // add x2, x1, x1
    
    // 3. An unrelated instruction
    memory[2] = 32'h000002b3; // add x5, x0, x0

end

// Word aligned access
assign instr = memory[addr[9:2]];

endmodule