// =============================================================================
// Module: ControlUnit
// Project: MiniMIPS MultiCycle Datapath
// Description: Finite State Machine (FSM) controller for MiniMIPS multicycle
//
// MultiCycle States:
//   S0  - IF:  Instruction Fetch
//   S1  - ID:  Instruction Decode / Register Read
//   S2  - EX_MEM_ADDR: Memory Address Computation (LW/SW)
//   S3  - EX_LW: LW Memory Read
//   S4  - WB_LW: LW Write-Back
//   S5  - EX_SW: SW Memory Write
//   S6  - EX_R:  R-type Execution
//   S7  - WB_R:  R-type Write-Back
//   S8  - EX_BEQ: BEQ Branch Execution
//   S9  - EX_ADDI: ADDI Execution
//   S10 - WB_ADDI: ADDI Write-Back
//   S11 - EX_J: Jump Execution
//   S12 - EX_JAL: Jump-and-Link
//   S13 - EX_BNE: BNE Branch Execution
//   S14 - EX_ORI:  ORI Execution
//   S15 - WB_ORI:  ORI Write-Back
// =============================================================================

module ControlUnit (
    input  wire       clk,
    input  wire       reset,
    input  wire [5:0] Opcode,       // Instruction[31:26]
    input  wire [5:0] Funct,        // Instruction[5:0]
    input  wire       Zero,         // ALU Zero flag
    // Datapath control signals
    output reg        PCWrite,      // Enable PC write
    output reg        PCWriteCond,  // Conditional PC write (branch)
    output reg        IorD,         // 0=PC (instr), 1=ALU result (data)
    output reg        MemRead,      // Memory read enable
    output reg        MemWrite,     // Memory write enable
    output reg        MemToReg,     // 0=ALU result, 1=memory data
    output reg  [1:0] IRWrite,      // IR write enable
    output reg  [1:0] PCSource,     // 00=ALU, 01=ALUOut, 10=Jump, 11=Register
    output reg  [3:0] ALUControl,   // ALU operation
    output reg  [1:0] ALUSrcA,      // 00=PC, 01=RegA, 10=Shamt
    output reg  [1:0] ALUSrcB,      // 00=RegB, 01=4, 10=SignExt, 11=ShiftedImm
    output reg        RegWrite,     // Register file write enable
    output reg        RegDst,       // 0=rt, 1=rd (R-type)
    output reg  [1:0] MemWidth,     // Memory access width
    output reg        BranchNE,     // Branch if Not Equal
	 output reg         LinkWrite,    // <-- ADD: selects PC as write-back data (JAL/JALR)
    output reg         RegDst31,   
    output reg  [3:0] state_out     // Current state (for debug/monitor)
);

    // Opcodes
    parameter OP_RTYPE = 6'h00;
    parameter OP_ADDI  = 6'h08;
    parameter OP_ADDIU = 6'h09;
    parameter OP_ANDI  = 6'h0C;
    parameter OP_ORI   = 6'h0D;
    parameter OP_XORI  = 6'h0E;
    parameter OP_LUI   = 6'h0F;
    parameter OP_LW    = 6'h23;
    parameter OP_SW    = 6'h2B;
    parameter OP_LB    = 6'h20;
    parameter OP_SB    = 6'h28;
    parameter OP_BEQ   = 6'h04;
    parameter OP_BNE   = 6'h05;
    parameter OP_J     = 6'h02;
    parameter OP_JAL   = 6'h03;
    parameter OP_SLTI  = 6'h0A;

    // Function codes (R-type)
    parameter FUNCT_ADD  = 6'h20;
    parameter FUNCT_ADDU = 6'h21;
    parameter FUNCT_SUB  = 6'h22;
    parameter FUNCT_AND  = 6'h24;
    parameter FUNCT_OR   = 6'h25;
    parameter FUNCT_XOR  = 6'h26;
    parameter FUNCT_NOR  = 6'h27;
    parameter FUNCT_SLT  = 6'h2A;
    parameter FUNCT_SLTU = 6'h2B;
    parameter FUNCT_SLL  = 6'h00;
    parameter FUNCT_SRL  = 6'h02;
    parameter FUNCT_SRA  = 6'h03;
    parameter FUNCT_JR   = 6'h08;
    parameter FUNCT_JALR = 6'h09;

    // ALU control codes
    parameter ALU_ADD  = 4'b0000;
    parameter ALU_SUB  = 4'b0001;
    parameter ALU_AND  = 4'b0010;
    parameter ALU_OR   = 4'b0011;
    parameter ALU_XOR  = 4'b0100;
    parameter ALU_NOR  = 4'b0101;
    parameter ALU_SLT  = 4'b0110;
    parameter ALU_SLTU = 4'b0111;
    parameter ALU_SLL  = 4'b1000;
    parameter ALU_SRL  = 4'b1001;
    parameter ALU_SRA  = 4'b1010;
    parameter ALU_LUI  = 4'b1011;

    // FSM States
    parameter S0_IF          = 4'd0;
    parameter S1_ID          = 4'd1;
    parameter S2_EX_MEM_ADDR = 4'd2;
    parameter S3_EX_LW       = 4'd3;
    parameter S4_WB_LW       = 4'd4;
    parameter S5_EX_SW       = 4'd5;
    parameter S6_EX_R        = 4'd6;
    parameter S7_WB_R        = 4'd7;
    parameter S8_EX_BEQ      = 4'd8;
    parameter S9_EX_IMM      = 4'd9;
    parameter S10_WB_IMM     = 4'd10;
    parameter S11_EX_J       = 4'd11;
    parameter S12_EX_JAL     = 4'd12;
    parameter S13_EX_BNE     = 4'd13;
    parameter S14_EX_JR      = 4'd14;
    parameter S15_EX_LUI     = 4'd15;

    reg [3:0] state, next_state;

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S0_IF;
        else
            state <= next_state;
    end

    // Next state logic
    always @(*) begin
        next_state = S0_IF; // default
        case (state)
            S0_IF: next_state = S1_ID;

            S1_ID: begin
                case (Opcode)
                    OP_LW, OP_SW, OP_LB, OP_SB: next_state = S2_EX_MEM_ADDR;
                    OP_RTYPE: begin
                        if (Funct == FUNCT_JR || Funct == FUNCT_JALR)
                            next_state = S14_EX_JR;
                        else
                            next_state = S6_EX_R;
                    end
                    OP_BEQ:   next_state = S8_EX_BEQ;
                    OP_BNE:   next_state = S13_EX_BNE;
                    OP_ADDI, OP_ADDIU, OP_ANDI, OP_ORI, OP_XORI, OP_SLTI:
                              next_state = S9_EX_IMM;
                    OP_LUI:   next_state = S15_EX_LUI;
                    OP_J:     next_state = S11_EX_J;
                    OP_JAL:   next_state = S12_EX_JAL;
                    default:  next_state = S0_IF;
                endcase
            end

            S2_EX_MEM_ADDR: begin
                case (Opcode)
                    OP_LW, OP_LB: next_state = S3_EX_LW;
                    OP_SW, OP_SB: next_state = S5_EX_SW;
                    default:      next_state = S0_IF;
                endcase
            end

            S3_EX_LW:  next_state = S4_WB_LW;
            S4_WB_LW:  next_state = S0_IF;
            S5_EX_SW:  next_state = S0_IF;
            S6_EX_R:   next_state = S7_WB_R;
            S7_WB_R:   next_state = S0_IF;
            S8_EX_BEQ: next_state = S0_IF;
            S9_EX_IMM: next_state = S10_WB_IMM;
            S10_WB_IMM:next_state = S0_IF;
            S11_EX_J:  next_state = S0_IF;
            S12_EX_JAL:next_state = S0_IF;
            S13_EX_BNE:next_state = S0_IF;
            S14_EX_JR: next_state = S0_IF;
            S15_EX_LUI:next_state = S10_WB_IMM;
            default:   next_state = S0_IF;
        endcase
    end

    // Output logic (Moore FSM)
    always @(*) begin
        // Default: all signals de-asserted
        PCWrite     = 1'b0;
        PCWriteCond = 1'b0;
        IorD        = 1'b0;
        MemRead     = 1'b0;
        MemWrite    = 1'b0;
        MemToReg    = 1'b0;
        IRWrite     = 2'b00;
        PCSource    = 2'b00;
        ALUControl  = ALU_ADD;
        ALUSrcA     = 2'b00;
        ALUSrcB     = 2'b00;
        RegWrite    = 1'b0;
        RegDst      = 1'b0;
        MemWidth    = 2'b10; // word
        BranchNE    = 1'b0;
		  LinkWrite   = 1'b0;   // <-- ADD
        RegDst31    = 1'b0;   // <-- ADD
        state_out   = state;

        case (state)
            // ---- S0: Instruction Fetch ----
            S0_IF: begin
                MemRead    = 1'b1;
                IorD       = 1'b0;       // Address = PC
                IRWrite    = 2'b01;      // Write to IR
                ALUSrcA    = 2'b00;      // A = PC
                ALUSrcB    = 2'b01;      // B = 4
                ALUControl = ALU_ADD;    // PC + 4
                PCWrite    = 1'b1;       // Update PC
                PCSource   = 2'b00;      // PC = ALUResult
            end

            // ---- S1: Instruction Decode / Register Fetch ----
            S1_ID: begin
                ALUSrcA    = 2'b00;      // A = PC
                ALUSrcB    = 2'b11;      // B = SignExt(IR[15:0]) << 2
                ALUControl = ALU_ADD;    // Compute branch target
            end

            // ---- S2: Memory Address Computation ----
            S2_EX_MEM_ADDR: begin
                ALUSrcA    = 2'b01;      // A = RegA
                ALUSrcB    = 2'b10;      // B = SignExt(offset)
                ALUControl = ALU_ADD;    // Address = rs + SignExt(offset)
                MemWidth   = (Opcode == OP_LB || Opcode == OP_SB) ? 2'b00 : 2'b10;
            end

            // ---- S3: LW Memory Read ----
            S3_EX_LW: begin
                MemRead    = 1'b1;
                IorD       = 1'b1;       // Address = ALUOut
                MemWidth   = (Opcode == OP_LB) ? 2'b00 : 2'b10;
            end

            // ---- S4: LW Write-Back ----
            S4_WB_LW: begin
                RegWrite   = 1'b1;
                RegDst     = 1'b0;       // Write to rt
                MemToReg   = 1'b1;       // Write memory data
            end

            // ---- S5: SW Memory Write ----
            S5_EX_SW: begin
                MemWrite   = 1'b1;
                IorD       = 1'b1;       // Address = ALUOut
                MemWidth   = (Opcode == OP_SB) ? 2'b00 : 2'b10;
            end

            // ---- S6: R-type Execution ----
            S6_EX_R: begin
                ALUSrcA    = 2'b01;      // A = RegA
                ALUSrcB    = 2'b00;      // B = RegB
                case (Funct)
                    FUNCT_ADD, FUNCT_ADDU: ALUControl = ALU_ADD;
                    FUNCT_SUB:             ALUControl = ALU_SUB;
                    FUNCT_AND:             ALUControl = ALU_AND;
                    FUNCT_OR:              ALUControl = ALU_OR;
                    FUNCT_XOR:             ALUControl = ALU_XOR;
                    FUNCT_NOR:             ALUControl = ALU_NOR;
                    FUNCT_SLT:             ALUControl = ALU_SLT;
                    FUNCT_SLTU:            ALUControl = ALU_SLTU;
                    FUNCT_SLL:             begin ALUControl = ALU_SLL; ALUSrcA = 2'b10; end
                    FUNCT_SRL:             begin ALUControl = ALU_SRL; ALUSrcA = 2'b10; end
                    FUNCT_SRA:             begin ALUControl = ALU_SRA; ALUSrcA = 2'b10; end
                    default:               ALUControl = ALU_ADD;
                endcase
            end

            // ---- S7: R-type Write-Back ----
            S7_WB_R: begin
                RegWrite   = 1'b1;
                RegDst     = 1'b1;       // Write to rd
                MemToReg   = 1'b0;       // Write ALUOut
            end

            // ---- S8: BEQ Branch Execution ----
            S8_EX_BEQ: begin
                ALUSrcA    = 2'b01;      // A = RegA (rs)
                ALUSrcB    = 2'b00;      // B = RegB (rt)
                ALUControl = ALU_SUB;    // rs - rt (check zero)
                PCWriteCond= 1'b1;       // Write PC if Zero
                PCSource   = 2'b01;      // PC = BranchTarget (ALUOut from S1)
                BranchNE   = 1'b0;
            end

            // ---- S9: Immediate Instruction Execution ----
            S9_EX_IMM: begin
                ALUSrcA    = 2'b01;      // A = RegA (rs)
                ALUSrcB    = 2'b10;      // B = SignExt(imm)
                case (Opcode)
                    OP_ADDI, OP_ADDIU: ALUControl = ALU_ADD;
                    OP_ANDI:           ALUControl = ALU_AND;
                    OP_ORI:            ALUControl = ALU_OR;
                    OP_XORI:           ALUControl = ALU_XOR;
                    OP_SLTI:           ALUControl = ALU_SLT;
                    default:           ALUControl = ALU_ADD;
                endcase
            end

            // ---- S10: Immediate Write-Back ----
            S10_WB_IMM: begin
                RegWrite   = 1'b1;
                RegDst     = 1'b0;       // Write to rt
                MemToReg   = 1'b0;       // Write ALUOut
            end

            // ---- S11: Jump Execution ----
            S11_EX_J: begin
                PCWrite    = 1'b1;
                PCSource   = 2'b10;      // PC = {PC[31:28], target, 2'b00}
            end

            // ---- S12: Jump-and-Link ----
            // ---- S12: Jump-and-Link ----
            S12_EX_JAL: begin
                PCWrite    = 1'b1;
                PCSource   = 2'b10;      // PC = Jump target
                RegWrite   = 1'b1;
                LinkWrite  = 1'b1;       // <-- CHANGED: write PC (return addr), not ALUOut
                RegDst31   = 1'b1;       // <-- ADD: J-type has no rd field, force $31
            end

            // ---- S13: BNE Branch Execution ----
            S13_EX_BNE: begin
                ALUSrcA    = 2'b01;
                ALUSrcB    = 2'b00;
                ALUControl = ALU_SUB;
                PCWriteCond= 1'b1;
                PCSource   = 2'b01;
                BranchNE   = 1'b1;       // Branch if NOT zero
            end

            // ---- S14: JR Execution ----
            // ---- S14: JR / JALR Execution ----
            S14_EX_JR: begin
                PCWrite    = 1'b1;
                PCSource   = 2'b11;      // PC = Register value (RegA)
                if (Funct == FUNCT_JALR) begin
                    RegWrite  = 1'b1;
                    LinkWrite = 1'b1;    // write PC (return addr)
                    RegDst    = 1'b1;    // JALR is R-type: IR[15:11] is a real rd field
                end
                // plain JR: RegWrite stays 0 (default), no link written
            end

            // ---- S15: LUI Execution ----
            S15_EX_LUI: begin
                ALUSrcA    = 2'b01;
                ALUSrcB    = 2'b10;
                ALUControl = ALU_LUI;    // {imm, 16'b0}
            end

            default: begin
                // All signals remain default (de-asserted)
            end
        endcase
    end

endmodule
