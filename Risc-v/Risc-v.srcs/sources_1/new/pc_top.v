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

// Hazard Detection Wire
wire stall; 

// Execute Stage Wires
wire [31:0] rd1_ex, rd2_ex, imm_ex, alu_result, alu_b;
wire [4:0] rd_ex, rs1_ex, rs2_ex;
wire [6:0] opcode_ex, funct7_ex;
wire [2:0] funct3_ex;
wire [3:0] alu_ctrl;
wire reg_write_ex, zero;

// --- MEMORY CONTROL WIRES ---
wire mem_write_id, mem_read_id, mem_to_reg_id;
wire mem_write_ex, mem_read_ex, mem_to_reg_ex;

// Stall Mux Wires (The "Bubble" Logic)
wire reg_write_final, mem_write_final, mem_read_final, mem_to_reg_final;

// --- FORWARDING WIRES ---
wire [1:0] forwardA, forwardB;
reg [31:0] forward_muxA_out, forward_muxB_out;

// Memory Stage Wires
wire [31:0] read_data_mem, alu_result_mem, rd2_ex_mem;
wire [4:0] rd_mem;
wire reg_write_mem, mem_to_reg_mem, mem_write_mem_out, mem_read_mem_out;

// Write-Back Stage Wires
wire [31:0] alu_result_wb, read_data_wb, final_write_data;
wire [4:0] rd_wb;
wire reg_write_wb, mem_to_reg_wb;

// =====================
// FETCH
// =====================
// If stall is 1, PC will not update
pc pc_inst (
    .clk(clk), 
    .reset(reset), 
    .stall(stall), 
    .pc_next(pc_next), 
    .pc(pc)
);

pc_adder adder_inst (.pc(pc), .pc_next(pc_next));
instr_mem imem (.addr(pc), .instr(instr));

