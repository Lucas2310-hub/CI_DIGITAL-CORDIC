`include "uvm_macros.svh"
import uvm_pkg::*;
import cordic_reference_model::*;

class cordic_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(cordic_scoreboard)
    
    uvm_analysis_imp #(cordic_item, cordic_scoreboard) item_collected_export;

    int unsigned width;

    cordic_fifo fifo;

    // Config
    cordic_agent_config cfg;
    
    //-----------------------------------------
    // Estatísticas básicas
    //-----------------------------------------
    int total_transactions = 0;
    int passed_transactions = 0;
    int failed_transactions = 0;

    //-----------------------------------------
    // Estatísticas numéricas
    //-----------------------------------------
    real mse_accum_total = 0.0;
    real mse_accum_batch = 0.0;

    real max_abs_error = 0.0;

    int  batch_counter = 0;
    int unsigned numerical_samples = 0;
    localparam int BATCH_SIZE = 10;

    // Função para obter absoluto de número real
    function real real_abs(real v);
        if (v < 0.0)
            real_abs = -v;
        else
            real_abs = v;
    endfunction
    
    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_export = new("item_collected_export", this);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(cordic_agent_config)::get(this, "", "agent_cfg", cfg))
            `uvm_fatal("SCB", "cordic_agent_config not found")

        fifo = cordic_fifo::type_id::create("fifo", this);
        width = cfg.width;
    endfunction

    virtual function void write(cordic_item trans);
        assert(fifo.try_put(trans)) else `uvm_error("SCB","FIFO full");
    endfunction

    task run_phase(uvm_phase phase);
        cordic_item batch[BATCH_SIZE];
        int i;

        forever begin

            // Coleta batch
            for(i=0; i<BATCH_SIZE; i++) begin
                fifo.get(batch[i]);
            end

            // Processa batch
            for(i=0; i<BATCH_SIZE; i++) begin
                process_transaction(batch[i]);
            end

            // Calcula MSE do batch
            if (batch_counter > 0) begin
                real mse_batch = mse_accum_batch / batch_counter;

                `uvm_info("SCB",
                    $sformatf("Batch MSE = %e", mse_batch),
                    UVM_LOW)

                // Reset batch
                mse_accum_batch = 0.0;
                batch_counter = 0;
            end        
        end
    endtask

    // Analysis port write method
    virtual function void process_transaction(cordic_item trans);
        cordic_fixed_result_t reference;
        cordic_real_result_t ideal;
        longint signed x_in, y_in, z_in, z_dut;
        longint signed error_lsb;
        real scale, error_real, squared_error;
        int tolerance = 1; // +/- 1 LSB

        total_transactions++;
        scale = 2.0 ** cfg.fw;

        // Trans.x/y/z podem ser vetores logic sem sinal: interpretar
        // explicitamente como complemento de dois e aplicar WIDTH.
        x_in  = cordic_wrap(longint'($signed(trans.x)), cfg.width);
        y_in  = cordic_wrap(longint'($signed(trans.y)), cfg.width);
        z_in  = cordic_wrap(longint'($signed(trans.z)), cfg.width);
        z_dut = cordic_wrap(longint'($signed(trans.z_res)), cfg.width);

        // Seleciona o modelo CORDIC conforme o modo da transacao.
        reference = cordic_reference(x_in, y_in, z_in,
                                     cfg.width, cfg.fw, cfg.iterations,
                                     trans.mode);
        error_lsb = z_dut - reference.z;

        // Apenas a referencia digital determina PASS/FAIL.
        if ((error_lsb <= tolerance) && (error_lsb >= -tolerance)) begin
            passed_transactions++;
            `uvm_info("SCB",
                $sformatf("PASSED: Exp=%0d Got=%0d Err=%0d LSB",
                          reference.z, z_dut, error_lsb), UVM_LOW)
        end else begin
            failed_transactions++;
            `uvm_error("SCB",
                $sformatf("FAIL: Exp=%0d Got=%0d Err=%0d LSB",
                          reference.z, z_dut, error_lsb))
        end

        // Apenas a referencia analitica alimenta as estatisticas.
        ideal = cordic_theoretical(real'(x_in)/scale,
                                  real'(y_in)/scale,
                                  real'(z_in)/scale,
                                  cfg.iterations, trans.mode);
        if (ideal.valid) begin
            error_real = (real'(z_dut)/scale) - ideal.z;
            squared_error = error_real * error_real;
            mse_accum_total += squared_error;
            mse_accum_batch += squared_error;
            batch_counter++;
            numerical_samples++;
            if (real_abs(error_real) > max_abs_error)
                max_abs_error = real_abs(error_real);
        end else begin
            `uvm_info("SCB",
                "Entrada fora do dominio/regiao de convergencia: sem estatistica numerica",
                UVM_LOW)
        end

        // Print periodic status
        if (total_transactions % BATCH_SIZE == 0) begin
            print_status();
        end
    endfunction
    
    function void print_status();
        `uvm_info("SCB", $sformatf("Scoreboard Status: Total=%0d, Passed=%0d, Failed=%0d", 
                                  total_transactions, passed_transactions, failed_transactions), UVM_LOW)
    endfunction
    
    // Report phase - final results
    virtual function void report_phase(uvm_phase phase);

        real final_mse;
        real final_rmse;

        if (numerical_samples > 0) begin
            final_mse  = mse_accum_total / numerical_samples;
            final_rmse = $sqrt(final_mse);
        end
        else begin
            final_mse  = 0.0;
            final_rmse = 0.0;
        end

        `uvm_info("SCB", "==============================", UVM_NONE)
        `uvm_info("SCB", " SCOREBOARD FINAL RESULTS ", UVM_NONE)
        `uvm_info("SCB", "==============================", UVM_NONE)

        `uvm_info("SCB",
            $sformatf("Total Transactions: %0d", total_transactions),
            UVM_NONE)

        `uvm_info("SCB",
            $sformatf("Passed: %0d", passed_transactions),
            UVM_NONE)

        `uvm_info("SCB",
            $sformatf("Failed: %0d", failed_transactions),
            UVM_NONE)

        `uvm_info("SCB",
            $sformatf("Final MSE  = %e", final_mse),
            UVM_NONE)

        `uvm_info("SCB",
            $sformatf("Final RMSE = %e", final_rmse),
            UVM_NONE)

        `uvm_info("SCB",
            $sformatf("Max Abs Error = %e", max_abs_error),
            UVM_NONE)

        if (failed_transactions == 0)
            `uvm_info("SCB", "*** TEST PASSED ***", UVM_NONE)
        else
            `uvm_error("SCB", "*** TEST FAILED ***")

    endfunction
    
endclass
