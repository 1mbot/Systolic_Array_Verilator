// -----------------------------------------------------------------------
// sa_driver.sv - turns an sa_item into the skewed systolic feed
//
// For feed step t = 0 .. 2N-2:
//   row r of a_in carries A[r][t-r]   (0 when out of range)
//   col c of b_in carries B[t-c][c]   (0 when out of range)
// This is the same schedule as tb_systolic_array.v, generalised to any N.
// After the feed it drives zeros for DRAIN_CYCLES and pulses done.
// -----------------------------------------------------------------------
class sa_driver extends uvm_driver #(sa_item);
    `uvm_component_utils(sa_driver)

    sa_vif_t vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(sa_vif_t)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "sa_vif_t not found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        idle();
        do_reset(5);                           // power-on reset
        forever begin
            seq_item_port.get_next_item(req);
            `uvm_info("DRV", {"driving\n", req.convert2string()}, UVM_HIGH)
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask

    task idle();
        vif.a_in_flat <= '0;
        vif.b_in_flat <= '0;
        vif.start     <= 1'b0;
        vif.done      <= 1'b0;
    endtask

    task do_reset(int cycles);
        @(negedge vif.clk);
        vif.reset <= 1'b1;
        repeat (cycles) @(negedge vif.clk);
        vif.reset <= 1'b0;
    endtask

    task drive_item(sa_item it);
        logic signed [N*DATA_WIDTH-1:0] a_bus, b_bus;

        if (it.clear) do_reset(2);

        // skewed feed
        for (int t = 0; t <= 2*N-2; t++) begin
            @(negedge vif.clk);
            a_bus = '0;
            b_bus = '0;
            for (int r = 0; r < N; r++)
                if (t - r >= 0 && t - r < N)
                    a_bus[r*DATA_WIDTH +: DATA_WIDTH] = it.A[r][t-r];
            for (int c = 0; c < N; c++)
                if (t - c >= 0 && t - c < N)
                    b_bus[c*DATA_WIDTH +: DATA_WIDTH] = it.B[t-c][c];
            vif.a_in_flat <= a_bus;
            vif.b_in_flat <= b_bus;
            vif.start     <= (t == 0);
        end

        // drain with zeros (zero products leave the accumulators unchanged)
        @(negedge vif.clk);
        idle();
        repeat (DRAIN_CYCLES - 1) @(negedge vif.clk);

        // result is final - tell the monitor
        vif.done <= 1'b1;
        @(negedge vif.clk);
        vif.done <= 1'b0;
    endtask

endclass