// If stall is 1, IF/ID register keeps the old instruction
if_id if_id_reg (
    .clk(clk), .reset(reset), .stall(stall), .flush(1'b0),
    .pc_in(pc), .instr_in(instr), .pc_out(pc_id), .instr_out(instr_id)
);

// =====================
// DECODE
// =====================
decoder dec (
    .instr(instr_id), .opcode(opcode), .rd(rd), 
    .funct3(funct3), .rs1(rs1), .rs2(rs2), .funct7(funct7)
);

imm_gen imm_gen_inst (.instr(instr_id), .imm_out(imm));

// --- HAZARD DETECTION UNIT ---
hazard_detection hdu (
    .rs1_id(rs1),
    .rs2_id(rs2),
    .rd_ex(rd_ex),
    .mem_read_ex(mem_read_ex),
    .stall(stall)
);

// Basic Control Signal Generation
assign reg_write_id  = (opcode == 7'b0110011 || opcode == 7'b0010011 || opcode == 7'b0000011);
assign mem_write_id  = (opcode == 7'b0100011);
assign mem_read_id   = (opcode == 7'b0000011);
assign mem_to_reg_id = (opcode == 7'b0000011);

// --- THE BUBBLE MUX ---
// If a stall occurs, we force control signals to 0 so the EX stage does nothing.
assign reg_write_final  = (stall) ? 1'b0 : reg_write_id;
assign mem_write_final  = (stall) ? 1'b0 : mem_write_id;
assign mem_read_final   = (stall) ? 1'b0 : mem_read_id;
assign mem_to_reg_final = (stall) ? 1'b0 : mem_to_reg_id;

Registerfile rf (
    .clk(clk), .reset(reset), .we(reg_write_wb), 
    .rs1(rs1), .rs2(rs2), .rd(rd_wb), .wd(final_write_data),
    .rd1(rd1), .rd2(rd2)
);

id_ex id_ex_reg (
    .clk(clk), .reset(reset),
    .pc_in(pc_id), .rd1_in(rd1), .rd2_in(rd2), .imm_in(imm),
    .rd_in(rd), .rs1_in(rs1), .rs2_in(rs2),
    .opcode_in(opcode), .funct3_in(funct3), .funct7_in(funct7),
    .reg_write_in(reg_write_final), 
    .mem_write_in(mem_write_final),
    .mem_read_in(mem_read_final),
    .mem_to_reg_in(mem_to_reg_final),
    // Outputs
    .rd1_out(rd1_ex), .rd2_out(rd2_ex), .imm_out(imm_ex),
    .rd_out(rd_ex), .rs1_out(rs1_ex), .rs2_out(rs2_ex),
    .opcode_out(opcode_ex), .funct3_out(funct3_ex), .funct7_out(funct7_ex),
    .reg_write_out(reg_write_ex),
    .mem_write_out(mem_write_ex),
    .mem_read_out(mem_read_ex),
    .mem_to_reg_out(mem_to_reg_ex)
);

// =====================
// FORWARDING UNIT
// =====================
forwarding_unit fwd_unit (
    .rs1_ex(rs1_ex), .rs2_ex(rs2_ex),
    .rd_mem(rd_mem), .rd_wb(rd_wb), 
    .reg_write_mem(reg_write_mem), .reg_write_wb(reg_write_wb),
    .forwardA(forwardA), .forwardB(forwardB)
);

// =====================
// EXECUTE
// =====================
always @(*) begin
    case (forwardA)
        2'b10: forward_muxA_out = alu_result_mem;
        2'b01: forward_muxA_out = final_write_data;
        default: forward_muxA_out = rd1_ex;
    endcase
end

always @(*) begin
    case (forwardB)
        2'b10: forward_muxB_out = alu_result_mem;
        2'b01: forward_muxB_out = final_write_data;
        default: forward_muxB_out = rd2_ex;
    endcase
end

alu_control alu_ctrl_unit (
    .opcode(opcode_ex), .funct3(funct3_ex), 
    .funct7(funct7_ex), .alu_ctrl(alu_ctrl)
);

assign alu_b = (opcode_ex == 7'b0010011 || opcode_ex == 7'b0000011 || opcode_ex == 7'b0100011) ? imm_ex : forward_muxB_out;

alu alu_inst (.a(forward_muxA_out), .b(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result), .zero(zero));

ex_mem ex_mem_reg (
    .clk(clk), .reset(reset),
    .alu_result_in(alu_result), .rd2_in(forward_muxB_out), .rd_in(rd_ex),
    .reg_write_in(reg_write_ex), .mem_write_in(mem_write_ex), 
    .mem_read_in(mem_read_ex), .mem_to_reg_in(mem_to_reg_ex),
    .alu_result_out(alu_result_mem), .rd2_out(rd2_ex_mem), .rd_out(rd_mem),
    .reg_write_out(reg_write_mem), .mem_write_out(mem_write_mem_out), 
    .mem_read_out(mem_read_mem_out), .mem_to_reg_out(mem_to_reg_mem)
);

// =====================
// MEMORY
// =====================
data_mem dmem (
    .clk(clk), 
    .mem_write(mem_write_mem_out), 
    .mem_read(mem_read_mem_out), 
    .addr(alu_result_mem), 
    .write_data(rd2_ex_mem), 
    .read_data(read_data_mem)
);

mem_wb wb_reg (
    .clk(clk), .reset(reset),
    .alu_result_in(alu_result_mem), .read_data_in(read_data_mem), .rd_in(rd_mem), 
    .reg_write_in(reg_write_mem), .mem_to_reg_in(mem_to_reg_mem),
    .alu_result_out(alu_result_wb), .read_data_out(read_data_wb), .rd_out(rd_wb), 
    .reg_write_out(reg_write_wb), .mem_to_reg_out(mem_to_reg_wb)
);

// =====================
// WRITE-BACK MUX
// =====================
assign final_write_data = (mem_to_reg_wb) ? read_data_wb : alu_result_wb;

endmodule