`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_sequencer extends uvm_sequencer #(cordic_item);
    `uvm_component_utils(cordic_sequencer)

    // Configuração do agent
    cordic_agent_config cfg;

    // Construtor
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // Build phase: busca o agent_config via uvm_config_db
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(cordic_agent_config)::get(this, "", "agent_cfg", cfg)) begin
            `uvm_fatal("SEQ", "cordic_agent_config não encontrado no sequencer")
        end
    endfunction

endclass
