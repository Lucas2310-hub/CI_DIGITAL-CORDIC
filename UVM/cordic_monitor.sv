`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_monitor extends uvm_monitor;
    `uvm_component_utils(cordic_monitor)
    
    virtual hiperbolic_cordic_param_if vif;
    uvm_analysis_port #(cordic_item) item_collected_port;
    cordic_agent_config cfg;

    cordic_item pending_trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction
    
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual hiperbolic_cordic_param_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set")

        if (!uvm_config_db#(cordic_agent_config)::get(this, "", "agent_cfg", cfg))
            `uvm_fatal("NOCFG", "Agent config not set")
    endfunction
    

    virtual task run_phase(uvm_phase phase);

    bit prev_fin = 0;

    forever begin
        @(negedge vif.clk);   // << usar clocking block

        if (vif.rst) begin
            prev_fin = 0;
            continue;
        end

        if (vif.finished && !prev_fin) begin
            cordic_item t = cordic_item::type_id::create("t");

            t.x     = vif.tb_cb.x;
            t.y     = vif.tb_cb.y;
            t.z_res = vif.tb_cb.z_res;

            item_collected_port.write(t);

            `uvm_info("MON",
                $sformatf("Monitored: %s",
                          t.convert2string()),
                UVM_MEDIUM)
        end

        prev_fin = vif.finished;
    end
    endtask

    
endclass

