
// datapath.v
module datapath (
    input         clk, reset,
    input [1:0]   ResultSrc,
    input         PCSrc, ALUSrc,
    input         RegWrite,
    input [1:0]   ImmSrc,
    input [3:0]   ALUControl,
    input         Jalr,
    input [2:0]   funct3,       // For memory masking
    output        Zero, ALUR31,
    output [31:0] PC,
    input  [31:0] Instr,
    output [31:0] Mem_WrAddr, Mem_WrData,
    input  [31:0] ReadData_raw,  // Raw word from memory
    output [31:0] Result
);

wire [31:0] PCNext, PCJalr, PCPlus4, PCTarget, AuiPC, lAuiPC;
wire [31:0] ImmExt, SrcA, SrcB, WriteData, ALUResult;
wire [31:0] ReadData_masked;
wire [ 2:0] unused;

// next PC logic
mux2 #(32)     pcmux(PCPlus4, PCTarget, PCSrc, PCNext);
mux2 #(32)     jalrmux (PCNext, ALUResult, Jalr, PCJalr);

reset_ff #(32) pcreg(clk, reset, PCJalr, PC);
bk_adder       pcadd4(PC, 32'd4, 1'b0, PCPlus4, unused[0]);
bk_adder       pcaddbranch(PC, ImmExt, 1'b0, PCTarget, unused[1]);

// register file logic
reg_file       rf (clk, RegWrite, Instr[19:15], Instr[24:20], Instr[11:7], Result, SrcA, WriteData);
imm_extend     ext (Instr[31:7], ImmSrc, ImmExt);

// ALU logic
mux2 #(32)     srcbmux(WriteData, ImmExt, ALUSrc, SrcB);
alu            alu (SrcA, SrcB, ALUControl, ALUResult, Zero);
bk_adder #(32) auipcadder ({Instr[31:12], 12'b0}, PC, 1'b0, AuiPC, unused[2]);
mux2 #(32)     lauipcmux (AuiPC, {Instr[31:12], 12'b0}, Instr[5], lAuiPC);

// Memory masker for load operations only
mem_masker masker (funct3, ALUResult[1:0], ReadData_raw, ReadData_masked);

// Result Source - use masked read data
mux4 #(32)     resultmux(ALUResult, ReadData_masked, PCPlus4, lAuiPC, ResultSrc, Result);

assign ALUR31 = ALUResult[31];
assign Mem_WrData = WriteData;  // Direct write data (masking done in data_mem)
assign Mem_WrAddr = ALUResult;

endmodule
