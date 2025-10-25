
`include "instr_mem.v"
`include "data_mem.v"
`include "riscv_sc.v"
`include "components/adder.v"
`include "components/alu_decoder.v"
`include "components/alu.v"
`include "components/controller.v"
`include "components/datapath.v"
`include "components/imm_extend.v"
`include "components/main_decoder.v"
`include "components/mux2.v"
`include "components/mux3.v"
`include "components/mux4.v"
`include "components/reg_file.v"
`include "components/reset_ff.v"

// riscv_cpu.v - Top Module to test riscv_cpu
module riscv_cpu (
    input         clk, reset,
    input         Ext_MemWrite,
    input  [31:0] Ext_WriteData, Ext_DataAdr,
    output        MemWrite,
    output [31:0] WriteData, DataAdr, ReadData,
    output [31:0] PC, Result
);

wire [31:0] Instr;
wire [31:0] DataAdr_rv32, WriteData_rv32;
wire        MemWrite_rv32;

// instantiate processor and memories
riscv_sc rvsc    (clk, reset, PC, Instr,
                    MemWrite_rv32, DataAdr_rv32,
                    WriteData_rv32, ReadData, Result);
instr_mem instrmem (PC, Instr);
data_mem  datamem  (clk, MemWrite, Instr[14:12], DataAdr, WriteData, ReadData);

assign MemWrite  = (Ext_MemWrite && reset) ? 1 : MemWrite_rv32;
assign WriteData = (Ext_MemWrite && reset) ? Ext_WriteData : WriteData_rv32;
assign DataAdr   = reset ? Ext_DataAdr : DataAdr_rv32;

endmodule

