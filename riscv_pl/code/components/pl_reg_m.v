
// pipeline registers memory stage

module pl_reg_m (
    input clk, en, clr,

    input   [1:0] ResultSrcE,
    input         MemWriteE, RegWriteE,
    input  [31:0] ALUResult, WriteDataE,
    input   [4:0] RdE,
    input  [31:0] PCPlus4E, lAuiPCE,

    output reg  [1:0] ResultSrcM,
    output reg        MemWriteM, RegWriteM,
    output reg [31:0] ALUResultM, WriteDataM,
    output reg  [4:0] RdM,
    output reg [31:0] PCPlus4M, lAuiPCM
);

initial begin
    RegWriteM = 0;
    ResultSrcM = 0;
    MemWriteM = 0;
    ALUResultM = 0;
    WriteDataM = 0;
    RdM = 0;
    PCPlus4M = 0;
    lAuiPCM = 0;
end

always @(posedge clk) begin
    if (clr) begin
        RegWriteM = 0;
        ResultSrcM = 0;
        MemWriteM = 0;
        ALUResultM = 0;
        WriteDataM = 0;
        RdM = 0;
        PCPlus4M = 0;
        lAuiPCM = 0;
    end else begin
        RegWriteM = RegWriteE;
        ResultSrcM = ResultSrcE;
        MemWriteM = MemWriteE;
        ALUResultM = ALUResult;
        WriteDataM = WriteDataE;
        RdM = RdE;
        PCPlus4M = PCPlus4E;
        lAuiPCM = lAuiPCE;
    end
end

endmodule
