# MiniMIPS Multi-Cycle 32-Bit Processor Core (Verilog HDL)

![Verilog](https://img.shields.io/badge/Language-Verilog_2001-blue.svg)
![EDA Tool](https://img.shields.io/badge/EDA-Altera_Quartus_Prime-orange.svg)
![Simulator](https://img.shields.io/badge/Simulator-ModelSim%20%2F%20Icarus%20Verilog-green.svg)
![Architecture](https://img.shields.io/badge/Architecture-MIPS32_Multi--Cycle-red.svg)
![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)

A complete, fully synthesizable **32-Bit Multi-Cycle MiniMIPS Processor** designed in Verilog HDL. This core features a 16-state Finite State Machine (FSM) controller, a unified memory interface, a 32-entry dual-port Register File, and a robust 32-bit Arithmetic Logic Unit (ALU) supporting R-type, I-type, and J-type MIPS instructions.

---

## 📸 Key Microarchitecture Highlights

- **Shared Memory Architecture**: Uses a single memory interface with `IorD` multiplexing for unified Instruction and Data memory accesses across cycles.
- **FSM Micro-coded Control Unit**: 16 distinct execution states (S0–S15) ensuring deterministic CPI (3 to 5 clock cycles per instruction).
- **Comprehensive Flag Generation**: Full status flag tracking (`Zero`, `Negative`, `Overflow`, `Carry`) for precise branch and arithmetic evaluations.
- **Byte & Word Access**: Native support for word-aligned (`LW`, `SW`) and byte-aligned (`LB`, `SB`) memory instructions.
- **Procedure Calling Support**: Full support for `JAL` (Jump and Link) and `JALR` with automatic `$31` / `$rd` return address saving.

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

## 🕹️ Finite State Machine (FSM) States

The `ControlUnit` controls the multi-cycle execution through 16 states:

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

1. **S0 (IF)**: Instruction Fetch (Read instruction from memory at `PC`, set `PC = PC + 4`).
2. **S1 (ID)**: Instruction Decode & Register Read (Fetch operands `$rs`, `$rt`, compute branch target).
3. **S2 (EX_MEM_ADDR)**: Memory Address Calculation (`ALUOut = RegA + SignExt(offset)`).
4. **S3 (EX_LW)**: Read memory at computed address into Memory Data Register (`MDR`).
5. **S4 (WB_LW)**: Write memory data back into target register (`RegFile[rt] = MDR`).
6. **S5 (EX_SW)**: Write register `$rt` value directly to memory address.
7. **S6 (EX_R)**: Execute R-Type operation using ALU.
8. **S7 (WB_R)**: Write ALU output back into register `$rd`.
9. **S8 (EX_BEQ)**: Branch if Equal (compare `RegA` and `RegB`; update `PC` if Zero flag is set).
10. **S9 (EX_IMM)**: Execute Immediate ALU operations (`ADDI`, `ANDI`, `ORI`, `XORI`, `SLTI`).
11. **S10 (WB_IMM)**: Write immediate operation result back to register `$rt`.
12. **S11 (EX_J)**: Unconditional Jump (`PC = JumpTarget`).
13. **S12 (EX_JAL)**: Jump and Link (`$31 = PC`, `PC = JumpTarget`).
14. **S13 (EX_BNE)**: Branch if Not Equal (update `PC` if Zero flag is cleared).
15. **S14 (EX_JR)**: Jump Register (`PC = RegA`).
16. **S15 (EX_LUI)**: Load Upper Immediate (`ALUOut = {imm, 16'h0000}`).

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
├── minimips_multicycle_run_msim_rtl_verilog.do# ModelSim Simulation Script
└── README.md                                 # Complete Technical Documentation
```

---

## 🧪 Simulation & Verification Guide

### 1. Using ModelSim / QuestaSim (Recommended)

1. Launch ModelSim / QuestaSim.
2. Change directory to the project folder.
3. Run the automated `.do` script in ModelSim transcript window:
   ```tcl
   do minimips_multicycle_run_msim_rtl_verilog.do
   ```
4. Observe the self-checking testbench output in the transcript log.

### 2. Using Icarus Verilog & GTKWave (Command Line)

Compile and run using `iverilog`:
```bash
# Compile testbench and hardware modules
iverilog -o minimips_tb.out minimips_tb.v minimips_multicycle.v ControlUnit.v alu.v RegisterFile.v InstructionMemory.v DataMemory.v

# Execute simulation
vvp minimips_tb.out

# View waveform using GTKWave
gtkwave minimips_wave.vcd
```

---

## 📊 Testbench Verification Output Example

The self-checking testbench (`minimips_tb.v`) automatically asserts all register and memory values after running the full instruction program:

```
=======================================================
  MiniMIPS MultiCycle Datapath — Testbench
  Author : Hari Vyas | Roll: 23BEC063
=======================================================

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
  Total Clock Cycles : 220
  Tests Passed       : 18
  Tests Failed       : 0
  Pass Rate          : 100%
=======================================================
  *** ALL TESTS PASSED — DESIGN VERIFIED ***
=======================================================
```

---

## 🛠️ Quartus Prime FPGA Synthesis

1. Open **Intel / Altera Quartus Prime**.
2. Go to **File -> Open Project** and select `minimips_multicycle.qpf`.
3. Ensure `minimips_multicycle` is set as the Top-Level Entity.
4. Click **Start Compilation** (`Ctrl + L`).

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
