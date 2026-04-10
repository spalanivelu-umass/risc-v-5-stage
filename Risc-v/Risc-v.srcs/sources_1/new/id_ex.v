module id_ex (
    input clk, reset,
    input [31:0] pc_in, rd1_in, rd2_in, imm_in,
    input [4:0] rd_in,
    input [6:0] opcode_in,
    input [2:0] funct3_in,
    input [6:0] funct7_in,
    input reg_write_in,

    output reg [31:0] pc_out, rd1_out, rd2_out, imm_out,
    output reg [4:0] rd_out,
    output reg [6:0] opcode_out,
    output reg [2:0] funct3_out,
    output reg [6:0] funct7_out,
    output reg reg_write_out
);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_out <= 0; rd1_out <= 0; rd2_out <= 0; imm_out <= 0;
            rd_out <= 0; opcode_out <= 0; funct3_out <= 0; funct7_out <= 0;
            reg_write_out <= 0;
        end else begin
            pc_out <= pc_in; rd1_out <= rd1_in; rd2_out <= rd2_in; imm_out <= imm_in;
            rd_out <= rd_in; opcode_out <= opcode_in; funct3_out <= funct3_in; funct7_out <= funct7_in;
            reg_write_out <= reg_write_in;
        end
    end
endmodule