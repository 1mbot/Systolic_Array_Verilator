// -----------------------------------------------------------------------
// sa_scoreboard.sv - reference model + checker
//
// Model mirrors the PE exactly:  cout <= cout + ain*bin  in ACC_WIDTH
// signed arithmetic, so overflow wraps modulo 2^ACC_WIDTH just like RTL.
// Accumulator state is kept across operations and cleared only when the
// monitor reports that reset was seen (item.clear).
// -----------------------------------------------------------------------
`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_out)

class sa_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(sa_scoreboard)

    uvm_analysis_imp_in  #(sa_item,   sa_scoreboard) in_imp;
    uvm_analysis_imp_out #(sa_result, sa_scoreboard) out_imp;

    acc_t model_acc[N][N];

    // expected results waiting for the DUT, plus the stimulus for messages
    typedef struct { cmat_t C; sa_item it; } exp_t;
    exp_t exp_q[$];

    int unsigned n_pass, n_fail, n_elem_err;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        in_imp  = new("in_imp",  this);
        out_imp = new("out_imp", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        foreach (model_acc[r, c]) model_acc[r][c] = '0;
    endfunction

    // golden: C (+)= A x B
    function void write_in(sa_item it);
        exp_t e;
        if (it.clear)
            foreach (model_acc[r, c]) model_acc[r][c] = '0;

        for (int r = 0; r < N; r++)
            for (int c = 0; c < N; c++)
                for (int k = 0; k < N; k++)
                    model_acc[r][c] += acc_t'(it.A[r][k]) * acc_t'(it.B[k][c]);

        e.C  = model_acc;
        e.it = it;
        exp_q.push_back(e);
    endfunction

    function void write_out(sa_result res);
        exp_t e;
        int   errs = 0;
        string msg = "";

        if (exp_q.size() == 0) begin
            `uvm_error("SB", "DUT produced a result with no expected value queued")
            return;
        end
        e = exp_q.pop_front();

        foreach (res.C[r, c])
            if (res.C[r][c] !== e.C[r][c]) begin
                errs++;
                msg = {msg, $sformatf("  C[%0d][%0d]: dut=%0d exp=%0d\n",
                                      r, c, res.C[r][c], e.C[r][c])};
            end

        if (errs == 0) begin
            n_pass++;
            `uvm_info("SB", $sformatf("op #%0d PASS", n_pass + n_fail), UVM_MEDIUM)
        end else begin
            n_fail++;
            n_elem_err += errs;
            `uvm_error("SB", $sformatf("op #%0d FAIL, %0d element(s) wrong\n%s%s%s%s",
                n_pass + n_fail, errs, msg, e.it.convert2string(),
                sa_result::cmat2str("expected", e.C),
                sa_result::cmat2str("dut", res.C)))
        end
    endfunction

    function void check_phase(uvm_phase phase);
        if (exp_q.size() != 0)
            `uvm_error("SB", $sformatf("%0d operation(s) never produced a result", exp_q.size()))
        if (n_pass + n_fail == 0)
            `uvm_error("SB", "no operations were checked")
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("\n==== SCOREBOARD: %0d ops checked, %0d pass, %0d fail (%0d bad elements) ====",
                                  n_pass + n_fail, n_pass, n_fail, n_elem_err), UVM_NONE)
    endfunction

endclass
