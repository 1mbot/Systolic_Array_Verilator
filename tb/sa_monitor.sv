// -----------------------------------------------------------------------
// sa_monitor.sv - passive observer of the DUT pins
//
// Input side : on start, reconstructs A and B from the skewed a_in/b_in
//              streams (independent of the driver's copy) and publishes an
//              sa_item on in_ap. item.clear = "reset was seen since the
//              previous operation".
// Output side: on done, snapshots c_out_flat and publishes an sa_result
//              on out_ap.
// -----------------------------------------------------------------------
class sa_monitor extends uvm_monitor;
    `uvm_component_utils(sa_monitor)

    sa_vif_t vif;

    uvm_analysis_port #(sa_item)   in_ap;
    uvm_analysis_port #(sa_result) out_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        in_ap  = new("in_ap",  this);
        out_ap = new("out_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(sa_vif_t)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "sa_vif_t not found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        bit saw_reset = 0;

        forever begin
            @(posedge vif.clk);

            if (vif.reset === 1'b1) begin
                saw_reset = 1;
                continue;
            end

            if (vif.start === 1'b1) begin
                sa_item it = sa_item::type_id::create("mon_in");
                it.clear   = saw_reset;
                saw_reset  = 0;
                capture_inputs(it);
                `uvm_info("MON", {"input observed\n", it.convert2string()}, UVM_HIGH)
                in_ap.write(it);
            end

            if (vif.done === 1'b1) begin
                sa_result res = sa_result::type_id::create("mon_out");
                for (int r = 0; r < N; r++)
                    for (int c = 0; c < N; c++)
                        res.C[r][c] = vif.c_out_flat[(r*N+c)*ACC_WIDTH +: ACC_WIDTH];
                `uvm_info("MON", {"result observed\n", res.convert2string()}, UVM_HIGH)
                out_ap.write(res);
            end
        end
    endtask

    // Called on the posedge where start is high (feed step t = 0).
    // Row r carries A[r][k] at step r+k; column c carries B[k][c] at step k+c.
    task capture_inputs(sa_item it);
        for (int t = 0; t <= 2*N-2; t++) begin
            if (t > 0) @(posedge vif.clk);
            for (int r = 0; r < N; r++)
                if (t - r >= 0 && t - r < N)
                    it.A[r][t-r] = vif.a_in_flat[r*DATA_WIDTH +: DATA_WIDTH];
            for (int c = 0; c < N; c++)
                if (t - c >= 0 && t - c < N)
                    it.B[t-c][c] = vif.b_in_flat[c*DATA_WIDTH +: DATA_WIDTH];
        end
    endtask

endclass
