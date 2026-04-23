module pc_top (
    input clk,
    input reset,
    output [31:0] write_back_data
);

wire [31:0] pc, pc_next, instr;
wire [31:0] pc_id, instr_id;
wire [6:0] opcode, funct7;
wire [4:0] rd, rs1, rs2;
wire [2:0] funct3;
wire [31:0] rd1, rd2, imm;

wire stall, flush;
wire reg_write_id, mem_write_id, mem_read_id, mem_to_reg_id;
wire [6:0] opcode_ex;
wire [31:0] final_write_data;

wire rs_full;
wire cdb_valid;
wire [3:0] cdb_tag;
wire [31:0] cdb_result;
reg  [3:0] next_tag;

reg [31:0] reg_busy;
reg [3:0]  reg_tag [31:0];
reg [4:0]  tag_to_rd_map [15:1];
integer tag_init_idx;

wire [31:0] pc_ex, target_pred, target_ex;
wire predict_taken, btb_hit, predict_taken_ex, branch_resolved_ex, branch_taken_ex;
wire [9:0] index_fetch, index_id, index_ex_wire;

wire [31:0] rd1_ex, rd2_ex, imm_ex, alu_result, alu_b, alu_result_mem, rd2_ex_mem, read_data_mem;
wire [31:0] alu_result_wb, read_data_wb;
wire [4:0] rd_ex, rs1_ex, rs2_ex, rd_mem, rd_wb;
wire [6:0] funct7_ex;
wire [2:0] funct3_ex;
wire [3:0] alu_ctrl;
wire reg_write_ex, mem_write_ex, mem_read_ex, mem_to_reg_ex, zero;
wire reg_write_mem, mem_to_reg_mem, mem_write_mem_out, mem_read_mem_out;
wire reg_write_wb, mem_to_reg_wb;

wire ooo_dispatch_valid;
wire i_type_alu_id;
wire [5:0] ooo_alu_op;
wire [31:0] ooo_rs1_val, ooo_rs2_val;
wire [3:0] ooo_rs1_tag, ooo_rs2_tag;
wire ooo_rs1_cdb_match, ooo_rs2_cdb_match;
wire ooo_rs1_ready, ooo_rs2_ready;

wire wb_collision;
assign wb_collision = cdb_valid && reg_write_wb;

