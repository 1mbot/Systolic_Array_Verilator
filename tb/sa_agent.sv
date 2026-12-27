// -----------------------------------------------------------------------
// sa_agent.sv - sequencer + driver + monitor
// Set is_active = UVM_PASSIVE (config_db "is_active") to reuse the monitor
// when the array is driven by something else (e.g. the micro-CNN top).
// -----------------------------------------------------------------------
typedef uvm_sequencer #(sa_item) sa_sequencer;

class sa_agent extends uvm_agent;
    `uvm_component_utils(sa_agent)

    sa_sequencer sqr;
    sa_driver    drv;
    sa_monitor   mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = sa_monitor::type_id::create("mon", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sqr = sa_sequencer::type_id::create("sqr", this);
            drv = sa_driver   ::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass
