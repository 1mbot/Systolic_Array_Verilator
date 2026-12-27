// -----------------------------------------------------------------------
// sa_coverage.sv - functional coverage on observed inputs
// -----------------------------------------------------------------------
class sa_coverage extends uvm_subscriber #(sa_item);
    `uvm_component_utils(sa_coverage)

    localparam data_t MAXV = DATA_MAX;
    localparam data_t MINV = DATA_MIN;

    // per-operation
    bit clear;
    bit a_is_identity, b_is_identity;

    covergroup cg_op;
        cp_clear : coverpoint clear { bins clear_first = {1}; bins accumulate = {0}; }
        cp_a_id  : coverpoint a_is_identity { bins yes = {1}; }
        cp_b_id  : coverpoint b_is_identity { bins yes = {1}; }
    endgroup

    // per-element operand values, crossed A x B for sign combinations
    data_t a_val, b_val;

    covergroup cg_elem;
        cp_a : coverpoint a_val {
            bins min      = {MINV};
            bins neg      = {[MINV+1 : -1]};
            bins zero     = {0};
            bins pos      = {[1 : MAXV-1]};
            bins max      = {MAXV};
        }
        cp_b : coverpoint b_val {
            bins min      = {MINV};
            bins neg      = {[MINV+1 : -1]};
            bins zero     = {0};
            bins pos      = {[1 : MAXV-1]};
            bins max      = {MAXV};
        }
        x_ab : cross cp_a, cp_b;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_op   = new();
        cg_elem = new();
    endfunction

    function bit is_identity(mat_t m);
        foreach (m[r, c]) if (m[r][c] != (r == c)) return 0;
        return 1;
    endfunction

    function void write(sa_item t);
        clear         = t.clear;
        a_is_identity = is_identity(t.A);
        b_is_identity = is_identity(t.B);
        cg_op.sample();

        // sample each multiply pair the array actually forms: A[r][k] * B[k][c]
        for (int r = 0; r < N; r++)
            for (int c = 0; c < N; c++)
                for (int k = 0; k < N; k++) begin
                    a_val = t.A[r][k];
                    b_val = t.B[k][c];
                    cg_elem.sample();
                end
    endfunction

    function void report_phase(uvm_phase phase);
    `uvm_info("COV", $sformatf("op coverage = %0.1f%%, operand coverage = %0.1f%%", cg_op.get_coverage(), cg_elem.get_coverage()), UVM_NONE)
    endfunction

endclass