assign i_type_alu_id      = (opcode == 7'b0010011);
assign ooo_dispatch_valid = (rd != 5'd0) && (opcode == 7'b0110011 || i_type_alu_id);
assign ooo_alu_op         = {funct7[5], 2'b00, funct3};
assign ooo_rs1_tag        = reg_tag[rs1];
assign ooo_rs2_tag        = i_type_alu_id ? 4'b0 : reg_tag[rs2];
assign ooo_rs1_cdb_match  = cdb_valid && reg_busy[rs1] && (ooo_rs1_tag == cdb_tag);
assign ooo_rs2_cdb_match  = cdb_valid && !i_type_alu_id && reg_busy[rs2] && (ooo_rs2_tag == cdb_tag);
assign ooo_rs1_ready      = !reg_busy[rs1] || ooo_rs1_cdb_match;
assign ooo_rs2_ready      = i_type_alu_id || !reg_busy[rs2] || ooo_rs2_cdb_match;
assign ooo_rs1_val        = ooo_rs1_cdb_match ? cdb_result : rd1;
assign ooo_rs2_val        = i_type_alu_id     ? imm :
                            ooo_rs2_cdb_match ? cdb_result : rd2;

// WB collision registers
reg        wb_pending;
reg [4:0]  wb_pending_rd;
reg [31:0] wb_pending_data;

always @(posedge clk) begin
    if (reset) begin
        next_tag        <= 4'd1;
        reg_busy        <= 32'b0;
        wb_pending      <= 1'b0;
        wb_pending_rd   <= 5'b0;
        wb_pending_data <= 32'b0;
        for (tag_init_idx = 0; tag_init_idx < 32; tag_init_idx = tag_init_idx + 1)
            reg_tag[tag_init_idx] <= 4'b0;
        for (tag_init_idx = 1; tag_init_idx < 16; tag_init_idx = tag_init_idx + 1)
            tag_to_rd_map[tag_init_idx] <= 5'b0;
    end else begin
        if (wb_pending && !cdb_valid)
            wb_pending <= 1'b0;

        if (wb_collision && reg_write_wb && (rd_wb != 5'b0)) begin
            wb_pending      <= 1'b1;
            wb_pending_rd   <= rd_wb;
            wb_pending_data <= (mem_to_reg_wb) ? read_data_wb : alu_result_wb;
        end

        if (ooo_dispatch_valid && !stall && !rs_full && !wb_collision) begin
            tag_to_rd_map[next_tag] <= rd;
            if (rd != 5'd0) begin
                reg_busy[rd] <= 1'b1;
                reg_tag[rd]  <= next_tag;
            end
            next_tag <= (next_tag == 4'd15) ? 4'd1 : next_tag + 1;
        end

        if (cdb_valid && cdb_tag != 4'b0 && reg_tag[tag_to_rd_map[cdb_tag]] == cdb_tag) begin
            reg_busy[tag_to_rd_map[cdb_tag]] <= 1'b0;
            reg_tag[tag_to_rd_map[cdb_tag]]  <= 4'b0;
        end
    end
end

pc_adder adder_inst (
    .pc(pc), .pc_ex(pc_ex), .target_ex(target_ex), .target_pred(target_pred),
    .predict_taken(predict_taken), .btb_hit(btb_hit), .flush(flush),
    .branch_taken_ex(branch_taken_ex), .pc_next(pc_next)
);

pc pc_inst (
    .clk(clk), .reset(reset), .stall(stall || rs_full || wb_collision),
    .pc_next(pc_next), .pc(pc)
);

instr_mem imem (.addr(pc), .instr(instr));

gshare_predictor gshare (
    .clk(clk), .reset(reset), .pc_fetch(pc), .index_ex(index_ex_wire),
    .branch_resolved(branch_resolved_ex), .branch_taken_ex(branch_taken_ex),
    .index_fetch(index_fetch), .predict_taken(predict_taken)
);

btb btb_inst (
    .clk(clk), .reset(reset), .pc_fetch(pc), .pc_ex(pc_ex), .target_ex(target_ex),
    .branch_resolved(branch_resolved_ex), .branch_taken_ex(branch_taken_ex),
    .target_pred(target_pred), .hit(btb_hit)
);

if_id if_id_reg (
    .clk(clk), .reset(reset), .stall(stall || rs_full || wb_collision), .flush(flush),
    .pc_in(pc), .instr_in(instr), .index_in(index_fetch),
    .pc_out(pc_id), .instr_out(instr_id), .index_out(index_id)
);

decoder dec (
    .instr(instr_id), .opcode(opcode), .rd(rd),
    .funct3(funct3), .rs1(rs1), .rs2(rs2), .funct7(funct7)
);

imm_gen imm_gen_inst (.instr(instr_id), .imm_out(imm));

hazard_detection hdu (
    .rs1_id(rs1), .rs2_id(rs2), .rd_ex(rd_ex),
    .mem_read_ex(mem_read_ex), .stall(stall)
);

assign reg_write_id  = (opcode == 7'b0110011 || opcode == 7'b0010011 || opcode == 7'b0000011);
assign mem_write_id  = (opcode == 7'b0100011);
assign mem_read_id   = (opcode == 7'b0000011);
assign mem_to_reg_id = (opcode == 7'b0000011);

wire reg_write_final, mem_write_final, mem_read_final, mem_to_reg_final;
assign reg_write_final  = (stall || rs_full || wb_collision || ooo_dispatch_valid) ? 1'b0 : reg_write_id;
assign mem_write_final  = (stall || rs_full || wb_collision) ? 1'b0 : mem_write_id;
assign mem_read_final   = (stall || rs_full || wb_collision) ? 1'b0 : mem_read_id;
assign mem_to_reg_final = (stall || rs_full || wb_collision) ? 1'b0 : mem_to_reg_id;

ooo_execute_top ooo_unit (
    .clk(clk), .reset(reset),
    .dispatch_valid(ooo_dispatch_valid && !stall && !rs_full && !wb_collision),
    .alu_op(ooo_alu_op),
    .rs1_val(ooo_rs1_val), .rs2_val(ooo_rs2_val),
    .rs1_tag({1'b0, ooo_rs1_tag}), .rs2_tag({1'b0, ooo_rs2_tag}),
    .rs1_ready(ooo_rs1_ready),
    .rs2_ready(ooo_rs2_ready),
    .instr_id(next_tag),
    .cdb_valid(cdb_valid), .cdb_tag(cdb_tag), .cdb_result(cdb_result),
    .rs_full(rs_full)
);

Registerfile rf (
    .clk(clk), .reset(reset),
    .we(cdb_valid || reg_write_wb || wb_pending),
    .rs1(rs1), .rs2(rs2),
    .rd(wb_pending && !cdb_valid ? wb_pending_rd :
        cdb_valid               ? tag_to_rd_map[cdb_tag] : rd_wb),
    .wd(wb_pending && !cdb_valid ? wb_pending_data : final_write_data),
    .rd1(rd1), .rd2(rd2)
);

id_ex id_ex_reg (
    .clk(clk), .reset(reset), .flush(flush),
    .pc_in(pc_id), .rd1_in(rd1), .rd2_in(rd2), .imm_in(imm),
    .rd_in(rd), .rs1_in(rs1), .rs2_in(rs2),
    .opcode_in(opcode), .funct3_in(funct3), .funct7_in(funct7),
    .reg_write_in(reg_write_final), .mem_write_in(mem_write_final),
    .mem_read_in(mem_read_final), .mem_to_reg_in(mem_to_reg_final),
    .predict_taken_in(predict_taken), .index_in(index_id),
    .pc_out(pc_ex), .rd1_out(rd1_ex), .rd2_out(rd2_ex), .imm_out(imm_ex),
    .rd_out(rd_ex), .rs1_out(rs1_ex), .rs2_out(rs2_ex),
    .opcode_out(opcode_ex),
    .funct3_out(funct3_ex), .funct7_out(funct7_ex),
    .reg_write_out(reg_write_ex), .mem_write_out(mem_write_ex),
    .mem_read_out(mem_read_ex), .mem_to_reg_out(mem_to_reg_ex),
    .predict_taken_out(predict_taken_ex), .index_out(index_ex_wire)
);

assign branch_resolved_ex = (opcode_ex == 7'b1100011);
assign branch_taken_ex    = (branch_resolved_ex && zero);
assign target_ex          = pc_ex + imm_ex;
assign flush              = branch_resolved_ex && (branch_taken_ex != predict_taken_ex);

wire [1:0] forwardA, forwardB;
reg [31:0] forward_muxA_out, forward_muxB_out;

forwarding_unit fwd_unit (
    .rs1_ex(rs1_ex), .rs2_ex(rs2_ex), .rd_mem(rd_mem), .rd_wb(rd_wb),
    .reg_write_mem(reg_write_mem), .reg_write_wb(reg_write_wb),
    .forwardA(forwardA), .forwardB(forwardB)
);

always @(*) begin
    case (forwardA)
        2'b10:   forward_muxA_out = alu_result_mem;
        2'b01:   forward_muxA_out = final_write_data;
        default: forward_muxA_out = rd1_ex;
    endcase
end

always @(*) begin
    case (forwardB)
        2'b10:   forward_muxB_out = alu_result_mem;
        2'b01:   forward_muxB_out = final_write_data;
        default: forward_muxB_out = rd2_ex;
    endcase
end

alu_control alu_ctrl_unit (
    .opcode(opcode_ex), .funct3(funct3_ex), .funct7(funct7_ex), .alu_ctrl(alu_ctrl)
);

assign alu_b = (opcode_ex == 7'b0010011 ||
                opcode_ex == 7'b0000011 ||
                opcode_ex == 7'b0100011) ? imm_ex : forward_muxB_out;

alu alu_inst (
    .a(forward_muxA_out), .b(alu_b),
    .alu_ctrl(alu_ctrl), .result(alu_result), .zero(zero)
);

ex_mem ex_mem_reg (
    .clk(clk), .reset(reset),
    .alu_result_in(alu_result), .rd2_in(forward_muxB_out), .rd_in(rd_ex),
    .reg_write_in(reg_write_ex), .mem_write_in(mem_write_ex),
    .mem_read_in(mem_read_ex), .mem_to_reg_in(mem_to_reg_ex),
    .alu_result_out(alu_result_mem), .rd2_out(rd2_ex_mem), .rd_out(rd_mem),
    .reg_write_out(reg_write_mem), .mem_write_out(mem_write_mem_out),
    .mem_read_out(mem_read_mem_out), .mem_to_reg_out(mem_to_reg_mem)
);

data_mem dmem (
    .clk(clk), .mem_write(mem_write_mem_out), .mem_read(mem_read_mem_out),
    .addr(alu_result_mem), .write_data(rd2_ex_mem), .read_data(read_data_mem)
);

mem_wb wb_reg (
    .clk(clk), .reset(reset),
    .alu_result_in(alu_result_mem), .read_data_in(read_data_mem), .rd_in(rd_mem),
    .reg_write_in(reg_write_mem), .mem_to_reg_in(mem_to_reg_mem),
    .alu_result_out(alu_result_wb), .read_data_out(read_data_wb), .rd_out(rd_wb),
    .reg_write_out(reg_write_wb), .mem_to_reg_out(mem_to_reg_wb)
);

assign final_write_data = (cdb_valid)     ? cdb_result   :
                          (mem_to_reg_wb) ? read_data_wb : alu_result_wb;

assign write_back_data = final_write_data;

endmodule
