// -----------------------------------------------------------------------
// sa_if.sv - interface between the UVM testbench and systolic_array
//
// start / done are TB-only marker signals (not DUT ports). The driver
// pulses start on the first skewed feed cycle and done once the pipeline
// has drained, so the monitor knows exactly when to capture inputs and
// when c_out_flat holds a finished result.
//
// Timing convention (same as tb_systolic_array.v):
//   driver  drives on negedge clk
//   monitor samples on posedge clk
// -----------------------------------------------------------------------
interface sa_if #(
    parameter DATA_WIDTH = 16,
    parameter ACC_WIDTH  = 32,
    parameter N          = 4
)(
    input logic clk
);
    logic                              reset;
    logic signed [N*DATA_WIDTH-1:0]    a_in_flat;
    logic signed [N*DATA_WIDTH-1:0]    b_in_flat;
    logic signed [N*N*ACC_WIDTH-1:0]   c_out_flat;

    // TB-only markers
    logic                              start;
    logic                              done;

    // no X on the result bus once out of reset
    property p_no_x_after_reset;
        @(posedge clk) !reset |-> !$isunknown(c_out_flat);
    endproperty
    a_no_x_after_reset: assert property (p_no_x_after_reset)
        else $error("c_out_flat has X/Z bits while out of reset");

    // reset must clear every accumulator
    property p_reset_clears;
        @(posedge clk) reset |=> (c_out_flat == '0);
    endproperty
    a_reset_clears: assert property (p_reset_clears)
        else $error("c_out_flat not cleared by reset");

endinterface
