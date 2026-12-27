# 4x4 Systolic Array — Verilator port

This folder contains the original systolic-array RTL and original UVM testbench
source files extracted from the supplied `verif_src(1).gz` archive. The
Micro-CNN project has intentionally been excluded.

The DUT RTL is in `rtl/`; the UVM source is in `tb/`. The original testbench
architecture and test classes are retained. The Makefile replaces the original
VCS invocation with Verilator and uses `UVM_NO_DPI`, matching the previously
established local UVM setup.

## Prerequisites

- Verilator available in PATH
- GNU make and a C++ compiler
- UVM 2020-3.2 at `$HOME/tools/uvm-2020.3.2/1800.2-2020.3.2/src`
  (or set `UVM_HOME` to the actual `src` directory)

Check:
```bash
verilator --version
echo "$UVM_HOME"
test -f "$UVM_HOME/uvm_pkg.sv" && echo "UVM found"
```

## Compile only

From this folder:
```bash
make compile
```
The executable is `obj_dir/Vtb_top`.

## Run tests

```bash
make run TEST=sa_small_rand_test NUM_ITEMS=20 SEED=1
make run TEST=sa_full_rand_test NUM_ITEMS=20 SEED=2
make run TEST=sa_corner_test
make run TEST=sa_accum_test
make run TEST=sa_cross_test
make run TEST=sa_edge_rand_test NUM_ITEMS=20 SEED=3
make run TEST=sa_regress_test NUM_ITEMS=20 SEED=4
```

List tests:
```bash
make list-tests
```

Run with more verbose UVM messages:
```bash
make run TEST=sa_corner_test VERB=UVM_HIGH
```

Clean generated build and logs:
```bash
make clean
```

## Important

This is a first-pass Verilator build recipe, not a claim that the port has
already compiled or simulated successfully. The original README explicitly
describes the source UVM testbench as written for VCS and not yet compiled
there. Verilator may expose unsupported SystemVerilog/UVM features. If that
happens, capture the first error and address only the minimum compatibility
issue needed to run the supplied testbench. Do not alter the professor-provided
RTL or silently replace the original verification architecture.

`+verilator+seed+N` controls Verilator's random seed. The original VCS
`+ntb_random_seed` option is not used here.
