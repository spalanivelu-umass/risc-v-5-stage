module Registerfile(
    input clk,
    input reset,
    input we,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] wd,

    output [31:0] rd1,
    output [31:0] rd2
);

reg [31:0] registers [31:0];
integer i;

always @(posedge clk or posedge reset) begin   // ✅ FIXED HERE
    if (reset) begin
        for(i = 0; i < 32; i = i + 1)
            registers[i] <= 32'b0;
    end
    else begin
        if (we && rd != 0)
            registers[rd] <= wd;
    end
end

assign rd1 = (rs1 == 0) ? 32'b0 : registers[rs1];
assign rd2 = (rs2 == 0) ? 32'b0 : registers[rs2];

endmodule