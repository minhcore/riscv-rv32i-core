module instruction_memory #(
	parameter DEPTH = 16
)(
	input logic		clk,
	input logic		rst_n,
	input logic		clr,
	input logic		en,
	input logic [31:0] 	A,

	output logic [31:0]	Instr
);

localparam addr_index = $clog2(DEPTH);

logic [31:0] mem [DEPTH];

initial begin
	$readmemh("sim/mem.hex", mem);
end

always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		Instr <= 32'd0;
	end else if (clr) begin
		Instr <= 32'd0;
	end else if (en) begin
		Instr <= mem[A[addr_index + 1 : 2]];
	end
end

endmodule
