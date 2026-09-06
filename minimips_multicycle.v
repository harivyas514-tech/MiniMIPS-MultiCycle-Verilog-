// =============================================================================
// Module: MiniMIPS_MultiCycle (Top Level)
// Project: MiniMIPS MultiCycle Datapath
// Description: Complete MiniMIPS processor using a multicycle datapath
//
// Supported Instructions:
//   R-Type : ADD, ADDU, SUB, AND, OR, XOR, NOR, SLT, SLTU, SLL, SRL, SRA, JR, JALR
//   I-Type : ADDI, ADDIU, ANDI, ORI, XORI, SLTI, LUI, LW, SW, LB, SB, BEQ, BNE
//   J-Type : J, JAL
//
// MultiCycle CPI (Cycles Per Instruction):
//   R-type instructions : 4 cycles
//   LW                  : 5 cycles
//   SW                  : 4 cycles
//   Branch (BEQ/BNE)    : 3 cycles
//   Jump (J/JAL)        : 3 cycles
//   I-type ALU          : 4 cycles
// =============================================================================

// =============================================================================
// Module: MiniMIPS_MultiCycle (Top Level)
// Project: MiniMIPS MultiCycle Datapath
// Description: Complete MiniMIPS processor using a multicycle datapath
//
// Supported Instructions:
//   R-Type : ADD, ADDU, SUB, AND, OR, XOR, NOR, SLT, SLTU, SLL, SRL, SRA, JR, JALR
//   I-Type : ADDI, ADDIU, ANDI, ORI, XORI, SLTI, LUI, LW, SW, LB, SB, BEQ, BNE
//   J-Type : J, JAL
//
// MultiCycle CPI (Cycles Per Instruction):
//   R-type instructions : 4 cycles
//   LW                  : 5 cycles
//   SW                  : 4 cycles
//   Branch (BEQ/BNE)    : 3 cycles
//   Jump (J/JAL)        : 3 cycles
//   I-type ALU          : 4 cycles
// =============================================================================

