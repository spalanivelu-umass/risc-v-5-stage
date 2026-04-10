module pc_top (
    input clk,
    input reset
);

// --- WIRE DECLARATIONS ---
wire [31:0] pc, pc_next, instr;
wire [31:0] pc_id, instr_id;
wire [6:0] opcode, funct7;
wire [4:0] rd, rs1, rs2;
wire [2:0] funct3;
wire [31:0] rd1, rd2, imm;

// Execute Stage Wires
wire [31:0] rd1_ex, rd2_ex, imm_ex, alu_result, alu_b;
wire [4:0] rd_ex, rs1_ex, rs2_ex;
wire [6:0] opcode_ex, funct7_ex;
wire [2:0] funct3_ex;
wire [3:0] alu_ctrl;
wire reg_write_ex, zero;

// Write-Back Stage Wires
wire [31:0] alu_result_wb;
wire [4:0] rd_wb;
wire reg_write_wb;

// =====================
// FETCH
// =====================
pc pc_inst (.clk(clk), .reset(reset), .stall(1'b0), .pc_next(pc_next), .pc(pc));
pc_adder adder_inst (.pc(pc), .pc_next(pc_next));
instr_mem imem (.addr(pc), .instr(instr));

if_id if_id_reg (
    .clk(clk), .reset(reset), .stall(1'b0), .flush(1'b0),
    .pc_in(pc), .instr_in(instr), .pc_out(pc_id), .instr_out(instr_id)
);

// =====================
// DECODE
// =====================
decoder dec (.instr(instr_id), .opcode(opcode), .rd(rd), .funct3(funct3), .rs1(rs1), .rs2(rs2), .funct7(funct7));
imm_gen imm_gen_inst (.instr(instr_id), .imm_out(imm));

// RegWrite Logic: 1 for R-type (0110011) and I-type (0010011)
wire reg_write_id = (opcode == 7'b0110011 || opcode == 7'b0010011);

Registerfile rf (
    .clk(clk), .reset(reset), .we(reg_write_wb), 
    .rs1(rs1), .rs2(rs2), .rd(rd_wb), .wd(alu_result_wb),
    .rd1(rd1), .rd2(rd2)
);

id_ex id_ex_reg (
    .clk(clk), .reset(reset),
    .pc_in(pc_id), .rd1_in(rd1), .rd2_in(rd2), .imm_in(imm),
    .rd_in(rd), .opcode_in(opcode), .funct3_in(funct3), .funct7_in(funct7),
    .reg_write_in(reg_write_id),
    // Outputs
    .pc_out(), .rd1_out(rd1_ex), .rd2_out(rd2_ex), .imm_out(imm_ex),
    .rd_out(rd_ex), .opcode_out(opcode_ex), .funct3_out(funct3_ex), .funct7_out(funct7_ex),
    .reg_write_out(reg_write_ex)
);

// =====================
// EXECUTE
// =====================
alu_control alu_ctrl_unit (.opcode(opcode_ex), .funct3(funct3_ex), .funct7(funct7_ex), .alu_ctrl(alu_ctrl));

// The Mux: Chooses between Register Data 2 and the Pipelined Immediate
assign alu_b = (opcode_ex == 7'b0010011) ? imm_ex : rd2_ex;

alu alu_inst (.a(rd1_ex), .b(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result), .zero(zero));

// =====================
// WRITE-BACK BUFFER
// =====================
mem_wb wb_reg (
    .clk(clk), .reset(reset),
    .alu_result_in(alu_result), .rd_in(rd_ex), .reg_write_in(reg_write_ex),
    .alu_result_out(alu_result_wb), .rd_out(rd_wb), .reg_write_out(reg_write_wb)
);

endmodule