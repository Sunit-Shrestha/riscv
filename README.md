# Single-cycle RV32I core (Verilog)

A single-cycle RISC-V RV32I processor, simulated with Icarus Verilog and viewed
in GTKWave.

## Files

| Path | What it is |
|---|---|
| `rtl/defines.vh` | Opcode + control-signal encodings (single source of truth) |
| `rtl/pc.v` | **IF** — program counter register |
| `rtl/imem.v` | **IF** — instruction memory (`$readmemh` from `prog.hex`) |
| `rtl/regfile.v` | **ID** — 32×32 registers (async read, sync write, `x0`=0) |
| `rtl/imm_gen.v` | **ID** — immediate generator (I/S/B/U/J) |
| `rtl/main_decoder.v` | **ID** — opcode → control bundle |
| `rtl/alu_ctrl.v` | **ID** — ALUOp + funct3/funct7 → ALU operation |
| `rtl/alu.v` | **EX** — arithmetic / logic unit |
| `rtl/branch_cmp.v` | **EX** — branch condition (signed + unsigned) |
| `rtl/dmem.v` | **MEM** — data memory (byte/half/word, sign/zero extend) |
| `rtl/riscv_top.v` | Top module — wires the IF/ID/EX/MEM/WB stages together |
| `tb/tb_riscv.v` | Testbench — clock, reset, VCD dump, ECALL-halt, self-check |
| `sw/prog.S` | Test program (`5 + 7 = 12`, store, reload) |
| `sw/link.ld` | Linker script — places `.text` at address 0 |
| `sw/bin2hex.py` | ELF binary → `$readmemh` word-per-line hex |
| `Makefile` | Build firmware + RTL, run sim, open waves |

## Run

```sh
make            # assemble prog.S, compile RTL+TB, run the simulation
make waves      # same, then open waves.vcd in GTKWave
make clean      # remove build artifacts
```

Requires `iverilog`, `vvp`, `gtkwave`, `python3`, and RISC-V binutils
(`riscv64-linux-gnu-as/ld/objcopy`).

## Output

Console self-check:

```
[TB] ECALL at PC=0x00000014 after 5 cycles -> HALT
[TB] x1=5 x2=7 x3=12 x4=12  mem[0]=12
[TB] PASS
```

GTKWave waveform (registers under the `tb_riscv` scope: `reg_x01`…`reg_x31`,
`dmem_word00`):

![GTKWave output](./output.png)
