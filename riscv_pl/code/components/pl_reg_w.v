
// pipeline registers writeback stage

module pl_reg_w (
    input clk, en, clr,

    input       [1:0] ResultSrcM,
    input             RegWriteM,
    input      [31:0] ALUResultM, ReadData,
    input       [4:0] RdM,
    input      [31:0] PCPlus4M, lAuiPCM, PCM, WriteDataM,

    output reg  [1:0] ResultSrcW,
    output reg        RegWriteW,
    output reg [31:0] ALUResultW, ReadDataW,
    output reg  [4:0] RdW,
    output reg [31:0] PCPlus4W, lAuiPCW, PCW, WriteDataW
);

initial begin
    RegWriteW = 0; ResultSrcW = 0;
    ALUResultW = 0; ReadDataW = 0;
    RdW = 0; PCPlus4W = 0; PCW = 0;
    WriteDataW = 0;
end

always @(posedge clk) begin
    if (clr) begin
        RegWriteW = 0; ResultSrcW = 0;
        ALUResultW = 0; ReadDataW = 0;
        RdW = 0; PCPlus4W = 0; PCW = 0;
        WriteDataW = 0;
    end else begin
        RegWriteW = RegWriteM;
        ResultSrcW = ResultSrcM;
        ALUResultW = ALUResultM;
        ReadDataW = ReadData;
        RdW = RdM;
        PCPlus4W = PCPlus4M;
        lAuiPCW = lAuiPCM;
        PCW = PCM;
        WriteDataW = WriteDataM;
    end
end

endmodule
