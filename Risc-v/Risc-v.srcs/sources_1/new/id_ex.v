module id_ex (
    input clk, reset, flush,
    input [31:0] pc_in, rd1_in, rd2_in, imm_in,
    input [4:0] rd_in, rs1_in, rs2_in,
    input [6:0] opcode_in,
    input [2:0] funct3_in,
    input [6:0] funct7_in,
    input reg_write_in,
    input mem_write_in,
    input mem_read_in,
    input mem_to_reg_in,
    
    // Prediction Metadata
    input predict_taken_in,
    input [9:0] index_in,          // NEW: Index from if_id

    output reg [31:0] pc_out, rd1_out, rd2_out, imm_out,
    output reg [4:0] rd_out, rs1_out, rs2_out,
    output reg [6:0] opcode_out,
    output reg [2:0] funct3_out,
    output reg [6:0] funct7_out,
    output reg reg_write_out,
    output reg mem_write_out,
    output reg mem_read_out,
    output reg mem_to_reg_out,
    
    // Prediction Metadata Output
    output reg predict_taken_out,
    output reg [9:0] index_out     // NEW: Index to Execute stage (Gshare update)
);
    always @(posedge clk or posedge reset) begin
        if (reset || flush) begin
            pc_out <= 0; rd1_out <= 0; rd2_out <= 0; imm_out <= 0;
            rd_out <= 0; rs1_out <= 0; rs2_out <= 0;
            opcode_out <= 0; funct3_out <= 0; funct7_out <= 0;
            reg_write_out <= 0;
            mem_write_out <= 0;
            mem_read_out <= 0;
            mem_to_reg_out <= 0;
            predict_taken_out <= 0;
            index_out <= 10'b0;    // Reset the index
        end else begin
            pc_out <= pc_in; rd1_out <= rd1_in; rd2_out <= rd2_in; imm_out <= imm_in;
            rd_out <= rd_in; rs1_out <= rs1_in; rs2_out <= rs2_in;
            opcode_out <= opcode_in; funct3_out <= funct3_in; funct7_out <= funct7_in;
            reg_write_out <= reg_write_in;
            mem_write_out <= mem_write_in;
            mem_read_out <= mem_read_in;
            mem_to_reg_out <= mem_to_reg_in;
            predict_taken_out <= predict_taken_in;
            index_out <= index_in; // Pass the index through
        end
    end
endmodule