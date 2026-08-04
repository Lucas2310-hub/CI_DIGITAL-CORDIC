`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_test extends uvm_test;
    `uvm_component_utils(cordic_test)
    
    cordic_env      env;
    cordic_sequence seq;
    
    function new(string name = "cordic_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    //--------------------------------------------------
    // Build Phase
    //--------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // Criação do environment
        env = cordic_env::type_id::create("env", this);

        // Criação da sequence
        seq = cordic_sequence::type_id::create("seq");

        // Opcional: configurar número de transações
        seq.num_transactions = 100;
    endfunction
    
    //--------------------------------------------------
    // Run Phase
    //--------------------------------------------------
    virtual task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        `uvm_info("CORDIC_TEST", "Starting CORDIC sequence...", UVM_LOW)

        // Inicia a sequência no sequencer do agent
        seq.start(env.agent.sequencer);

        // Tempo extra para permitir finalização do último finished
        #250ns;

        `uvm_info("CORDIC_TEST", "Sequence finished.", UVM_LOW)

        phase.drop_objection(this);
    endtask

endclass
