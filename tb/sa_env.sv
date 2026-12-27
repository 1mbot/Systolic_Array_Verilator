// -----------------------------------------------------------------------
// sa_env.sv - agent + scoreboard + coverage
// -----------------------------------------------------------------------
class sa_env extends uvm_env;
    `uvm_component_utils(sa_env)

    sa_agent      agt;
    sa_scoreboard sb;
    sa_coverage   cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = sa_agent     ::type_id::create("agt", this);
        sb  = sa_scoreboard::type_id::create("sb",  this);
        cov = sa_coverage  ::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agt.mon.in_ap .connect(sb.in_imp);
        agt.mon.out_ap.connect(sb.out_imp);
        agt.mon.in_ap .connect(cov.analysis_export);
    endfunction

endclass
