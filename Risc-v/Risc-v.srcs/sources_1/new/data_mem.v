module data_mem (
    input clk,
    input mem_write,           // High for SW
    input mem_read,            // High for LW
    input [31:0] addr,         // From ALU Result
    input [31:0] write_data,   // From rs2_ex_mem
    output [31:0] read_data    // To MEM/WB register
);
    // 64 words of memory (256 bytes)
    reg [31:0] ram [0:63];     

    // Initialize some data so you can test LW immediately
    initial begin
        ram[0] = 32'h0000000A; // Value 10 at address 0
        ram[1] = 32'h00000014; // Value 20 at address 4
    end

    // Synchronous Write (Standard for FPGA RAM)
    always @(posedge clk) begin
        if (mem_write)
            ram[addr[7:2]] <= write_data; 
    end

    // Asynchronous Read (Easier for basic pipeline timing)
    assign read_data = (mem_read) ? ram[addr[7:2]] : 32'b0;

endmodule