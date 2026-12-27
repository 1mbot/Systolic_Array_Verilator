# 4x4 Systolic Array — Verilator Port

## Project Background and Attribution

This project is based on an exercise from the **SemiX 2026 Summit**, shared by **Prof. Nitin Sarangdhar**.

The original 4x4 Systolic Array RTL design and UVM testbench source files were provided as part of this exercise. The primary objective of this work was to adapt the existing verification environment to run using **Verilator instead of Synopsys VCS**, leveraging open-source simulation tools and UVM methodologies.

The original DUT RTL, UVM testbench architecture and test classes have been retained. The modifications are limited to adapting the build and simulation flow to support Verilator and the locally configured open-source UVM environment.

This repository documents the Verilator-based port and execution of the provided 4x4 Systolic Array verification project. It is not an independently developed RTL design or UVM verification environment.

---

This folder contains the original systolic-array RTL and original UVM testbench source files extracted from the supplied `verif_src(1).gz` archive. The Micro-CNN project has intentionally been excluded.

The DUT RTL is in `rtl/`; the UVM source is in `tb/`. The original testbench architecture and test classes are retained. The Makefile replaces the original VCS invocation with Verilator and uses `UVM_NO_DPI`, matching the previously established local UVM setup.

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
## Verification Status

The original 4x4 Systolic Array RTL and UVM testbench were adapted to run using Verilator with the open-source UVM 2020-3.2 environment instead of Synopsys VCS.

The project was successfully compiled using `make compile`, followed by the execution of individual UVM test cases through the Verilator-based simulation flow.

The accompanying simulation logs document the compilation and test execution results.

`+verilator+seed+N` controls Verilator's random seed. The original VCS `+ntb_random_seed` option is not used here.
