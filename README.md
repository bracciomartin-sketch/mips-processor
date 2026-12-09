# 16-bit MIPS Processor (VHDL, Vivado)

A single-cycle 16-bit MIPS-style processor written in VHDL and simulated in AMD/Xilinx Vivado (VUB, Computer Architecture course).

## Architecture

- 16-bit datapath, 16-bit instructions, 3-bit opcode
- Register file: 8 × 16-bit registers
- Data memory: 256 × 16-bit RAM
- Instruction memory: 16 × 16-bit ROM (preloaded with a small loop program)
- Supported instructions: `add`, `sltiu`, `j`, `jal`, `lw`, `sw`, `beq`, `addi` (plus `jr`, decoded from the R-type function field)

## Files

| File | Description |
|---|---|
| `MIPS16bits.srcs/sources_1/new/MIPS_Processor.vhd` | Top level: datapath, PC logic, sign/zero extension, muxes |
| `ControlUnit.vhd` | Decodes the opcode into control signals |
| `ALUControl.vhd` / `ALU.vhd` | ALU operation select and arithmetic/logic unit |
| `Register.vhd` | Register file |
| `DataMemory.vhd` | Data RAM |
| `IntructionMemory.vhd` | Instruction ROM with the test program |
| `MIPS16bits.srcs/sim_1/new/MIPS_tb.vhd` | Testbench (10 ns clock, reset, observes `pc_out` and `alu_result`) |
| `MIPS16bits.xpr` | Vivado project file (part `xc7k70tfbv676-1`) |

## Running the simulation

1. Open `MIPS16bits.xpr` in Vivado.
2. Run **Simulation → Run Behavioral Simulation** (top: `MIPS_tb`).
3. Watch `pc_out` and `alu_result` step through the program stored in the instruction memory.
