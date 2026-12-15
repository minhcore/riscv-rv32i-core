# RV32I Pipelined 5-stage (SystemVerilog) on Tang Nano 9K

A RISC-V CPU with a 5-stage pipeline (Fetch, Decode, Execute, Memory, Writeback).

## Supported instructions

`lw`, `sw`, `add`, `sub`, `addi`, `beq`, `jal`

## Architecture

![Pipelined Architecture](docs/Pipelined_RISC_V.png)

The decoder table is in `docs/`.

## Synthesis & PnR result (Tang Nano 9K, GW1NR-LV9QN88PC6/I5)

- Fmax (post-route): **27.99 MHz**
- LUT4: 1974 / 8640
- MUX2_LUT5/6/7/8: 634 / 236 / 106 / 41
- ALU: 118
- DFF: 800 / 6480
- IOB: 8 / 71

## Folder structure

- `src/`    – CPU source code (SystemVerilog)
- `sim/`    – testbench, test program (`test.s`), memory file (`mem.hex`)
- `cst/`    – pin constraints for Tang Nano 9K
- `script/` – scripts to assemble, simulate, synthesize, place & route, and flash
- `docs/`   – schematic, decoder table
- `build/`  – generated files (logs, waveform, bitstream), not in git

## Tools

- OSS CAD Suite: Yosys (synthesis), nextpnr (place & route), gowin_pack, openFPGALoader (flash)
- Icarus Verilog (simulation)
- Surfer (view waveforms)
- RISC-V GNU binutils (`riscv64-linux-gnu-as`, `riscv64-linux-gnu-objcopy`, apt package `binutils-riscv64-linux-gnu`) to turn `test.s` into `mem.hex`
- tcsh (scripts)
- Board: Tang Nano 9K

## Usage

Run from the project root. `run_asm.csh` takes the name of the `.s` file in `sim/` without extension:

    csh script/run_asm.csh test

## Next steps

- Add more instructions

## Reference

Architecture based on *Digital Design and Computer Architecture: RISC-V Edition*
by Sarah L. Harris and David Money Harris.