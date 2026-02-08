
# RISC-V CPU Designs

RISC-V CPU Implementation using Verilog for single cycle and Pipelined implementation for rv32i ISA.

## Resource

[Digital Design and Computer Architecture 🔗](https://allbooksfordownloading.wordpress.com/wp-content/uploads/2017/01/digital-design-and-computer-architecture-by-david-and-sarah-harris.pdf) by David and Sarah Harris was really helpful to understand and implement RISC-V CPU.

## Pre-requisities

- icarus verilog
- gtkwave

## Simulation

Use `simulate.sh` script to run quick simulation. In memory and testbench all the loadable files are mentioned from the root path. So, this script should also be executed in the root path.

For single cycle CPU.

```
    ./simulate.sh riscv_cpu_sc/Verilog riscv_cpu_sc/Verilog/test/tb_sc.v
```

For Pipeline CPU

```
    ./simulate.sh riscv_pl/code riscv_pl/code/test/tb_pl.v
```

## Repository Structure

- riscv_cpu_sc - single cycle implementation
- riscv_pl     - pipeline implementation
