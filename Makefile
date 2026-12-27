# Verilator flow for the professor-provided 4x4 systolic-array UVM testbench
VERILATOR ?= verilator
CXX       ?= g++
UVM_HOME  ?= $(HOME)/tools/uvm-2020.3.2/1800.2-2020.3.2/src

TEST      ?= sa_small_rand_test
SEED      ?= 1
NUM_ITEMS ?= 20
VERB      ?= UVM_MEDIUM
JOBS      ?= 2

RTL = rtl/processing_element.v rtl/systolic_array.v
TB  = tb/sa_if.sv tb/sa_pkg.sv tb/tb_top.sv
UVM_PKG = $(UVM_HOME)/uvm_pkg.sv
BIN = obj_dir/Vtb_top

.PHONY: all compile run clean list-tests

all: run

compile: $(BIN)

$(BIN): $(UVM_PKG) $(RTL) $(TB) $(wildcard tb/*.sv)
	@test -f "$(UVM_HOME)/uvm_macros.svh" || (echo "UVM_HOME is incorrect: $(UVM_HOME)"; exit 1)
	$(VERILATOR) --binary --timing --assert --coverage --trace-fst -j $(JOBS) -Wno-fatal \
	  --top-module tb_top --Mdir obj_dir --timescale 1ns/1ps \
	  +define+UVM_NO_DPI +incdir+tb +incdir+$(UVM_HOME) \
	  $(UVM_PKG) $(RTL) $(TB)

run: compile
	@echo "Running $(TEST), seed=$(SEED), NUM_ITEMS=$(NUM_ITEMS)"
	./$(BIN) +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(VERB) \
	  +NUM_ITEMS=$(NUM_ITEMS) +verilator+seed+$(SEED) 2>&1 | tee $(TEST)_$(SEED).log
	@grep -E "TEST (PASSED|FAILED)|SCOREBOARD|op coverage|operand detail" $(TEST)_$(SEED).log || true

list-tests:
	@grep -E '^class sa_[a-zA-Z0-9_]+_test' tb/sa_tests.sv

clean:
	rm -rf obj_dir *.log *.fst coverage.dat
