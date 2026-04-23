module instr_mem (
    input [31:0] addr,
    output [31:0] instr
);

reg [31:0] memory [0:255];
integer i;

initial begin
for (i = 0; i < 256; i = i + 1)
    memory[i] = 32'h00000013; // nop: addi x0, x0, 0

// Tough OoO dependency test
memory[0]  = 32'h00700093; // addi x1,  x0, 7    => x1  = 7
memory[1]  = 32'h00300113; // addi x2,  x0, 3    => x2  = 3
memory[2]  = 32'h002081b3; // add  x3,  x1, x2   => x3  = 10
memory[3]  = 32'h00110233; // add  x4,  x2, x1   => x4  = 10, independent of x3
memory[4]  = 32'h004182b3; // add  x5,  x3, x4   => x5  = 20, waits for x3/x4
memory[5]  = 32'h00308333; // add  x6,  x1, x3   => x6  = 17, waits for x3
memory[6]  = 32'h006283b3; // add  x7,  x5, x6   => x7  = 37, waits for x5/x6
memory[7]  = 32'h00238413; // addi x8,  x7, 2    => x8  = 39, waits for x7
memory[8]  = 32'h008384b3; // add  x9,  x7, x8   => x9  = 76, waits for x7/x8
memory[9]  = 32'h00948533; // add  x10, x9, x9   => x10 = 152, waits for x9 twice
memory[10] = 32'h0000006f; // jal x0, 0          infinite loop

end

// Word aligned access
assign instr = memory[addr[9:2]];

endmodule
