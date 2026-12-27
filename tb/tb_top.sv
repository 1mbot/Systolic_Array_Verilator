// -----------------------------------------------------------------------
// tb_top.sv - UVM top for systolic_array
// -----------------------------------------------------------------------
`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    import sa_pkg::*;
    `include "uvm_macros.svh"

    localparam CLK_PERIOD = 10;

    logic clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    sa_if #(
        .DATA_WIDTH (DATA_WIDTH),
        .ACC_WIDTH  (ACC_WIDTH),
        .N          (N)
    ) vif (clk);

    // hold reset until the driver takes over
    initial vif.reset = 1'b1;

    systolic_array #(
        .DATA_WIDTH (DATA_WIDTH),
        .ACC_WIDTH  (ACC_WIDTH),
        .N          (N)
    ) dut (
        .clk        (clk),
        .reset      (vif.reset),
        .a_in_flat  (vif.a_in_flat),
        .b_in_flat  (vif.b_in_flat),
        .c_out_flat (vif.c_out_flat)
    );

    initial begin
        uvm_config_db #(sa_vif_t)::set(null, "uvm_test_top.*", "vif", vif);
        run_test("sa_small_rand_test");
    end

    // Text trace of the DUT pins for when no waveform GUI is available.
    // +MONITOR (make run ... MON=1) writes an entry to <test>_pins.log
    // whenever a DUT input or output (or the TB start/done markers) changes.
    // The cycle number comes from $time: $fmonitor does not retrigger on
    // $time, whereas a cycle-counter variable would print an entry on every
    // clock. clk is left out for the same reason. Buses in hex, one 16-bit
    // lane of a_in/b_in per column and one row of C per line.
    // Written for N = 4 (lane r of a_in_flat is bits [r*DATA_WIDTH +: DATA_WIDTH],
    // C[r][c] is c_out_flat[(r*N+c)*ACC_WIDTH +: ACC_WIDTH]).
    `define A_LANE(r)  vif.a_in_flat[(r)*DATA_WIDTH +: DATA_WIDTH]
    `define B_LANE(c)  vif.b_in_flat[(c)*DATA_WIDTH +: DATA_WIDTH]
    `define C_EL(r, c) vif.c_out_flat[((r)*N + (c))*ACC_WIDTH +: ACC_WIDTH]
    string pins_test;
    int    pins_fd;
    initial begin
        if ($test$plusargs("MONITOR")) begin
            pins_test = "sa_small_rand_test";
            void'($value$plusargs("UVM_TESTNAME=%s", pins_test));
            pins_fd = $fopen({pins_test, "_pins.log"}, "w");
            $fmonitor(pins_fd, "cycle %0d  (%0d ns)\n   in : reset=%b   start=%b  done=%b   (start/done: TB markers)\n        a_in row0..3 = 0x%h 0x%h 0x%h 0x%h\n        b_in col0..3 = 0x%h 0x%h 0x%h 0x%h\n   out: C row0 = 0x%h 0x%h 0x%h 0x%h\n        C row1 = 0x%h 0x%h 0x%h 0x%h\n        C row2 = 0x%h 0x%h 0x%h 0x%h\n        C row3 = 0x%h 0x%h 0x%h 0x%h",
                      $time / CLK_PERIOD, $time,
                      vif.reset, vif.start, vif.done,
                      `A_LANE(0), `A_LANE(1), `A_LANE(2), `A_LANE(3),
                      `B_LANE(0), `B_LANE(1), `B_LANE(2), `B_LANE(3),
                      `C_EL(0,0), `C_EL(0,1), `C_EL(0,2), `C_EL(0,3),
                      `C_EL(1,0), `C_EL(1,1), `C_EL(1,2), `C_EL(1,3),
                      `C_EL(2,0), `C_EL(2,1), `C_EL(2,2), `C_EL(2,3),
                      `C_EL(3,0), `C_EL(3,1), `C_EL(3,2), `C_EL(3,3));
        end
    end
    final if (pins_fd) $fclose(pins_fd);
    `undef A_LANE
    `undef B_LANE
    `undef C_EL

    // waveform dump: run with +FSDB (Verdi) or +VPD (DVE)
    initial begin
        if ($test$plusargs("FSDB")) begin
`ifdef FSDB
            $fsdbDumpfile("sa.fsdb");
            $fsdbDumpvars(0, tb_top);
`endif
        end else if ($test$plusargs("VPD")) begin
        end
    end

endmodule