`timescale 1ns/1ps

module minimips_multicycle (
    input  wire        clk,
    input  wire        reset,
    // Debug / Monitoring ports
    output wire [31:0] PC_out,
    output wire [31:0] IR_out,
    output wire [31:0] ALUResult_out,
    output wire [31:0] RegA_out,
    output wire [31:0] RegB_out,
    output wire [3:0]  State_out
);

    // =========================================================================
    // Internal Wires and Registers
    // =========================================================================

    // Program Counter
    reg  [31:0] PC;
    wire [31:0] PC_next;

    // Pipeline/Stage Registers
    reg  [31:0] IR;          // Instruction Register
    reg  [31:0] MDR;         // Memory Data Register
    reg  [31:0] ALUOut;      // ALU Output Register
    reg  [31:0] RegA;        // Register A latch
    reg  [31:0] RegB;        // Register B latch

    // ALU signals
    wire [31:0] ALU_A;
    wire [31:0] ALU_B;
    wire [31:0] ALU_Result;
    wire        ALU_Zero;
    wire        ALU_Overflow;
    wire        ALU_Negative;
    wire        ALU_Carry;

    // Memory
    wire [31:0] MemDataOut;
    wire [31:0] MemAddress;
    wire [31:0] InstrOut;

    // Register File
    wire [31:0] RF_ReadData1;
    wire [31:0] RF_ReadData2;
    wire [31:0] RF_WriteData;
    wire [4:0]  RF_WriteReg;

    // Control signals
    wire        PCWrite;
    wire        PCWriteCond;
    wire        IorD;
    wire        MemRead;
    wire        MemWrite_ctrl;
    wire        MemToReg;
    wire [1:0]  IRWrite;
    wire [1:0]  PCSource;
    wire [3:0]  ALUControl;
    wire [1:0]  ALUSrcA;
    wire [1:0]  ALUSrcB;
    wire        RegWrite;
    wire        RegDst;
    wire [1:0]  MemWidth;
    wire        BranchNE;
	 wire        LinkWrite;    // <-- ADD
    wire        RegDst31;     // <-- ADD
    wire [3:0]  State;

    // =========================================================================
    // Sign Extension and Immediate Handling
    // =========================================================================
    wire [31:0] SignExt_Imm  = {{16{IR[15]}}, IR[15:0]};
    wire [31:0] ZeroExt_Imm  = {16'h0,        IR[15:0]};
    wire [31:0] ShiftedImm   = {SignExt_Imm[29:0], 2'b00};   // Shifted branch offset
    wire [27:0] JumpShifted  = {IR[25:0], 2'b00};             // Jump target shifted
    wire [31:0] JumpTarget   = {PC[31:28], JumpShifted};      // Full jump target
    wire [4:0]  Shamt        = IR[10:6];                       // Shift amount

    // =========================================================================
    // Control Unit Instantiation
    // =========================================================================
    ControlUnit ctrl_unit (
        .clk        (clk),
        .reset      (reset),
        .Opcode     (IR[31:26]),
        .Funct      (IR[5:0]),
        .Zero       (ALU_Zero),
        .PCWrite    (PCWrite),
        .PCWriteCond(PCWriteCond),
        .IorD       (IorD),
        .MemRead    (MemRead),
        .MemWrite   (MemWrite_ctrl),
        .MemToReg   (MemToReg),
        .IRWrite    (IRWrite),
        .PCSource   (PCSource),
        .ALUControl (ALUControl),
        .ALUSrcA    (ALUSrcA),
        .ALUSrcB    (ALUSrcB),
        .RegWrite   (RegWrite),
        .RegDst     (RegDst),
        .MemWidth   (MemWidth),
        .BranchNE   (BranchNE),
		  .LinkWrite  (LinkWrite),   
        .RegDst31   (RegDst31),    
        .state_out  (State)
    );

    // =========================================================================
    // Instruction Memory (shared with Data via IorD mux)
    // =========================================================================
    assign MemAddress = IorD ? ALUOut : PC;

    InstructionMemory imem (
        .Address    (MemAddress),
        .Instruction(InstrOut)
    );

    // IR latch - write on IRWrite
    always @(posedge clk or posedge reset) begin
        if (reset)
            IR <= 32'h0;
        else if (IRWrite[0])
            IR <= InstrOut;
    end

    // =========================================================================
    // Data Memory
    // =========================================================================
    DataMemory dmem (
        .clk       (clk),
        .MemWrite  (MemWrite_ctrl),
        .MemRead   (MemRead & IorD),  // Only data memory read when IorD=1
        .Address   (ALUOut),
        .WriteData (RegB),
        .MemWidth  (MemWidth),
        .ReadData  (MemDataOut)
    );

    // MDR latch
    always @(posedge clk or posedge reset) begin
        if (reset)
            MDR <= 32'h0;
        else
            MDR <= MemDataOut;
    end

    // =========================================================================
    // Register File Instantiation
    // =========================================================================
   
    assign RF_WriteReg  = RegDst31 ? 5'd31 :
                           RegDst   ? IR[15:11] : IR[20:16];

    assign RF_WriteData = LinkWrite ? PC :
                           MemToReg ? MDR : ALUOut;
    RegisterFile reg_file (
        .clk      (clk),
        .reset    (reset),
        .RegWrite (RegWrite),
        .ReadReg1 (IR[25:21]),   // rs
        .ReadReg2 (IR[20:16]),   // rt
        .WriteReg (RF_WriteReg),
        .WriteData(RF_WriteData),
        .ReadData1(RF_ReadData1),
        .ReadData2(RF_ReadData2)
    );
    // Register latches
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            RegA <= 32'h0;
            RegB <= 32'h0;
        end else begin
            RegA <= RF_ReadData1;
            RegB <= RF_ReadData2;
        end
    end

    // =========================================================================
    // ALU Input Muxes
    // =========================================================================
    assign ALU_A = (ALUSrcA == 2'b00) ? PC    :
                   (ALUSrcA == 2'b01) ? RegA  :
                   (ALUSrcA == 2'b10) ? {27'h0, Shamt} :
                                        RegA;

    // Dynamic Immediate Extension (Zero-extend for logical ANDI/ORI/XORI, Sign-extend for arithmetic)
    wire [31:0] ExtImm = (IR[31:26] == 6'h0C || IR[31:26] == 6'h0D || IR[31:26] == 6'h0E) ? ZeroExt_Imm : SignExt_Imm;

    assign ALU_B = (ALUSrcB == 2'b00) ? RegB       :
                   (ALUSrcB == 2'b01) ? 32'd4       :
                   (ALUSrcB == 2'b10) ? ExtImm      :
                   (ALUSrcB == 2'b11) ? ShiftedImm  :
                                        RegB;

    // =========================================================================
    // ALU Instantiation
    // =========================================================================
    ALU alu (
        .A         (ALU_A),
        .B         (ALU_B),
        .ALUControl(ALUControl),
        .ALUResult (ALU_Result),
        .Zero      (ALU_Zero),
        .Overflow  (ALU_Overflow),
        .Negative  (ALU_Negative),
        .Carry     (ALU_Carry)
    );

    // ALUOut latch
    always @(posedge clk or posedge reset) begin
        if (reset)
            ALUOut <= 32'h0;
        else
            ALUOut <= ALU_Result;
    end

    // =========================================================================
    // Program Counter Logic
    // =========================================================================
    wire PCEnable = PCWrite | (PCWriteCond & (BranchNE ? ~ALU_Zero : ALU_Zero));

    assign PC_next = (PCSource == 2'b00) ? ALU_Result :   // ALU direct (PC+4)
                     (PCSource == 2'b01) ? ALUOut      :   // Branch target
                     (PCSource == 2'b10) ? JumpTarget  :   // Jump target
                                           RegA;            // JR: register

    always @(posedge clk or posedge reset) begin
        if (reset)
            PC <= 32'h0000_0000;
        else if (PCEnable)
            PC <= PC_next;
    end

    // =========================================================================
    // Debug / Monitor Output Assignments
    // =========================================================================
    assign PC_out        = PC;
    assign IR_out        = IR;
    assign ALUResult_out = ALUOut;
    assign RegA_out      = RegA;
    assign RegB_out      = RegB;
    assign State_out     = State;

endmodule
