`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_env extends uvm_env;
    `uvm_component_utils(cordic_env)
    
    cordic_agent agent;
    cordic_agent_config cfg;
    cordic_scoreboard scoreboard;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        cfg = cordic_agent_config::type_id::create("cfg");
        cfg.load_plusargs();

        if (!uvm_config_db#(virtual hiperbolic_cordic_param_if #(.WIDTH(`WIDTH)))::get(
            this, "", "vif", cfg.vif
        )) begin
            `uvm_fatal("NOVIF", "Interface cordic_if não encontrada no config_db")
        end

        if (cfg.vif == null) 
            `uvm_fatal("NOVIF", "Virtual interface não configurada no config_db");

        cfg.width = cfg.vif.width;
        cfg.iterations = cfg.vif.iterations;
        cfg.pipeline_mode = cfg.vif.pipeline_mode;
        
        uvm_config_db#(cordic_agent_config)::set(this,"agent","agent_cfg",cfg);
        uvm_config_db#(cordic_agent_config)::set(this,"scoreboard","agent_cfg",cfg);

        agent = cordic_agent::type_id::create("agent", this);
        scoreboard = cordic_scoreboard::type_id::create("scoreboard", this);
    endfunction
    
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.agent_ap.connect(scoreboard.item_collected_export);
    endfunction
endclass
