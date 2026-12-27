// -----------------------------------------------------------------------
// sa_seq_item.sv - one matrix-multiply operation
//
// sa_item      : stimulus (A, B, clear) - also what the input monitor
//                reconstructs from the skewed a_in/b_in streams
// sa_result    : what the output monitor sees on c_out_flat
//
// clear = 1 -> driver pulses reset first, so the DUT computes C = A x B.
// clear = 0 -> accumulators are kept,   so the DUT computes C += A x B.
//
// (uvm_field_* macros don't handle 2-D arrays, so plain utils are used.)
// -----------------------------------------------------------------------
class sa_item extends uvm_sequence_item;
    `uvm_object_utils(sa_item)

    rand data_t A[N][N];
    rand data_t B[N][N];
    rand bit    clear;

    // Optional knobs (not random): force every element of A / B into one
    // value class. V_ANY = no restriction.
    vclass_e a_cls = V_ANY;
    vclass_e b_cls = V_ANY;

    constraint c_clear_default { soft clear == 1'b1; }

    constraint c_value_class {
        foreach (A[i, j]) {
            (a_cls == V_MIN)  -> (A[i][j] == DATA_MIN);
            (a_cls == V_NEG)  -> (A[i][j] inside {[DATA_MIN+1 : -1]});
            (a_cls == V_ZERO) -> (A[i][j] == 0);
            (a_cls == V_POS)  -> (A[i][j] inside {[1 : DATA_MAX-1]});
            (a_cls == V_MAX)  -> (A[i][j] == DATA_MAX);
        }
        foreach (B[i, j]) {
            (b_cls == V_MIN)  -> (B[i][j] == DATA_MIN);
            (b_cls == V_NEG)  -> (B[i][j] inside {[DATA_MIN+1 : -1]});
            (b_cls == V_ZERO) -> (B[i][j] == 0);
            (b_cls == V_POS)  -> (B[i][j] inside {[1 : DATA_MAX-1]});
            (b_cls == V_MAX)  -> (B[i][j] == DATA_MAX);
        }
    }

    function new(string name = "sa_item");
        super.new(name);
    endfunction

    function string convert2string();
        return {$sformatf("clear=%0b\n", clear), mat2str("A", A), mat2str("B", B)};
    endfunction

    static function string mat2str(string name, mat_t m);
        string s;
        s = $sformatf("  %s:\n", name);
        for (int r = 0; r < N; r++) begin
            s = {s, "   "};
            for (int c = 0; c < N; c++) s = {s, $sformatf(" %7d", m[r][c])};
            s = {s, "\n"};
        end
        return s;
    endfunction

endclass


class sa_result extends uvm_sequence_item;
    `uvm_object_utils(sa_result)

    acc_t C[N][N];

    function new(string name = "sa_result");
        super.new(name);
    endfunction

    static function string cmat2str(string name, cmat_t m);
        string s;
        s = $sformatf("  %s:\n", name);
        for (int r = 0; r < N; r++) begin
            s = {s, "   "};
            for (int c = 0; c < N; c++) s = {s, $sformatf(" %12d", m[r][c])};
            s = {s, "\n"};
        end
        return s;
    endfunction

    function string convert2string();
        return cmat2str("C", C);
    endfunction

endclass
