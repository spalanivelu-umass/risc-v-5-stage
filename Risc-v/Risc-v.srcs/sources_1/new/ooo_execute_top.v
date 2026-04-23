module ooo_execute_top (
    input  clk,
    input  reset,
    input  dispatch_valid,
    input  [5:0]  alu_op,
    input  [31:0] rs1_val, rs2_val,
    input  [4:0]  rs1_tag, rs2_tag,
    input  rs1_ready, rs2_ready,
    input  [3:0]  instr_id,
    output reg        cdb_valid,
    output reg [3:0]  cdb_tag,
    output reg [31:0] cdb_result,
    output wire       rs_full
);

    reg [7:0]  busy;
    reg [5:0]  op [7:0];
    reg [31:0] Vj [7:0], Vk [7:0];
    reg [3:0]  Qj [7:0], Qk [7:0];
    reg [7:0]  Qj_ready, Qk_ready;
    reg [3:0]  dest_tag [7:0];

    integer i;
    integer issue_idx;
    integer dispatch_idx;

    always @(posedge clk) begin
        if (reset) begin
            busy       = 8'b0;
            Qj_ready   = 8'b0;
            Qk_ready   = 8'b0;
            cdb_valid  = 1'b0;
            cdb_tag    = 4'b0;
            cdb_result = 32'b0;
            for (i = 0; i < 8; i = i + 1) begin
                Vj[i]       = 32'b0;
                Vk[i]       = 32'b0;
                Qj[i]       = 4'b0;
                Qk[i]       = 4'b0;
                dest_tag[i] = 4'b0;
                op[i]       = 6'b0;
            end
        end else begin
            if (cdb_valid) begin
                for (i = 0; i < 8; i = i + 1) begin
                    if (busy[i]) begin
                        if (!Qj_ready[i] && Qj[i] == cdb_tag) begin
                            Vj[i]       = cdb_result;
                            Qj_ready[i] = 1'b1;
                        end
                        if (!Qk_ready[i] && Qk[i] == cdb_tag) begin
                            Vk[i]       = cdb_result;
                            Qk_ready[i] = 1'b1;
                        end
                    end
                end
            end

            cdb_valid = 1'b0;
            issue_idx = -1;

            for (i = 0; i < 8; i = i + 1) begin
                if (issue_idx == -1 && busy[i] && Qj_ready[i] && Qk_ready[i]) begin
                    issue_idx = i;
                    cdb_valid = 1'b1;
                    cdb_tag   = dest_tag[i];
                    case (op[i])
                        6'b000000: cdb_result = Vj[i] + Vk[i];
                        6'b100000: cdb_result = Vj[i] - Vk[i];
                        6'b000111: cdb_result = Vj[i] & Vk[i];
                        6'b000110: cdb_result = Vj[i] | Vk[i];
                        6'b000100: cdb_result = Vj[i] ^ Vk[i];
                        6'b000001: cdb_result = Vj[i] << Vk[i][4:0];
                        default:   cdb_result = Vj[i] + Vk[i];
                    endcase
                    busy[i] = 1'b0;
                end
            end

            if (dispatch_valid && !rs_full) begin
                dispatch_idx = -1;
                for (i = 0; i < 8; i = i + 1) begin
                    if (dispatch_idx == -1 && !busy[i])
                        dispatch_idx = i;
                end

                if (dispatch_idx != -1) begin
                    busy[dispatch_idx]     = 1'b1;
                    op[dispatch_idx]       = alu_op;
                    dest_tag[dispatch_idx] = instr_id;
                    Vj[dispatch_idx]       = rs1_ready ? rs1_val : 32'b0;
                    Qj[dispatch_idx]       = rs1_ready ? 4'b0 : rs1_tag[3:0];
                    Qj_ready[dispatch_idx] = rs1_ready;
                    Vk[dispatch_idx]       = rs2_ready ? rs2_val : 32'b0;
                    Qk[dispatch_idx]       = rs2_ready ? 4'b0 : rs2_tag[3:0];
                    Qk_ready[dispatch_idx] = rs2_ready;
                end
            end
        end
    end

    assign rs_full = &busy;

endmodule
