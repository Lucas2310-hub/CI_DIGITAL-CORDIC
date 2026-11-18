`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_agent extends uvm_agent;
    `uvm_component_utils(cordic_agent)

    cordic_driver    driver;
    cordic_sequencer sequencer;
    cordic_monitor monitor;

    cordic_agent_config cfg;

    uvm_analysis_port #(cordic_item) agent_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        agent_ap = new("agent_ap", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);


        // Recupera objeto de configuração
        if (!uvm_config_db#(cordic_agent_config)::get(this, "", "agent_cfg", cfg))
            `uvm_fatal(get_type_name(),
                "Configuração cfg não encontrada via config_db (agent_cfg)");


        if (cfg.vif == null)
            `uvm_fatal(get_type_name(), "Virtual interface não definido no cfg");


        driver = cordic_driver::type_id::create("driver", this);
        sequencer = cordic_sequencer::type_id::create("sequencer", this);
        monitor = cordic_monitor::type_id::create("monitor",this);

      // Propaga config aos subcomponentes
      uvm_config_db#(cordic_agent_config)::set(this, "driver",   "agent_cfg", cfg);
      uvm_config_db#(cordic_agent_config)::set(this, "monitor",  "agent_cfg", cfg);
      uvm_config_db#(cordic_agent_config)::set(this, "sequencer","agent_cfg", cfg);

      uvm_config_db#(virtual hiperbolic_cordic_param_if #(.WIDTH(`WIDTH)))::set(
          this, "monitor", "vif", cfg.vif);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
        monitor.item_collected_port.connect(agent_ap);
    endfunction

endclass
