// =============================================================================
// Module: InstructionMemory
// Project: MiniMIPS MultiCycle Datapath
// Description: 256x32-bit instruction memory (ROM), byte-addressed
// =============================================================================

module InstructionMemory (
    input  wire [31:0] Address,      // Byte address (word-aligned)
    output wire [31:0] Instruction   // 32-bit instruction
);

    reg [31:0] mem [0:255];  // 256 words = 1KB

    // Initialize from file or use hardcoded test program
   integer i;
	initial begin
    for (i = 0; i < 256; i = i + 1)
        mem[i] = 32'h00000000;
		  // =============================================
        // TEST PROGRAM — loaded at address 0x00
        // =============================================
        // ADDI $t0, $0, 10       $t0 = 10
        mem[0]  = 32'h2008000A;
        // ADDI $t1, $0, 20       $t1 = 20
        mem[1]  = 32'h20090014;
        // ADD  $t2, $t0, $t1     $t2 = 30
        mem[2]  = 32'h01095020;
        // SUB  $t3, $t1, $t0     $t3 = 10
        mem[3]  = 32'h01284822;
        // AND  $t4, $t0, $t1     $t4 = 0
        mem[4]  = 32'h01295824;
        // OR   $t5, $t0, $t1     $t5 = 30
        mem[5]  = 32'h01296825;
        // SLL  $t6, $t0, 2       $t6 = 40
        mem[6]  = 32'h00087080;
        // SLT  $t7, $t0, $t1     $t7 = 1
        mem[7]  = 32'h0129782A;
        // SW   $t2, 0($0)        Mem[0] = 30
        mem[8]  = 32'hAC0A0000;
        // SW   $t3, 4($0)        Mem[4] = 10
        mem[9]  = 32'hAC0B0004;
        // LW   $s0, 0($0)        $s0 = 30
        mem[10] = 32'h8C100000;
        // LW   $s1, 4($0)        $s1 = 10
        mem[11] = 32'h8C110004;
        // BEQ  $s0, $t2, +1      branch taken (skip next)
        mem[12] = 32'h120A0001;
        // ADDI $s2, $0, 99       SKIPPED by BEQ
        mem[13] = 32'h20120063;
        // ORI  $s3, $0, 0xABCD   $s3 = 0xABCD
        mem[14] = 32'h3413ABCD;
        // ADDI $s4, $0, 5        $s4 = 5
        mem[15] = 32'h20140005;
        // BNE  $s4, $0, +1       branch taken (skip next)
        mem[16] = 32'h15400001;
        // ADDI $s5, $0, 77       SKIPPED by BNE
        mem[17] = 32'h2015004D;
        // J    0x00              loop back to start
        mem[18] = 32'h08000000;
    end
		  
    // Word-addressed: divide byte address by 4
    assign Instruction = mem[Address[9:2]];

endmodule
