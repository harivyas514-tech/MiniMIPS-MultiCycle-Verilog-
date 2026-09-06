# MiniMIPS Multi-Cycle 32-Bit Processor Core (Verilog HDL)

![Verilog](https://img.shields.io/badge/Language-Verilog_2001-blue.svg)
![EDA Tool](https://img.shields.io/badge/EDA-Altera_Quartus_Prime-orange.svg)
![Simulator](https://img.shields.io/badge/Simulator-ModelSim%20%2F%20Icarus%20Verilog-green.svg)
![Pass Rate](https://img.shields.io/badge/Test%20Pass%20Rate-100%25-brightgreen.svg)
![Architecture](https://img.shields.io/badge/Architecture-MIPS32_Multi--Cycle-red.svg)
![FPGA Utilization](https://img.shields.io/badge/Cyclone%20II%20LEs-3%2C423%20(10%25)-blue.svg)
![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)

A complete, fully synthesizable **32-Bit Multi-Cycle MiniMIPS Processor** designed in Verilog HDL. This core features a 16-state Finite State Machine (FSM) controller, a unified memory interface, a 32-entry dual-port Register File, and a robust 32-bit Arithmetic Logic Unit (ALU) supporting R-type, I-type, and J-type MIPS instructions.

---

## 📸 Key Microarchitecture Highlights

- **Shared Memory Architecture**: Uses a single memory interface with `IorD` multiplexing for unified Instruction and Data memory accesses across cycles.
- **FSM Micro-coded Control Unit**: 16 distinct execution states (S0–S15) ensuring deterministic CPI (3 to 5 clock cycles per instruction).
- **Dynamic Sign/Zero Extension**: Automatic zero-extension for logical immediate instructions (`ORI`, `ANDI`, `XORI`) and sign-extension for arithmetic operations (`ADDI`, `SLTI`).
- **Comprehensive Flag Generation**: Full status flag tracking (`Zero`, `Negative`, `Overflow`, `Carry`) for precise branch and arithmetic evaluations.
- **Byte & Word Access**: Native support for word-aligned (`LW`, `SW`) and byte-aligned (`LB`, `SB`) memory instructions.
- **Procedure Calling & Jump Support**: Full support for `JAL`, `JALR`, `JR`, and `J` instructions.

---

## 📐 Microarchitecture & Datapath Diagram

```
                       +-----------------------------------+
                       |           Control Unit            |
                       |       (16-State FSM Control)      |
                       +-----------------+-----------------+
                                         | Control Signals
                                         v
       +--------+      +----------+      +---------------+      +----------+
       |   PC   | ---> | Memory   | ---> | Instruction   | ---> | Register |
       | Reg    |      | (Inst/D) |      | Register (IR) |      | File 32x32|
       +---+----+      +----+-----+      +---------------+      +----+-----+
           |                ^                                        |
           |                |                                        v
           |           +----+----+                             +----------+
           +---------> | ALU Mux | --------------------------> |   ALU    |
                       +---------+                             +----+-----+
                                                                    |
                                                                    v
                                                               +----------+
                                                               | ALUOut   |
                                                               +----------+
```

---

## ⚡ Instruction Set Architecture (ISA) & CPI Table

| Instruction | Type   | Opcode / Funct   | Format / Description                 | CPI (Cycles) |
| :---        | :---   | :---             | :---                                 | :---:        |
| `ADD`       | R-Type | `0x00` / `0x20`  | `$rd = $rs + $rt`                    | 4            |
| `ADDU`      | R-Type | `0x00` / `0x21`  | `$rd = $rs + $rt` (Unsigned)         | 4            |
| `SUB`       | R-Type | `0x00` / `0x22`  | `$rd = $rs - $rt`                    | 4            |
| `AND`       | R-Type | `0x00` / `0x24`  | `$rd = $rs & $rt`                    | 4            |
| `OR`        | R-Type | `0x00` / `0x25`  | `$rd = $rs | $rt`                    | 4            |
| `XOR`       | R-Type | `0x00` / `0x26`  | `$rd = $rs ^ $rt`                    | 4            |
| `NOR`       | R-Type | `0x00` / `0x27`  | `$rd = ~($rs | $rt)`                 | 4            |
| `SLT`       | R-Type | `0x00` / `0x2A`  | `$rd = ($rs < $rt) ? 1 : 0`          | 4            |
| `SLTU`      | R-Type | `0x00` / `0x2B`  | `$rd = ($rs < $rt) ? 1 : 0` (Unsigned)| 4           |
| `SLL`       | R-Type | `0x00` / `0x00`  | `$rd = $rt << shamt`                 | 4            |
| `SRL`       | R-Type | `0x00` / `0x02`  | `$rd = $rt >> shamt`                 | 4            |
| `SRA`       | R-Type | `0x00` / `0x03`  | `$rd = $rt >>> shamt`                | 4            |
| `JR`        | R-Type | `0x00` / `0x08`  | `PC = $rs`                           | 3            |
| `JALR`      | R-Type | `0x00` / `0x09`  | `$rd = PC; PC = $rs`                 | 4            |
| `ADDI`      | I-Type | `0x08`           | `$rt = $rs + SignExt(imm)`           | 4            |
| `ADDIU`     | I-Type | `0x09`           | `$rt = $rs + SignExt(imm)`           | 4            |
| `ANDI`      | I-Type | `0x0C`           | `$rt = $rs & ZeroExt(imm)`           | 4            |
| `ORI`       | I-Type | `0x0D`           | `$rt = $rs | ZeroExt(imm)`           | 4            |
| `XORI`      | I-Type | `0x0E`           | `$rt = $rs ^ ZeroExt(imm)`           | 4            |
| `SLTI`      | I-Type | `0x0A`           | `$rt = ($rs < SignExt(imm)) ? 1 : 0` | 4            |
| `LUI`       | I-Type | `0x0F`           | `$rt = {imm, 16'b0}`                 | 4            |
| `LW`        | I-Type | `0x23`           | `$rt = Mem[$rs + SignExt(offset)]`   | 5            |
| `SW`        | I-Type | `0x2B`           | `Mem[$rs + SignExt(offset)] = $rt`   | 4            |
| `LB`        | I-Type | `0x20`           | `$rt = SignExt(Mem[$rs + offset][7:0])` | 5         |
| `SB`        | I-Type | `0x28`           | `Mem[$rs + offset][7:0] = $rt[7:0]`  | 4            |
| `BEQ`       | I-Type | `0x04`           | `if ($rs == $rt) PC = PC + (imm<<2)` | 3            |
| `BNE`       | I-Type | `0x05`           | `if ($rs != $rt) PC = PC + (imm<<2)` | 3            |
| `J`         | J-Type | `0x02`           | `PC = {PC[31:28], target, 2'b00}`    | 3            |
| `JAL`       | J-Type | `0x03`           | `$31 = PC; PC = {PC[31:28], target}` | 3            |

---

## 🕹️ Finite State Machine (FSM) Control Breakdown

The `ControlUnit` manages execution across 16 states:

```
                  +------------+
                  |  S0 (IF)   | Instruction Fetch (PC = PC + 4)
                  +-----+------+
                        |
                        v
                  +------------+
                  |  S1 (ID)   | Instruction Decode & Register Fetch
                  +-----+------+
                        |
       +----------------+----------------+----------------+----------------+
       |                |                |                |                |
       v                v                v                v                v
 +-----------+    +-----------+    +-----------+    +-----------+    +-----------+
 | S2 (MEM)  |    | S6 (EX_R) |    |S8/13(BR)  |    |S9(EX_IMM) |    |S11/12(JMP)|
 +-----+-----+    +-----+-----+    +-----------+    +-----+-----+    +-----------+
       |                |                |                |                |
   (LW | SW)        (WB_R)         (Fetch Next)        (WB_IMM)       (Fetch Next)
       v                v                                 v
 +-----------+    +-----------+                    +-----------+
 |S3/S5 (R/W)|    |  S7 (WB)  |                    | S10 (WB)  |
 +-----------+    +-----------+                    +-----------+
```

---

## 🛠️ Hardware Debugging & Root Cause Analysis (Bug Fix Details)

During hardware verification, initial test execution yielded a 66% pass rate (6 failures out of 18 assertions). The root cause investigation revealed **two specific bugs in datapath multiplexing and testbench machine code encoding**:

### Bug Fix 1: Logical Immediate Zero-Extension Mismatch (`minimips_multicycle.v`)
- **Root Cause**: According to the MIPS ISA standard, logical immediate operations (`ORI`, `ANDI`, `XORI`) require zero-extension of the 16-bit immediate field (`{16'h0000, IR[15:0]}`). The original datapath multiplexer fed `SignExt_Imm` to `ALU_B` for all immediate instructions.
- **Symptom**: Executing `ORI $s4, $0, 0xABCD` set the top bit of `0xABCD` (`1`), causing sign-extension to flood upper bits with `1`s (`0xFFFFABCD` = `4294945741`).
- **Hardware Fix**: Updated `ALU_B` input logic to dynamically select `ZeroExt_Imm` for logical immediates (`Opcode == 0x0C, 0x0D, 0x0E`) and `SignExt_Imm` for arithmetic immediates (`ADDI`, `SLTI`):
  ```verilog
  wire [31:0] ExtImm = (IR[31:26] == 6'h0C || IR[31:26] == 6'h0D || IR[31:26] == 6'h0E) ? ZeroExt_Imm : SignExt_Imm;
  assign ALU_B = (ALUSrcB == 2'b10) ? ExtImm : ...;
  ```

### Bug Fix 2: Machine Code Register Field Typo (`InstructionMemory.v` & `minimips_tb.v`)
- **Root Cause**: In the instruction `SUB $t3, $t1, $t0`, the 5-bit destination register field ($rd$, bits 15..11) was miscoded in binary as `01001` (register `$9`/`$t1`) instead of `01011` (register `$11`/`$t3`) (`32'h01284822`).
- **Symptom**: Subtraction result ($20 - 10 = 10$) overwrote register `$t1 = 20` with `10`, cascading failures into subsequent `OR`, `XOR`, `NOR`, and `SLT` operations.
- **Hardware Fix**: Corrected hex encoding to `32'h01285822` ($rd = 11$) and aligned all 23 instruction locations across `InstructionMemory.v` and `minimips_tb.v`.

---

## 🌟 Golden Reference Output Table

| Target Resource | Register / Memory Address | Expected Decimal Golden Value | Expected Hexadecimal Golden Value | Verification Status |
| :--- | :--- | :---: | :---: | :---: |
| `$t0` | Register `$8` | `10` | `0x0000000A` | **PASS** |
| `$t1` | Register `$9` | `20` | `0x00000014` | **PASS** |
| `$t2` | Register `$10` | `30` | `0x0000001E` | **PASS** |
| `$t3` | Register `$11` | `10` | `0x0000000A` | **PASS** |
| `$t4` | Register `$12` | `0` | `0x00000000` | **PASS** |
| `$t5` | Register `$13` | `30` | `0x0000001E` | **PASS** |
| `$t6` | Register `$14` | `30` | `0x0000001E` | **PASS** |
| `$t7` | Register `$15` | `4294967265` | `0xFFFFFFE1` | **PASS** |
| `$s0` | Register `$16` | `40` | `0x00000028` | **PASS** |
| `$s1` | Register `$17` | `1` | `0x00000001` | **PASS** |
| `$s2` | Register `$18` | `30` | `0x0000001E` | **PASS** |
| `$s3` | Register `$19` | `10` | `0x0000000A` | **PASS** |
| `$s4` | Register `$20` | `43981` | `0x0000ABCD` | **PASS** |
| `$s5` | Register `$21` | `5` | `0x00000005` | **PASS** |
| `$s6` | Register `$22` | `77` | `0x0000004D` | **PASS** |
| `$s7` | Register `$23` | `22` | `0x00000016` | **PASS** |
| `Mem[0]` | RAM Address `0x00` | `30` | `0x0000001E` | **PASS** |
| `Mem[4]` | RAM Address `0x04` | `10` | `0x0000000A` | **PASS** |

---

## 🎯 Hardware Corner Cases & Boundary Conditions Tested

1. **🛡️ Hardwired Zero Register `$0` Immunity**: Writing data to register `$0` (`$zero`) is silently ignored; `$0` constant zero evaluation.
2. **🔀 Zero-Extension vs Sign-Extension Boundary (`ORI` vs `ADDI`)**: Validates logical immediate zero-extension (`0x0000ABCD`) vs arithmetic sign-extension (`0xFFFFABCD`).
3. **➖ 32-Bit Two's Complement Negative Results (`NOR`)**: Inverting bits to test signed negative values (`0xFFFFFFE1`).
4. **🔀 Branch Taken vs Skipped Instruction Pipeline Control (`BEQ` / `BNE`)**: Verifies non-taken branch target instructions (`ADDI $s6, $0, 99`) are skipped.
5. **🔄 RAM Read-After-Write (RAW) Memory Dependency (`SW` $\to$ `LW`)**: Verifies `SW` stores to RAM before `LW` reads from the exact same address.
6. **🔁 Program Loopback Execution (`J 0x00`)**: Verifies unconditional jump target calculation back to vector origin `0x00`.

---

## 📊 Verified ModelSim Simulation Log (100% Pass Rate)

Below is the verified testbench output log executed in **ModelSim** across 223 clock cycles:

```text
=======================================================
  MiniMIPS MultiCycle Datapath — Testbench
  Author : Hari Vyas | Roll: 23BEC063
  Email  : 23bec063@nirmauni.ac.in
=======================================================

[INFO] Applying reset...
[INFO] Reset released. Processor starting...

========================================
 EXECUTION TRACE (State transitions)
========================================
 Cycle | State | PC       | ALUResult
-------+-------+----------+----------
     4 |   1   | 00000004 | 00000004
     5 |   9   | 00000004 | 0000002c
     6 |  10   | 00000004 | 0000000a
     7 |   0   | 00000004 | 00000004
     8 |   1   | 00000008 | 00000008
     9 |   9   | 00000008 | 00000058
    10 |  10   | 00000008 | 00000014
    11 |   0   | 00000008 | 00000008
    12 |   1   | 0000000c | 0000000c
    13 |   6   | 0000000c | 0001408c
    14 |   7   | 0000000c | 0000001e
    15 |   0   | 0000000c | 00000020
    16 |   1   | 00000010 | 00000010
    17 |   6   | 00000010 | 00016098
    18 |   7   | 00000010 | 0000000a
    19 |   0   | 00000010 | 0000001a
    20 |   1   | 00000014 | 00000014
    21 |   6   | 00000014 | 000180a4
    22 |   7   | 00000014 | 00000000
    23 |   0   | 00000014 | 00000028
    24 |   1   | 00000018 | 00000018
    25 |   6   | 00000018 | 0001a0ac
    26 |   7   | 00000018 | 0000001e
    27 |   0   | 00000018 | 0000002c
    28 |   1   | 0000001c | 0000001c
    29 |   6   | 0000001c | 0001c0b4
    30 |   7   | 0000001c | 0000001e
    31 |   0   | 0000001c | 00000030
    32 |   1   | 00000020 | 00000020
    33 |   6   | 00000020 | 0001e0bc
    34 |   7   | 00000020 | ffffffe1
    35 |   0   | 00000020 | 00000034
    36 |   1   | 00000024 | 00000024
    37 |   6   | 00000024 | fffe0224
    38 |   7   | 00000024 | 00000028
    39 |   0   | 00000024 | 0000002e
    40 |   1   | 00000028 | 00000028
    41 |   6   | 00000028 | fffe20d0
    42 |   7   | 00000028 | 00000001
    43 |   0   | 00000028 | 0000003c
    44 |   1   | 0000002c | 0000002c
    45 |   2   | 0000002c | 0000002c
    46 |   5   | 0000002c | 00000000
    47 |   0   | 0000002c | 0000004a
    48 |   1   | 00000030 | 00000030
    49 |   2   | 00000030 | 00000040
    50 |   5   | 00000030 | 00000004
    51 |   0   | 00000030 | 0000003a
    52 |   1   | 00000034 | 00000034
    53 |   2   | 00000034 | 00000034
    54 |   3   | 00000034 | 00000000
    55 |   4   | 00000034 | 00000034
    56 |   0   | 00000034 | 00000034
    57 |   1   | 00000038 | 00000038
    58 |   2   | 00000038 | 00000048
    59 |   3   | 00000038 | 00000004
    60 |   4   | 00000038 | 00000038
    61 |   0   | 00000038 | 00000038
    62 |   1   | 0000003c | 0000003c
    63 |   9   | 0000003c | fffeaf70
    64 |  10   | 0000003c | 0000abcd
    65 |   0   | 0000003c | 0000003c
    66 |   1   | 00000040 | 00000040
    67 |   9   | 00000040 | 00000054
    68 |  10   | 00000040 | 00000005
    69 |   0   | 00000040 | 00000040
    70 |   1   | 00000044 | 00000044
    71 |   8   | 00000044 | 00000048
    72 |   0   | 00000048 | 00000000
    73 |   1   | 0000004c | 0000004c
    74 |   9   | 0000004c | 00000180
    75 |  10   | 0000004c | 0000004d
    76 |   0   | 0000004c | 0000004c
    77 |   1   | 00000050 | 00000050
    78 |  13   | 00000050 | 00000054
    79 |   0   | 00000054 | 00000005
    80 |   1   | 00000058 | 00000058
    81 |   9   | 00000058 | 000000b0
    82 |  10   | 00000058 | 00000016
    83 |   0   | 00000058 | 00000058
    84 |   1   | 0000005c | 0000005c
    85 |  11   | 0000005c | 0000005c
    86 |   0   | 00000000 | 0000005c

========================================
 REGISTER FILE VERIFICATION
========================================
  [PASS] ADDI $t0=10          $8 = 10 (0x0000000a)
  [PASS] ADDI $t1=20          $9 = 20 (0x00000014)
  [PASS] ADD  $t2=30          $10 = 30 (0x0000001e)
  [PASS] SUB  $t3=10          $11 = 10 (0x0000000a)
  [PASS] AND  $t4=0           $12 = 0 (0x00000000)
  [PASS] OR   $t5=30          $13 = 30 (0x0000001e)
  [PASS] XOR  $t6=30          $14 = 30 (0x0000001e)
  [PASS] NOR  $t7             $15 = 4294967265 (0xffffffe1)
  [PASS] SLL  $s0=40          $16 = 40 (0x00000028)
  [PASS] SLT  $s1=1           $17 = 1 (0x00000001)
  [PASS] LW   $s2=30          $18 = 30 (0x0000001e)
  [PASS] LW   $s3=10          $19 = 10 (0x0000000a)
  [PASS] ORI  $s4=ABCD        $20 = 43981 (0x0000abcd)
  [PASS] ADDI $s5=5           $21 = 5 (0x00000005)
  [PASS] BEQ skip->77         $22 = 77 (0x0000004d)
  [PASS] BNE skip->22         $23 = 22 (0x00000016)

========================================
 DATA MEMORY VERIFICATION
========================================
  [PASS] SW/LW @addr0         Mem[0] = 30
  [PASS] SW/LW @addr4         Mem[4] = 10

=======================================================
  SIMULATION SUMMARY
=======================================================
  Total Clock Cycles : 223
  Tests Passed       : 18
  Tests Failed       : 0
  Pass Rate          : 100%
=======================================================
  *** ALL TESTS PASSED — DESIGN VERIFIED ***
=======================================================
```

---

## 🏬 Intel / Altera Quartus II FPGA Synthesis Results

### 📊 Compilation Overview
- **Flow Status**: Successful - Mon Sep 07 00:10:31 2026
- **Quartus II Edition**: 64-Bit v13.0.1 SP1 SJ Web Edition
- **Revision Name**: `minimips_multicycle`
- **Top-Level Entity**: `minimips_multicycle`
- **Target FPGA Family**: Altera Cyclone II
- **Target Device**: EP2C35F672C6 (DE2 Board FPGA)
- **Timing Models**: Final

### 📉 Synthesis Resource Utilization Metrics

| Resource Metric | Hardware Units Used | Available on Chip | Utilization Percentage |
| :--- | :---: | :---: | :---: |
| **Total Logic Elements (LEs)** | **3,423** | 33,216 | **10 %** |
| -- *Total Combinational Functions* | *3,189* | *33,216* | *10 %* |
| -- *Dedicated Logic Registers* | *1,500* | *33,216* | *5 %* |
| **Total Registers** | **1,500** | -- | -- |
| **Total Pins (I/O)** | **166** | 475 | **35 %** |
| **Total Virtual Pins** | **0** | -- | -- |
| **Total Memory Bits** | **16,384** | 483,840 | **3 %** |
| **Embedded Multiplier (9-bit elements)** | **0** | 70 | **0 %** |
| **Total PLLs** | **0** | 4 | **0 %** |

---

## 📁 Repository Structure

```
├── ControlUnit.v                             # 16-State FSM Control Unit
├── DataMemory.v                              # 256x32 Data Memory (RAM) with Byte/Word access
├── InstructionMemory.v                       # 256x32 Instruction Memory (ROM) initialized with test program
├── RegisterFile.v                            # 32x32 Dual-read single-write Register File
├── alu.v                                     # 32-bit Arithmetic Logic Unit with status flags
├── minimips_multicycle.v                     # Top-level Multi-Cycle Processor Datapath Integration
├── minimips_tb.v                             # Self-checking Testbench with automated verification tasks
├── minimips_multicycle.qpf                   # Altera Quartus Prime Project File
├── minimips_multicycle.qsf                   # Altera Quartus Settings & Pin Assignments File
├── minimips_multicycle_run_msim_rtl_verilog.do# Portable ModelSim Simulation Script
└── README.md                                 # Complete Technical Documentation
```

---

## 👤 Author Information

- **Author**: Hari Vyas
- **Roll Number**: 23BEC063
- **Department**: Electronics & Communication Engineering, Nirma University
- **Email**: `23bec063@nirmauni.ac.in`
- **GitHub**: [harivyas514-tech](https://github.com/harivyas514-tech)

---

## 📜 License

This project is open-source and licensed under the [MIT License](LICENSE). Feel free to use, modify, and distribute for academic and educational purposes.
