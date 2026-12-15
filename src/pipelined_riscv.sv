module pipelined_riscv (
	input logic	clk,
	input logic	rst_n,

	output logic [5:0] dummy_output // pnr
);

logic [31:0] 	PC_Out_F, PC_Out_D, PC_Out_E, 
		PC_In, PC_Plus_Imm, PC_Plus_4_F, 
		PC_Plus_4_D, PC_Plus_4_E, PC_Plus_4_M, PC_Plus_4_W,
		Instr_D, 
		WD3_W, 
		RD1_D, RD1_E, RD2_D, RD2_E, RD2_M,
		Ex_Out_D, Ex_Out_E, 
		A, B, ALU_Result_E, ALU_Result_M, ALU_Result_W, 
		Ram_Output_W,
		Mux_B;

logic 		WE3_D, WE3_E, WE3_M, WE3_W,  
		ALU_Control_D, ALU_Control_E, 
		zero, 
		ALU_Src_D, ALU_Src_E, 
		WE_D, WE_E, WE_M, 
		Branch_D, Branch_E, 
		Jump_D, Jump_E, 
		PC_Src_E,
		Stall_F, Stall_D, Flush_E, Flush_D;

logic [1:0] 	ALU_Op, 
		Rd_Src_D, Rd_Src_E, Rd_Src_M, Rd_Src_W,
		Forward_A, Forward_B;

logic [2:0] 	Imm_Src;

logic [4:0]	A1_E, A2_E, A3_E, A3_M, A3_W;

// dummy assign
assign dummy_output = {^PC_Out_F, ^Instr_D, ^ALU_Result_W, ^RD1_D, ^RD2_D, ^Ram_Output_W};

// =================== Program Counter (PC) ================ //
assign PC_Plus_Imm = PC_Out_E + Ex_Out_E;
assign PC_Plus_4_F = PC_Out_F + 32'd4;
assign PC_In = (PC_Src_E) ? PC_Plus_Imm : PC_Plus_4_F;
program_counter #() PC (
	.clk	(clk),
	.rst_n	(rst_n),
	.en	(!Stall_F),
	.PC_In  (PC_In),
	.PC_Out	(PC_Out_F)	
);

// =================== Instruction Memory (ROM)  ================ //
instruction_memory #() ROM (
	.clk	(clk),
	.rst_n	(rst_n),
	.clr	(Flush_D),
	.en	(!Stall_D),
	.A	(PC_Out_F),
	.Instr	(Instr_D) // Rom already has register in its module
);

// =================== Pipelined Register 1 ================ //
always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		PC_Out_D 	<= 32'd0;
		PC_Plus_4_D 	<= 32'd0;
	end else if (Flush_D) begin
		PC_Out_D	<= 32'd0;
		PC_Plus_4_D	<= 32'd0;
	end else if (!Stall_D) begin
		PC_Out_D	<= PC_Out_F;
		PC_Plus_4_D	<= PC_Plus_4_F;
	end
end
// Rom already has register in its module

