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
        int configured_count;
        int configured_mode;
        int configured_mixed;

        super.build_phase(phase);

        // Criação do environment
        env = cordic_env::type_id::create("env", this);

        // Criação da sequence
        seq = cordic_sequence::type_id::create("seq");

        // Padrão original: 100 transações hiperbólicas.
        seq.num_transactions = 100;

        // Configurações opcionais para selecionar os cenários de teste.
        if ($value$plusargs("NUM_TRANSACTIONS=%d", configured_count))
            seq.num_transactions = configured_count;

        if ($value$plusargs("CORDIC_MODE=%d", configured_mode)) begin
            if (configured_mode != 0 && configured_mode != 1)
                `uvm_fatal("CORDIC_TEST", "CORDIC_MODE deve ser 0 ou 1")
            seq.default_mode = bit'(configured_mode);
        end

        if ($value$plusargs("MIXED_MODES=%d", configured_mixed)) begin
            if (configured_mixed != 0 && configured_mixed != 1)
                `uvm_fatal("CORDIC_TEST", "MIXED_MODES deve ser 0 ou 1")
            seq.mixed_modes = bit'(configured_mixed);
        end

        // O scoreboard atual só processa lotes completos de 10 itens.
        if (seq.num_transactions <= 0 || (seq.num_transactions % 10) != 0)
            `uvm_fatal("CORDIC_TEST",
                "NUM_TRANSACTIONS deve ser positivo e multiplo de 10")
    endfunction

    //--------------------------------------------------
    // Run Phase
    //--------------------------------------------------
    virtual task run_phase(uvm_phase phase);
        bit timed_out;
        time timeout_limit;

        phase.raise_objection(this);

        `uvm_info("CORDIC_TEST",
            $sformatf("Starting CORDIC sequence: N=%0d, mode=%0d, mixed=%0d",
                      seq.num_transactions, seq.default_mode, seq.mixed_modes),
            UVM_LOW)

        // Inicia a sequência no sequencer do agent.
        seq.start(env.agent.sequencer);

        // Margem conservadora, considerando clock de 10 ns do TB.
        // Abrange tanto o processamento sequencial quanto a pipeline.
        timeout_limit = (seq.num_transactions * (env.cfg.iterations + 10) + 100) * 10ns;
        timed_out = 0;

        fork
            begin
                wait (env.scoreboard.total_transactions >= seq.num_transactions);
            end
            begin
                #(timeout_limit);
                timed_out = 1;
            end
        join_any
        disable fork;

        if (timed_out)
            `uvm_fatal("CORDIC_TEST",
                $sformatf("Timeout: processadas=%0d, esperadas=%0d",
                          env.scoreboard.total_transactions, seq.num_transactions))

        if (env.scoreboard.total_transactions != seq.num_transactions)
            `uvm_fatal("CORDIC_TEST", "Quantidade de transacoes verificada incorreta")

        if (env.scoreboard.failed_transactions != 0)
            `uvm_error("CORDIC_TEST",
                $sformatf("Teste com %0d falhas", env.scoreboard.failed_transactions))

        `uvm_info("CORDIC_TEST",
            $sformatf("Sequence finished. Processadas=%0d, aprovadas=%0d, falhas=%0d",
                      env.scoreboard.total_transactions,
                      env.scoreboard.passed_transactions,
                      env.scoreboard.failed_transactions), UVM_LOW)

        phase.drop_objection(this);
    endtask

endclass
