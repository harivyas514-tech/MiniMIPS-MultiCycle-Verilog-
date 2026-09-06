// =============================================================================
// Module  : MiniMIPS_MultiCycle_TB
// Project : MiniMIPS MultiCycle Datapath
// Author  : Hari Vyas (23BEC063)
// Date    : 2026
// Desc    : Self-checking testbench  tests all instruction types
//           ADD, SUB, AND, OR, XOR, NOR, SLL, SLT
//           ADDI, ORI, LW, SW, BEQ, BNE, J
// =============================================================================

`timescale 1ns/1ps

module minimips_tb;

    // =========================================================================
    // CLOCK AND RESET
    // =========================================================================
    reg clk;
    reg reset;

    // =========================================================================
    // MONITOR OUTPUTS FROM PROCESSOR
    // =========================================================================
    wire [31:0] PC_out;
    wire [31:0] IR_out;
    wire [31:0] ALUResult_out;
    wire [31:0] RegA_out;
    wire [31:0] RegB_out;
    wire [3:0]  State_out;

    // =========================================================================
    // COUNTERS
    // =========================================================================
    integer pass_count;
    integer fail_count;
    integer cycle_count;

    // =========================================================================
    // INSTANTIATE THE PROCESSOR (UUT  Unit Under Test)
    // =========================================================================
    minimips_multicycle uut (
        .clk          (clk),
        .reset        (reset),
        .PC_out       (PC_out),
        .IR_out       (IR_out),
        .ALUResult_out(ALUResult_out),
        .RegA_out     (RegA_out),
        .RegB_out     (RegB_out),
        .State_out    (State_out)
    );

    // =========================================================================
    // CLOCK GENERATION â 10ns period = 100MHz
    // =========================================================================
    initial clk = 0;
    always #5 clk = ~clk;

    // =========================================================================
    // CYCLE COUNTER
    // =========================================================================
    always @(posedge clk) begin
        cycle_count = cycle_count + 1;
    end

    // =========================================================================
    // VCD DUMP â for GTKWave viewing
    // =========================================================================
    initial begin
        $dumpfile("minimips_wave.vcd");
        $dumpvars(0, minimips_tb);
    end

    // =========================================================================
    // HELPER TASK  Check Register Value
    // =========================================================================
    task check_reg;
        input [4:0]  reg_num;
        input [31:0] expected;
        input [8*20:1] name;
        reg   [31:0] actual;
        begin
            actual = uut.reg_file.registers[reg_num];
            if (actual === expected) begin
                $display("  [PASS] %-20s $%0d = %0d (0x%08h)",
                          name, reg_num, actual, actual);
                pass_count = pass_count + 1;
            end else begin
                $display("  [FAIL] %-20s $%0d = %0d (expected %0d) *** MISMATCH ***",
                          name, reg_num, actual, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // =========================================================================
    // HELPER TASK Check Memory Value
    // =========================================================================
    task check_mem;
        input [7:0]  word_addr;
        input [31:0] expected;
        input [8*20:1] name;
        reg   [31:0] actual;
        begin
            actual = uut.dmem.mem[word_addr];
            if (actual === expected) begin
                $display("  [PASS] %-20s Mem[%0d] = %0d",
                          name, word_addr*4, actual);
                pass_count = pass_count + 1;
            end else begin
                $display("  [FAIL] %-20s Mem[%0d] = %0d (expected %0d) *** MISMATCH ***",
                          name, word_addr*4, actual, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // =========================================================================
    // HELPER TASK  Wait N cycles
    // =========================================================================
    task wait_cycles;
        input integer n;
        integer i;
        begin
            for (i = 0; i < n; i = i + 1)
                @(posedge clk);
        end
    endtask

    // =========================================================================
    // MAIN SIMULATION
    // =========================================================================
    initial begin
        // Init counters
        pass_count  = 0;
        fail_count  = 0;
        cycle_count = 0;

        $display("=======================================================");
        $display("  MiniMIPS MultiCycle Datapath â Testbench");
        $display("  Author : Hari Vyas | Roll: 23BEC063");
        $display("  Email  : 23bec063@nirmauni.ac.in");
        $display("=======================================================");

        // =====================================================================
        // LOAD TEST PROGRAM INTO INSTRUCTION MEMORY
        // =====================================================================
        // ADDI $t0, $0, 10        $t0 = 10
        uut.imem.mem[0]  = 32'h2008000A;
        // ADDI $t1, $0, 20        $t1 = 20
        uut.imem.mem[1]  = 32'h20090014;
        // ADD  $t2, $t0, $t1      $t2 = 30
        uut.imem.mem[2]  = 32'h01095020;
        // SUB  $t3, $t1, $t0      $t3 = 10 (rd = $11: 01285822)
        uut.imem.mem[3]  = 32'h01285822;
        // AND  $t4, $t0, $t1      $t4 = 0  (10 & 20 = 0)
        uut.imem.mem[4]  = 32'h01096024;
        // OR   $t5, $t0, $t1      $t5 = 30 (10 | 20 = 30)
        uut.imem.mem[5]  = 32'h01096825;
        // XOR  $t6, $t0, $t1      $t6 = 30 (10 ^ 20 = 30)
        uut.imem.mem[6]  = 32'h01097026;
        // NOR  $t7, $t0, $t1      $t7 = 0xFFFFFFE1
        uut.imem.mem[7]  = 32'h01097827;
        // SLL  $s0, $t0, 2        $s0 = 40 (10 << 2)
        uut.imem.mem[8]  = 32'h00088080;
        // SLT  $s1, $t0, $t1      $s1 = 1  (10 < 20)
        uut.imem.mem[9]  = 32'h0109882A;
        // SW   $t2, 0($0)         Mem[0] = 30
        uut.imem.mem[10] = 32'hAC0A0000;
        // SW   $t3, 4($0)         Mem[4] = 10
        uut.imem.mem[11] = 32'hAC0B0004;
        // LW   $s2, 0($0)         $s2 = 30
        uut.imem.mem[12] = 32'h8C120000;
        // LW   $s3, 4($0)         $s3 = 10
        uut.imem.mem[13] = 32'h8C130004;
        // ORI  $s4, $0, 0xABCD    $s4 = 0xABCD
        uut.imem.mem[14] = 32'h3414ABCD;
        // ADDI $s5, $0, 5         $s5 = 5
        uut.imem.mem[15] = 32'h20150005;
        // BEQ  $s2, $t2, +1       branch taken (30==30, skip next)
        uut.imem.mem[16] = 32'h124A0001;
        // ADDI $s6, $0, 99        SKIPPED by BEQ
        uut.imem.mem[17] = 32'h20160063;
        // ADDI $s6, $0, 77        $s6 = 77 (lands here after BEQ)
        uut.imem.mem[18] = 32'h2016004D;
        // BNE  $s5, $0, +1        branch taken (5 != 0, skip next)
        uut.imem.mem[19] = 32'h16A00001;
        // ADDI $s7, $0, 11        SKIPPED by BNE
        uut.imem.mem[20] = 32'h2017000B;
        // ADDI $s7, $0, 22        $s7 = 22 (lands here after BNE)
        uut.imem.mem[21] = 32'h20170016;
        // J    0x00               loop back to start
        uut.imem.mem[22] = 32'h08000000;

        // =====================================================================
        // APPLY RESET
        // =====================================================================
        reset = 1'b1;
        $display("\n[INFO] Applying reset...");
        wait_cycles(3);
        reset = 1'b0;
        $display("[INFO] Reset released. Processor starting...\n");

        // =====================================================================
        // RUN  enough cycles for all instructions to execute
        // Each instruction: max 5 cycles Ã 23 instructions = 115 cycles
        // Add margin: wait 200 cycles
        // =====================================================================
        $display("========================================");
        $display(" EXECUTION TRACE (State transitions)");
        $display("========================================");
        $display(" Cycle | State | PC       | ALUResult");
        $display("-------+-------+----------+----------");

        // Monitor state transitions for first 100 cycles
        fork
            begin : trace_block
                repeat(100) begin
                    @(posedge clk);
                    #1;
                    $display(" %5d |  %2d   | %08h | %08h",
                              cycle_count, State_out,
                              PC_out, ALUResult_out);
                end
            end
        join

        // Wait remaining cycles for all instructions to finish
        wait_cycles(120);

        // =====================================================================
        // VERIFICATION  Check all results
        // =====================================================================
        $display("\n========================================");
        $display(" REGISTER FILE VERIFICATION");
        $display("========================================");

        // Arithmetic
        check_reg(5'd8,  32'd10,        "ADDI $t0=10   ");
        check_reg(5'd9,  32'd20,        "ADDI $t1=20   ");
        check_reg(5'd10, 32'd30,        "ADD  $t2=30   ");
        check_reg(5'd11, 32'd10,        "SUB  $t3=10   ");

        // Logical
        check_reg(5'd12, 32'd0,         "AND  $t4=0    ");
        check_reg(5'd13, 32'd30,        "OR   $t5=30   ");
        check_reg(5'd14, 32'd30,        "XOR  $t6=30   ");
        check_reg(5'd15, 32'hFFFFFFE1,  "NOR  $t7      ");

        // Shift and compare
        check_reg(5'd16, 32'd40,        "SLL  $s0=40   ");
        check_reg(5'd17, 32'd1,         "SLT  $s1=1    ");

        // Memory operations
        check_reg(5'd18, 32'd30,        "LW   $s2=30   ");
        check_reg(5'd19, 32'd10,        "LW   $s3=10   ");

        // Immediate
        check_reg(5'd20, 32'hABCD,      "ORI  $s4=ABCD ");
        check_reg(5'd21, 32'd5,         "ADDI $s5=5    ");

        // Branch results
        check_reg(5'd22, 32'd77,        "BEQ skip->77  ");
        check_reg(5'd23, 32'd22,        "BNE skip->22  ");

        // Memory verification
        $display("\n========================================");
        $display(" DATA MEMORY VERIFICATION");
        $display("========================================");
        check_mem(8'd0,  32'd30,        "SW/LW @addr0  ");
        check_mem(8'd1,  32'd10,        "SW/LW @addr4  ");

        // =====================================================================
        // SUMMARY
        // =====================================================================
        $display("\n=======================================================");
        $display("  SIMULATION SUMMARY");
        $display("=======================================================");
        $display("  Total Clock Cycles : %0d", cycle_count);
        $display("  Tests Passed       : %0d", pass_count);
        $display("  Tests Failed       : %0d", fail_count);
        if ((pass_count + fail_count) > 0) begin
            $display("  Pass Rate          : %0d%%",
                     (pass_count * 100) / (pass_count + fail_count));
        end
        $display("=======================================================");
        if (fail_count == 0) begin
            $display("  *** ALL TESTS PASSED  DESIGN VERIFIED ***");
        end else begin
            $display("  *** %0d TEST(S) FAILED  CHECK OUTPUT ***", fail_count);
        end
        $display("=======================================================\n");

        $finish;
    end

    // =========================================================================
    // WATCHDOG  kills simulation if it runs too long
    // =========================================================================
    initial begin
        #30000;
        $display("[TIMEOUT] Simulation exceeded 30us â something is wrong");
        $finish;
    end

endmodule
