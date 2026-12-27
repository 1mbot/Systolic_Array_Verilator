// -----------------------------------------------------------------------
// systolic_array.v - N x N systolic array of MAC PEs (plain Verilog)
//
// Plain Verilog has no unpacked array ports / multi-dim array ports like
// SV does, so a_in, b_in and c_out are flattened into single wide buses:
//   a_in_flat  : N   entries of DATA_WIDTH bits -> row r = a_in_flat[r*DW +: DW]
//   b_in_flat  : N   entries of DATA_WIDTH bits -> col c = b_in_flat[c*DW +: DW]
//   c_out_flat : N*N entries of ACC_WIDTH  bits -> PE(r,c) = c_out_flat[(r*N+c)*AW +: AW]
// The internal skew buses a_wire/b_wire are flattened the same way.
// -----------------------------------------------------------------------
module systolic_array #(
    parameter DATA_WIDTH = 16,
    parameter ACC_WIDTH  = 32,
    parameter N          = 4     // array is N x N
)(
    input                             clk,
    input                             reset,
    input signed      [N*DATA_WIDTH-1:0]     a_in_flat,               // left edge feed
    input signed      [N*DATA_WIDTH-1:0]     b_in_flat,                // top edge feed
    output signed     [N*N*ACC_WIDTH-1:0]    c_out_flat                // PE accumulators
);

    // a_wire_flat : N*(N+1) entries of DATA_WIDTH bits, index = row*(N+1)+col
    // b_wire_flat : (N+1)*N entries of DATA_WIDTH bits, index = row*N+col
    wire signed [N*(N+1)*DATA_WIDTH-1:0] a_wire_flat;
    wire signed [(N+1)*N*DATA_WIDTH-1:0] b_wire_flat;

    genvar r, c;
    generate
        // tie the array's left edge to the external a inputs
        for (r = 0; r < N; r = r + 1) begin : g_a_edge
            assign a_wire_flat[(r*(N+1)+0)*DATA_WIDTH +: DATA_WIDTH] =
                $signed(a_in_flat[r*DATA_WIDTH +: DATA_WIDTH]);
        end

        // tie the array's top edge to the external b inputs
        for (c = 0; c < N; c = c + 1) begin : g_b_edge
            assign b_wire_flat[(0*N+c)*DATA_WIDTH +: DATA_WIDTH] =
                $signed(b_in_flat[c*DATA_WIDTH +: DATA_WIDTH]);
        end

        // instantiate the PE grid -> N*N = 16 instances for N=4
        for (r = 0; r < N; r = r + 1) begin : ROW
            for (c = 0; c < N; c = c + 1) begin : COL
                processing_element #(
                    .DATA_WIDTH (DATA_WIDTH),
                    .ACC_WIDTH  (ACC_WIDTH)
                ) pe_inst (
                    .clk   (clk),
                    .reset (reset),
                    .ain   (a_wire_flat[(r*(N+1)+c)*DATA_WIDTH   +: DATA_WIDTH]),
                    .bin   (b_wire_flat[(r*N+c)*DATA_WIDTH       +: DATA_WIDTH]),
                    .aout  (a_wire_flat[(r*(N+1)+c+1)*DATA_WIDTH +: DATA_WIDTH]),
                    .bout  (b_wire_flat[((r+1)*N+c)*DATA_WIDTH   +: DATA_WIDTH]),
                    .cout  (c_out_flat[(r*N+c)*ACC_WIDTH         +: ACC_WIDTH])
                );
            end
        end
    endgenerate

endmodule