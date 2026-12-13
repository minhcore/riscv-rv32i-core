module program_counter #(
	parameter logic [31:0] RESET_VECTOR = 32'h0000_0000	
)(
	input logic		clk,
	input logic 		rst_n,
	input logic		en,
	input logic [31:0] 	PC_In,

	output logic [31:0]	PC_Out
);

always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		PC_Out <= RESET_VECTOR;
	end else if (en) begin
		PC_Out <= PC_In;
	end
end

endmodule
