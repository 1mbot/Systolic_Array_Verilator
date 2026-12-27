// -----------------------------------------------------------------------
// sa_pkg.sv - UVM package for the systolic_array testbench
//
// DUT parameters live here once; tb_top reads them from the package so the
// DUT, interface and classes can never disagree.
// -----------------------------------------------------------------------
package sa_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    localparam int DATA_WIDTH = 16;
    localparam int ACC_WIDTH  = 32;
    localparam int N          = 4;

    // Cycles to wait after the last skewed feed before C is final.
    // The last product meets in PE(N-1,N-1) N-1 cycles after the last feed;
    // a few extra cycles of margin cost nothing because zeros are fed.
    localparam int DRAIN_CYCLES = N + 2;

    typedef logic signed [DATA_WIDTH-1:0] data_t;
    typedef logic signed [ACC_WIDTH-1:0]  acc_t;
    localparam data_t DATA_MAX = {1'b0, {(DATA_WIDTH-1){1'b1}}};   //  32767
    localparam data_t DATA_MIN = {1'b1, {(DATA_WIDTH-1){1'b0}}};   // -32768

    // operand value classes - same split as the coverage bins
    typedef enum {V_ANY, V_MIN, V_NEG, V_ZERO, V_POS, V_MAX} vclass_e;

    typedef data_t mat_t [N][N];
    typedef acc_t  cmat_t[N][N];

    typedef virtual sa_if #(DATA_WIDTH, ACC_WIDTH, N) sa_vif_t;

    `include "sa_seq_item.sv"
    `include "sa_sequences.sv"
    `include "sa_driver.sv"
    `include "sa_monitor.sv"
    `include "sa_agent.sv"
    `include "sa_scoreboard.sv"
    `include "sa_coverage.sv"
    `include "sa_env.sv"
    `include "sa_tests.sv"

endpackage
