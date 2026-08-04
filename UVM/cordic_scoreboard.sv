`include "uvm_macros.svh"
import uvm_pkg::*;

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
        longint signed sum_ext;
        int frac_bits = width - 4;

        real scale = real'(1 << frac_bits);

        int signed n_fixed;
        real n_real;
        real expected_real;
        int signed expected_fixed;

        int signed error_lsb;
        real error_real;
        real squared_error;

        int tolerance = 1; // ±1 LSB
        
        total_transactions++;

        // Calculate expected result
        sum_ext = trans.x + trans.y;
        n_fixed = sum_ext >>> 1;
        n_real  = n_fixed / scale;

        // Checagem domínio
        if (n_real <= 0.0) begin
            failed_transactions++;
            `uvm_error("SCB", "ln(n) indefinido para n <= 0")
            return;
        end
        // Modelo ideal        
        expected_real   = $ln(n_real) / 2.0;
        expected_fixed = $rtoi(expected_real * scale + 
                       (expected_real >= 0 ? 0.5 : -0.5));

        // Erro
        error_lsb  = trans.z_res - expected_fixed;
        error_real = error_lsb / scale;
        
        // Compare resultados com tolerância
        if ((error_lsb <= tolerance) &&
            (error_lsb >= -tolerance)) begin

            passed_transactions++;
            `uvm_info("SCB",
                $sformatf("PASSED: Exp=%0d Got=%0d Err=%0d LSB",
                           expected_fixed,
                           trans.z_res,
                           error_lsb),UVM_LOW)
        end
        else begin
            failed_transactions++;
            `uvm_error("SCB",
                $sformatf("FAIL: Exp=%0d Got=%0d Err=%0d LSB",
                           expected_fixed,
                           trans.z_res,
                           error_lsb))
        end

        squared_error = error_real * error_real;

        mse_accum_total += squared_error;
        mse_accum_batch += squared_error;

        batch_counter++;

        if (real_abs(error_real) > max_abs_error)
            max_abs_error = real_abs(error_real);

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

        if (total_transactions > 0) begin
            final_mse  = mse_accum_total / total_transactions;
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

