module mem_wb (
    input clk, reset,
    
    // Data Inputs
    input [31:0] alu_result_in,
    input [31:0] read_data_in,    // Data from RAM
    input [4:0]  rd_in,
    
    // Control Inputs
    input reg_write_in,
    input mem_to_reg_in,          // Control for the final mux

    // Data Outputs
    output reg [31:0] alu_result_out,
    output reg [31:0] read_data_out,
    output reg [4:0]  rd_out,
    
    // Control Outputs
    output reg reg_write_out,
    output reg mem_to_reg_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            alu_result_out <= 0;
            read_data_out  <= 0;
            rd_out         <= 0;
            reg_write_out  <= 0;
            mem_to_reg_out <= 0;
        end else begin
            alu_result_out <= alu_result_in;
            read_data_out  <= read_data_in;
            rd_out         <= rd_in;
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
        end
    end
endmodule