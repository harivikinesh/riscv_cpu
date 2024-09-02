
// datapath.v
module datapath (
    input         clk, reset,
    input [1:0]   ResultSrcD,
    input         ALUSrcD,
    input         RegWriteD,
    input [1:0]   ImmSrcD,
    input [3:0]   ALUControlD,
    input         JalrD,
    output        Zero, ALUR31,
    output [31:0] PCF,
    input  [31:0] Instr,
    output [31:0] Mem_WrAddr, Mem_WrData,
    input  [31:0] ReadData,
    output [31:0] ResultW,
    input         MemWriteD, JumpD, BranchD
);

wire [31:0] PCNext, PCJalr, PCTargetE, AuiPC;
wire [31:0] SrcA, SrcB, WriteData, ALUResult;

wire [31:0] InstrD;

wire        ALUSrcE, JumpE, JalrE, BranchE;
wire  [3:0] ALUControlE;
wire [31:0] RD1E, RD2E;
wire  [4:0] Rs1E, Rs2E;

wire [31:0] ALUSrcA, ALUSrcB;
wire StallF, StallD, FlushD, FlushE;
wire  [1:0] ForwardAE, ForwardBE;
// reg  [1:0] ForwardAE=0, ForwardBE=0;

wire        RegWriteE, RegWriteM, RegWriteW;
wire  [1:0] ResultSrcE, ResultSrcM, ResultSrcW;
wire        MemWriteE, MemWriteM;

wire [31:0] ALUResultM, ALUResultW;

wire [31:0] PCD, PCE;
wire [31:0] WriteDataM;

wire  [4:0] RdE, RdM, RdW;
wire [31:0] ImmExtD, ImmExtE;
wire [31:0] lAuiPCD, lAuiPCE, lAuiPCM, lAuiPCW;
wire [31:0] PCPlus4F, PCPlus4D, PCPlus4E, PCPlus4M, PCPlus4W;

wire [31:0] ReadDataW;

wire PCSrcE = (BranchE | JumpE);

// next PC logic
mux2 #(32)     pcmux (PCPlus4F, PCTargetE, PCSrcE, PCNext);
mux2 #(32)     jalrmux (PCNext, ALUResultW, JalrE, PCJalr);

reset_ff #(32) pcreg (clk, reset, StallF, PCJalr, PCF);
adder          pcadd4 (PCF, 32'd4, PCPlus4F);

// Decode Pipeline register
pl_reg_d pld (clk, StallD, FlushD, Instr, PCF, PCPlus4F,
              InstrD, PCD, PCPlus4D);

// register file logic
reg_file       rf (clk, RegWriteW, InstrD[19:15], InstrD[24:20], RdW, ResultW, SrcA, WriteData);
imm_extend     ext (InstrD[31:7], ImmSrcD, ImmExtD);

adder #(32)    auipcadder ({InstrD[31:12], 12'b0}, PCD, AuiPC);
mux2 #(32)     lauipcmux (AuiPC, {InstrD[31:12], 12'b0}, InstrD[5], lAuiPCD);

// Execute Pipeline register
pl_reg_e ple (
    clk, reset, FlushE, ResultSrcD, MemWriteD, ALUSrcD, RegWriteD, JumpD, JalrD, ALUControlD, BranchD, SrcA, WriteData, PCD, InstrD[19:15], InstrD[24:20], InstrD[11:7], ImmExtD, PCPlus4D, lAuiPCD,
    ResultSrcE, MemWriteE, ALUSrcE, RegWriteE, JumpE, JalrE, ALUControlE, BranchE, RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E, lAuiPCE
);

// ALU logic
mux3 #(32)     srcamux (RD1E, ResultW, ALUResultM, ForwardAE, ALUSrcA);
mux3 #(32)     rd2mux  (RD2E, ResultW, ALUResultM, ForwardBE, ALUSrcB);
adder          pcaddbranch (PCE, ImmExtE, PCTargetE);

mux2 #(32)     srcbmux (ALUSrcB, ImmExtE, ALUSrcE, SrcB);
alu            alu (ALUSrcA, SrcB, ALUControlE, ALUResult, Zero);


pl_reg_m plm (
    clk, reset, reset, ResultSrcE, MemWriteE, RegWriteE, ALUResult, ALUSrcB, RdE, PCPlus4E, lAuiPCE,
    ResultSrcM, MemWriteM, RegWriteM, ALUResultM, WriteDataM, RdM, PCPlus4M, lAuiPCM
);


pl_reg_w plw (
    clk, reset, reset, ResultSrcM, RegWriteM, ALUResultM, ReadData, RdM, PCPlus4M, lAuiPCM,
    ResultSrcW, RegWriteW, ALUResultW, ReadDataW, RdW, PCPlus4W, lAuiPCW
);

// ResultW Source
mux4 #(32) resultmux (ALUResultW, ReadDataW, PCPlus4W, lAuiPCW, ResultSrcW, ResultW);

hazard_unit hz (
    InstrD[19:15], InstrD[24:20], Rs1E, Rs2E, RdE, RdM, RdW, ResultSrcE[0], RegWriteM, RegWriteW, PCSrcE,
    StallF, StallD, FlushD, FlushE, ForwardAE, ForwardBE
);

assign ALUR31 = ALUResult[31];
assign Mem_WrData = WriteDataM;
assign Mem_WrAddr = ALUResultM;

endmodule
