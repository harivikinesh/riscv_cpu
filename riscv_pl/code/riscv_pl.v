
// riscv_pl.v - Pipelined RISC-V CPU Processor

module riscv_pl (
    input         clk, reset,
    output [31:0] PC,
    input  [31:0] Instr,
    output        MemWrite,
    output [31:0] Mem_WrAddr, Mem_WrData,
    input  [31:0] ReadData,
    output [31:0] Result
);

wire         ALUSrc, RegWrite, Jump, Jalr, Zero, ALUR31, Branch;
wire  [1:0]  ResultSrc, ImmSrc;
wire  [3:0]  ALUControl;
wire [31:0]  InstrD;

controller  c   (InstrD[6:0], InstrD[14:12], InstrD[30], Zero, ALUR31,
                ResultSrc, MemWrite, ALUSrc, RegWrite, Jump, Jalr,
                ImmSrc, ALUControl, Branch);

datapath    dp  (clk, reset, ResultSrc,
                ALUSrc, RegWrite, ImmSrc, ALUControl, Jalr,
                Zero, ALUR31, PC, Instr, Mem_WrAddr, Mem_WrData, ReadData, Result, InstrD, MemWrite, Jump, Branch);

endmodule
