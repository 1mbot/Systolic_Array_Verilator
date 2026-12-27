// -----------------------------------------------------------------------
// sa_sequences.sv - stimulus sequences
// -----------------------------------------------------------------------

// Common base: number of items is settable from the test
class sa_base_seq extends uvm_sequence #(sa_item);
    `uvm_object_utils(sa_base_seq)

    int unsigned num_items = 10;

    function new(string name = "sa_base_seq");
        super.new(name);
    endfunction

    // Send an already-filled item
    task send(sa_item it);
        start_item(it);
        finish_item(it);
    endtask
endclass


// Random signed values in [-128:127]. Each item clears first.
class sa_small_rand_seq extends sa_base_seq;
    `uvm_object_utils(sa_small_rand_seq)

    function new(string name = "sa_small_rand_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            sa_item it = sa_item::type_id::create("it");

            start_item(it);

            if (!it.randomize() with {
                clear == 1;

                A[0][0] inside {[-128:127]};
                A[0][1] inside {[-128:127]};
                A[0][2] inside {[-128:127]};
                A[0][3] inside {[-128:127]};
                A[1][0] inside {[-128:127]};
                A[1][1] inside {[-128:127]};
                A[1][2] inside {[-128:127]};
                A[1][3] inside {[-128:127]};
                A[2][0] inside {[-128:127]};
                A[2][1] inside {[-128:127]};
                A[2][2] inside {[-128:127]};
                A[2][3] inside {[-128:127]};
                A[3][0] inside {[-128:127]};
                A[3][1] inside {[-128:127]};
                A[3][2] inside {[-128:127]};
                A[3][3] inside {[-128:127]};

                B[0][0] inside {[-128:127]};
                B[0][1] inside {[-128:127]};
                B[0][2] inside {[-128:127]};
                B[0][3] inside {[-128:127]};
                B[1][0] inside {[-128:127]};
                B[1][1] inside {[-128:127]};
                B[1][2] inside {[-128:127]};
                B[1][3] inside {[-128:127]};
                B[2][0] inside {[-128:127]};
                B[2][1] inside {[-128:127]};
                B[2][2] inside {[-128:127]};
                B[2][3] inside {[-128:127]};
                B[3][0] inside {[-128:127]};
                B[3][1] inside {[-128:127]};
                B[3][2] inside {[-128:127]};
                B[3][3] inside {[-128:127]};
            }) begin
                `uvm_fatal("RAND", "sa_item randomize failed")
            end

            finish_item(it);
        end
    endtask
endclass


// Unconstrained 16-bit signed values.
// Checks wrapping modulo 2^ACC_WIDTH.
class sa_full_rand_seq extends sa_base_seq;
    `uvm_object_utils(sa_full_rand_seq)

    function new(string name = "sa_full_rand_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            sa_item it = sa_item::type_id::create("it");

            start_item(it);

            if (!it.randomize() with {
                clear == 1;
            }) begin
                `uvm_fatal("RAND", "sa_item randomize failed")
            end

            finish_item(it);
        end
    endtask
endclass


// Several back-to-back multiplies WITHOUT reset in between: C += A x B.
class sa_accum_seq extends sa_base_seq;
    `uvm_object_utils(sa_accum_seq)

    function new(string name = "sa_accum_seq");
        super.new(name);
    endfunction

    task body();
        for (int i = 0; i < num_items; i++) begin
            sa_item it = sa_item::type_id::create("it");

            start_item(it);

            if (!it.randomize() with {
                clear == (i == 0);

                A[0][0] inside {[-1000:1000]};
                A[0][1] inside {[-1000:1000]};
                A[0][2] inside {[-1000:1000]};
                A[0][3] inside {[-1000:1000]};
                A[1][0] inside {[-1000:1000]};
                A[1][1] inside {[-1000:1000]};
                A[1][2] inside {[-1000:1000]};
                A[1][3] inside {[-1000:1000]};
                A[2][0] inside {[-1000:1000]};
                A[2][1] inside {[-1000:1000]};
                A[2][2] inside {[-1000:1000]};
                A[2][3] inside {[-1000:1000]};
                A[3][0] inside {[-1000:1000]};
                A[3][1] inside {[-1000:1000]};
                A[3][2] inside {[-1000:1000]};
                A[3][3] inside {[-1000:1000]};

                B[0][0] inside {[-1000:1000]};
                B[0][1] inside {[-1000:1000]};
                B[0][2] inside {[-1000:1000]};
                B[0][3] inside {[-1000:1000]};
                B[1][0] inside {[-1000:1000]};
                B[1][1] inside {[-1000:1000]};
                B[1][2] inside {[-1000:1000]};
                B[1][3] inside {[-1000:1000]};
                B[2][0] inside {[-1000:1000]};
                B[2][1] inside {[-1000:1000]};
                B[2][2] inside {[-1000:1000]};
                B[2][3] inside {[-1000:1000]};
                B[3][0] inside {[-1000:1000]};
                B[3][1] inside {[-1000:1000]};
                B[3][2] inside {[-1000:1000]};
                B[3][3] inside {[-1000:1000]};
            }) begin
                `uvm_fatal("RAND", "sa_item randomize failed")
            end

            finish_item(it);
        end
    endtask
endclass


// Directed corner cases
class sa_corner_seq extends sa_base_seq;

    `uvm_object_utils(sa_corner_seq)

    localparam data_t MAXV = DATA_MAX;
    localparam data_t MINV = DATA_MIN;

    function new(string name = "sa_corner_seq");
        super.new(name);
    endfunction

    function sa_item fill(string name, data_t a_val, data_t b_val);
        sa_item it = sa_item::type_id::create(name);

        it.clear = 1;

        foreach (it.A[r, c]) begin
            it.A[r][c] = a_val;
            it.B[r][c] = b_val;
        end

        return it;
    endfunction

    task body();
        sa_item it;

        // All zeros
        send(fill("zeros", 0, 0));

        // All ones
        send(fill("ones", 1, 1));

        // Maximum values
        send(fill("max_max", MAXV, MAXV));

        // Minimum values
        send(fill("min_min", MINV, MINV));

        // Maximum multiplied by minimum
        send(fill("max_min", MAXV, MINV));

        // Identity x random
        it = sa_item::type_id::create("ident_A");

        if (!it.randomize() with { clear == 1; }) begin
            `uvm_fatal("RAND", "randomize failed")
        end

        foreach (it.A[r, c])
            it.A[r][c] = (r == c);

        send(it);

        // Random x identity
        it = sa_item::type_id::create("ident_B");

        if (!it.randomize() with { clear == 1; }) begin
            `uvm_fatal("RAND", "randomize failed")
        end

        foreach (it.B[r, c])
            it.B[r][c] = (r == c);

        send(it);

        // Checkerboard signs
        it = sa_item::type_id::create("checker");
        it.clear = 1;

        foreach (it.A[r, c]) begin
            it.A[r][c] = ((r + c) % 2)
                         ? -data_t'(r*N + c + 1)
                         :  data_t'(r*N + c + 1);

            it.B[r][c] = ((r + c) % 2)
                         ?  data_t'(c*N + r + 1)
                         : -data_t'(c*N + r + 1);
        end

        send(it);

        // One-hot routing cases
        for (int k = 0; k < N; k++) begin
            it = fill($sformatf("onehot_%0d", k), 0, 0);

            it.A[N-1-k][k] = 7;
            it.B[k][k]     = 3;

            send(it);
        end
    endtask
endclass


// Directed sweep of every A/B value-class pair
class sa_cross_seq extends sa_base_seq;
    `uvm_object_utils(sa_cross_seq)

    function new(string name = "sa_cross_seq");
        super.new(name);
        num_items = 1;
    endfunction

    task body();
        vclass_e classes[] = '{V_MIN, V_NEG, V_ZERO, V_POS, V_MAX};

        repeat (num_items) begin
            foreach (classes[i]) begin
                foreach (classes[j]) begin
                    sa_item it = sa_item::type_id::create(
                        $sformatf("x_%s_%s",
                                  classes[i].name(),
                                  classes[j].name())
                    );

                    it.a_cls = classes[i];
                    it.b_cls = classes[j];

                    start_item(it);

                    if (!it.randomize() with { clear == 1; }) begin
                        `uvm_fatal("RAND",
                                   $sformatf("randomize failed for %s",
                                             it.get_name()))
                    end

                    finish_item(it);
                end
            end
        end
    endtask
endclass


// Random values biased toward boundary classes
class sa_edge_rand_seq extends sa_base_seq;
    `uvm_object_utils(sa_edge_rand_seq)

    function new(string name = "sa_edge_rand_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_items) begin
            sa_item it = sa_item::type_id::create("it");

            start_item(it);

            if (!it.randomize() with {
                clear == 1;

                A[0][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[0][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[0][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[0][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                A[1][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[1][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[1][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[1][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                A[2][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[2][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[2][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[2][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                A[3][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[3][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[3][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                A[3][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                B[0][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[0][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[0][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[0][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                B[1][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[1][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[1][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[1][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                B[2][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[2][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[2][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[2][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};

                B[3][0] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[3][1] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[3][2] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
                B[3][3] dist {DATA_MIN := 1, [DATA_MIN+1:-1] :/ 1, 0 := 1, [1:DATA_MAX-1] :/ 1, DATA_MAX := 1};
            }) begin
                `uvm_fatal("RAND", "sa_item randomize failed")
            end

            finish_item(it);
        end
    endtask
endclass


// Everything, in one regression
class sa_regress_seq extends sa_base_seq;
    `uvm_object_utils(sa_regress_seq)

    function new(string name = "sa_regress_seq");
        super.new(name);
    endfunction

    task body();
        sa_corner_seq corner_seq =
            sa_corner_seq::type_id::create("corner_seq");

        sa_small_rand_seq small_seq =
            sa_small_rand_seq::type_id::create("small_seq");

        sa_full_rand_seq full_seq =
            sa_full_rand_seq::type_id::create("full_seq");

        sa_accum_seq accum_seq =
            sa_accum_seq::type_id::create("accum_seq");

        sa_cross_seq cross_seq =
            sa_cross_seq::type_id::create("cross_seq");

        sa_edge_rand_seq edge_seq =
            sa_edge_rand_seq::type_id::create("edge_seq");

        small_seq.num_items = num_items;
        full_seq.num_items  = num_items;
        edge_seq.num_items  = num_items;
        accum_seq.num_items = 5;
        cross_seq.num_items = 1;

        corner_seq.start(m_sequencer, this);
        cross_seq.start(m_sequencer, this);
        edge_seq.start(m_sequencer, this);
        small_seq.start(m_sequencer, this);
        full_seq.start(m_sequencer, this);
        accum_seq.start(m_sequencer, this);
        small_seq.start(m_sequencer, this);
    endtask
endclass