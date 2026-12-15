module hazard_unit (
	output logic [1:0]	Forward_A,
	output logic [1:0]	Forward_B,
	output logic 		Stall_F,
	output logic		Stall_D,
	output logic		Flush_D,
	output logic		Flush_E,

	input logic [4:0] 	A1_D,
	input logic [4:0]	A1_E,
	input logic [4:0]	A2_D,
	input logic [4:0]	A2_E,
	input logic [4:0]	A3_E,
	input logic [4:0]	A3_M,
	input logic [4:0]	A3_W,
	input logic		WE3_M,
	input logic		WE3_W,
	input logic		Rd_Src_E0,
	input logic		PC_Src_E,
	input logic		Jump_D	
);

// Forward_A
always_comb begin
	if (WE3_M && (A3_M == A1_E) && (A1_E != 5'd0)) begin
		Forward_A = 2'b01;
	end else if (WE3_W && (A3_W == A1_E) && (A1_E != 5'd0)) begin
		Forward_A = 2'b10;
	end else begin
		Forward_A = 2'b00;
	end
end

// Forward_B
always_comb begin
	if (WE3_M && (A3_M == A2_E) && (A2_E != 5'd0)) begin
		Forward_B = 2'b01;
	end else if (WE3_W && (A3_W == A2_E) && (A2_E != 5'd0)) begin
		Forward_B = 2'b10;
	end else begin
		Forward_B = 2'b00;
	end
end

// Stall_F, Stall_D, Flush_D, Flush_E
logic Stall_lw;
always_comb begin
	Stall_lw = Rd_Src_E0 && ((A1_D == A3_E) || (A2_D == A3_E));
	Stall_F = Stall_lw;
	Stall_D = Stall_lw;
	Flush_D = PC_Src_E | Jump_D;
	Flush_E	= Stall_lw | PC_Src_E;
end

endmodule
