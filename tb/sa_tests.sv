// -----------------------------------------------------------------------
// sa_tests.sv - tests (select with +UVM_TESTNAME=<name>)
//
//   sa_small_rand_test : random signed 8-bit-range values   (default)
//   sa_full_rand_test  : random full 16-bit values (overflow/wrap)
//   sa_corner_test     : directed corners (zeros, max/min, identity, ...)
//   sa_accum_test      : back-to-back ops without reset (C += A x B)
//   sa_cross_test      : directed sweep of all 25 A-class x B-class pairs
//   sa_edge_rand_test  : random, biased 20% each to min/neg/zero/pos/max
//   sa_regress_test    : all of the above
//
// +NUM_ITEMS=<n> overrides the number of random operations.
// -----------------------------------------------------------------------
class sa_base_test extends uvm_test;
    `uvm_component_utils(sa_base_test)

    sa_env       env;
    int unsigned num_items = 20;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = sa_env::type_id::create("env", this);
        void'($value$plusargs("NUM_ITEMS=%d", num_items));
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    // override in derived tests
    virtual function sa_base_seq make_seq();
        return null;
    endfunction

    task run_phase(uvm_phase phase);
        sa_base_seq seq = make_seq();
        if (seq == null) return;
        phase.raise_objection(this);
        seq.num_items = num_items;
        seq.start(env.agt.sqr);
        #100ns;
        phase.drop_objection(this);
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server rs = uvm_report_server::get_server();
        if (rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL) == 0)
            `uvm_info("TEST", "\n*** TEST PASSED ***", UVM_NONE)
        else
            `uvm_info("TEST", "\n*** TEST FAILED ***", UVM_NONE)
    endfunction
endclass


class sa_small_rand_test extends sa_base_test;
    `uvm_component_utils(sa_small_rand_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function sa_base_seq make_seq();
        return sa_small_rand_seq::type_id::create("seq");
    endfunction
endclass


class sa_full_rand_test extends sa_base_test;
    `uvm_component_utils(sa_full_rand_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function sa_base_seq make_seq();
        return sa_full_rand_seq::type_id::create("seq");
    endfunction
endclass


class sa_corner_test extends sa_base_test;
    `uvm_component_utils(sa_corner_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function sa_base_seq make_seq();
        return sa_corner_seq::type_id::create("seq");
    endfunction
endclass


class sa_accum_test extends sa_base_test;
    `uvm_component_utils(sa_accum_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function sa_base_seq make_seq();
        return sa_accum_seq::type_id::create("seq");
    endfunction
endclass


// one pass = 25 ops; +NUM_ITEMS=<n> gives n passes with fresh values
class sa_cross_test extends sa_base_test;
    `uvm_component_utils(sa_cross_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
        num_items = 1;                // default: one pass, unless +NUM_ITEMS given
        super.build_phase(phase);
    endfunction
    virtual function sa_base_seq make_seq();
        return sa_cross_seq::type_id::create("seq");
    endfunction
endclass


class sa_edge_rand_test extends sa_base_test;
    `uvm_component_utils(sa_edge_rand_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function sa_base_seq make_seq();
        return sa_edge_rand_seq::type_id::create("seq");
    endfunction
endclass


class sa_regress_test extends sa_base_test;
    `uvm_component_utils(sa_regress_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual function sa_base_seq make_seq();
        return sa_regress_seq::type_id::create("seq");
    endfunction
endclass