// =================== Register File ================ //
assign WD3_W = 	(Rd_Src_W == 2'b00) ? ALU_Result_W : 
		(Rd_Src_W == 2'b01) ? Ram_Output_W : PC_Plus_4_W;
register_file register(
	.clk	(clk),
	.rst_n	(rst_n),
	.A1	(Instr_D[19:15]),
	.A2	(Instr_D[24:20]),
	.A3	(A3_W),
	.WD3	(WD3_W),
	.WE3	(WE3_W),
	.RD1	(RD1_D),
	.RD2	(RD2_D)
);

// =================== Main Decoder ================ //
assign PC_Src_E = (zero & Branch_E) | Jump_E;
main_decoder main_decoder (
	.Op	(Instr_D[6:0]),
	.Jump	(Jump_D),
	.Branch	(Branch_D),
	.Imm_Src(Imm_Src),
	.ALU_Src(ALU_Src_D),
	.Rd_Src	(Rd_Src_D),
	.WE3	(WE3_D),
	.WE	(WE_D),
	.ALU_Op	(ALU_Op)
);

// =================== ALU Decoder ================ //
alu_decoder alu_decoder (
	.ALU_Op		(ALU_Op),
	.funct3		(Instr_D[14:12]),
	.funct7		(Instr_D[31:25]),
	.ALU_Control	(ALU_Control_D)
);

// =================== Pipelined Register 2 ================ //
always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		Jump_E 		<= 1'b0;
		Branch_E	<= 1'b0;
		ALU_Src_E	<= 2'b00;
		Rd_Src_E	<= 2'b00;
		WE3_E		<= 1'b0;
		WE_E		<= 1'b0;
		ALU_Control_E	<= 1'b0;
		RD1_E		<= 32'd0;
		RD2_E		<= 32'd0;
		A1_E		<= 5'b00000;
		A2_E		<= 5'b00000;
	       	A3_E		<= 5'b00000;
		PC_Out_E	<= 32'd0;
		Ex_Out_E	<= 32'd0;
		PC_Plus_4_E	<= 32'd0;
	end else if (Flush_E) begin
		Jump_E 		<= 1'b0;
		Branch_E	<= 1'b0;
		ALU_Src_E	<= 2'b00;
		Rd_Src_E	<= 2'b00;
		WE3_E		<= 1'b0;
		WE_E		<= 1'b0;
		ALU_Control_E	<= 1'b0;
		RD1_E		<= 32'd0;
		RD2_E		<= 32'd0;
		A1_E		<= 5'b00000;
		A2_E		<= 5'b00000;
	       	A3_E		<= 5'b00000;
		PC_Out_E	<= 32'd0;
		Ex_Out_E	<= 32'd0;
		PC_Plus_4_E	<= 32'd0;
	end else begin
		Jump_E 		<= Jump_D;
		Branch_E	<= Branch_D;
		ALU_Src_E	<= ALU_Src_D;
		Rd_Src_E	<= Rd_Src_D;
		WE3_E		<= WE3_D;
		WE_E		<= WE_D;
		ALU_Control_E	<= ALU_Control_D;
		RD1_E		<= RD1_D;
		RD2_E		<= RD2_D;
		A1_E		<= Instr_D[19:15];
		A2_E		<= Instr_D[24:20];
		A3_E		<= Instr_D[11:7];
		PC_Out_E	<= PC_Out_D;
		Ex_Out_E	<= Ex_Out_D;
		PC_Plus_4_E	<= PC_Plus_4_D;
	end
end

// =================== Immediate Extend ================ //
extend imm_ext (
	.Ex_In	(Instr_D),
	.Imm_Src(Imm_Src),
	.Ex_Out	(Ex_Out_D)
);

// =================== ALU ================ //
assign A = 	(Forward_A == 2'b00) ? RD1_E :
		(Forward_A == 2'b01) ? ALU_Result_M : WD3_W;

assign Mux_B = 	(Forward_B == 2'b00) ? RD2_E :
		(Forward_B == 2'b01) ? ALU_Result_M : WD3_W;

assign B = (ALU_Src_E) ? Ex_Out_E : Mux_B;
alu ALU (
	.A		(A),
	.B		(B),
	.ALU_Control	(ALU_Control_E),
	.ALU_Result	(ALU_Result_E),
	.zero		(zero)
);

// =================== Pipelined Register 3 ================ //
always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		Rd_Src_M	<= 2'b00;
		WE3_M		<= 1'b0;
		WE_M		<= 1'b0;
		ALU_Result_M	<= 32'd0;
		RD2_M		<= 32'd0;
		A3_M		<= 5'b00000;
		PC_Plus_4_M	<= 32'd0;
	end else begin
		Rd_Src_M	<= Rd_Src_E;
		WE3_M		<= WE3_E;
		WE_M		<= WE_E;
		ALU_Result_M	<= ALU_Result_E;
		RD2_M		<= Mux_B;
		A3_M		<= A3_E;
		PC_Plus_4_M	<= PC_Plus_4_E;
	end
end

// =================== Data Memory (RAM) ================ //
data_memory #() RAM (
	.clk	(clk),
	.rst_n	(rst_n),
	.A	(ALU_Result_M),
	.WD	(RD2_M),
	.WE	(WE_M),
	.RD	(Ram_Output_W)
);

// =================== Pipelined Register 4 ================ //
always_ff @(posedge clk or negedge rst_n) begin
	if (!rst_n) begin
		Rd_Src_W	<= 2'b00;
		WE3_W		<= 1'b0;
		ALU_Result_W	<= 32'd0;
		A3_W		<= 5'b00000;
		PC_Plus_4_W	<= 32'd0;
	end else begin
		Rd_Src_W	<= Rd_Src_M;
		WE3_W		<= WE3_M;
		ALU_Result_W	<= ALU_Result_M;
		A3_W		<= A3_M;
		PC_Plus_4_W	<= PC_Plus_4_M;
	end
end

// =================== Hazard Unit ================ //
hazard_unit hazard(
	.Forward_A(Forward_A),
	.Forward_B(Forward_B),
	.Stall_F(Stall_F),
	.Stall_D(Stall_D),
	.Flush_D(Flush_D),
	.Flush_E(Flush_E),
	.A1_D(Instr_D[19:15]),
	.A1_E(A1_E),
	.A2_D(Instr_D[24:20]),
	.A2_E(A2_E),
	.A3_E(A3_E),
	.A3_M(A3_M),
	.A3_W(A3_W),
	.WE3_M(WE3_M),
	.WE3_W(WE3_W),
	.Rd_Src_E0(Rd_Src_E[0]),
	.PC_Src_E(PC_Src_E),
	.Jump_D(Jump_D)	
);

endmodule
