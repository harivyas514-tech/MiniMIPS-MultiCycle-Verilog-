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
        // ADDI $t0, $0, 10        $t0 = 10 ($8 = 10)
        mem[0]  = 32'h2008000A;
        // ADDI $t1, $0, 20        $t1 = 20 ($9 = 20)
        mem[1]  = 32'h20090014;
        // ADD  $t2, $t0, $t1      $t2 = 30 ($10 = 30)
        mem[2]  = 32'h01095020;
        // SUB  $t3, $t1, $t0      $t3 = 10 ($11 = 10) [rd = 11: 01285822]
        mem[3]  = 32'h01285822;
        // AND  $t4, $t0, $t1      $t4 = 0  ($12 = 0)
        mem[4]  = 32'h01096024;
        // OR   $t5, $t0, $t1      $t5 = 30 ($13 = 30)
        mem[5]  = 32'h01096825;
        // XOR  $t6, $t0, $t1      $t6 = 30 ($14 = 30)
        mem[6]  = 32'h01097026;
        // NOR  $t7, $t0, $t1      $t7 = 0xFFFFFFE1 ($15)
        mem[7]  = 32'h01097827;
        // SLL  $s0, $t0, 2        $s0 = 40 ($16 = 40)
        mem[8]  = 32'h00088080;
        // SLT  $s1, $t0, $t1      $s1 = 1  ($17 = 1)
        mem[9]  = 32'h0109882A;
        // SW   $t2, 0($0)         Mem[0] = 30
        mem[10] = 32'hAC0A0000;
        // SW   $t3, 4($0)         Mem[4] = 10
        mem[11] = 32'hAC0B0004;
        // LW   $s2, 0($0)         $s2 = 30 ($18 = 30)
        mem[12] = 32'h8C120000;
        // LW   $s3, 4($0)         $s3 = 10 ($19 = 10)
        mem[13] = 32'h8C130004;
        // ORI  $s4, $0, 0xABCD    $s4 = 0xABCD ($20 = 0xABCD)
        mem[14] = 32'h3414ABCD;
        // ADDI $s5, $0, 5         $s5 = 5 ($21 = 5)
        mem[15] = 32'h20150005;
        // BEQ  $s2, $t2, +1       branch taken (30==30, skip next)
        mem[16] = 32'h124A0001;
        // ADDI $s6, $0, 99        SKIPPED by BEQ
        mem[17] = 32'h20160063;
        // ADDI $s6, $0, 77        $s6 = 77 ($22 = 77)
        mem[18] = 32'h2016004D;
        // BNE  $s5, $0, +1        branch taken (5 != 0, skip next)
        mem[19] = 32'h16A00001;
        // ADDI $s7, $0, 11        SKIPPED by BNE
        mem[20] = 32'h2017000B;
        // ADDI $s7, $0, 22        $s7 = 22 ($23 = 22)
        mem[21] = 32'h20170016;
        // J    0x00               loop back to start
        mem[22] = 32'h08000000;
    end
		  
    // Word-addressed: divide byte address by 4
    assign Instruction = mem[Address[9:2]];

endmodule
