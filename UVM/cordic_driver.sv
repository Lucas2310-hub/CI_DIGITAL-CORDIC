`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_driver extends uvm_driver #(cordic_item);
    `uvm_component_utils(cordic_driver)

    int unsigned width;
    virtual hiperbolic_cordic_param_if vif;
    bit pipeline_mode;
    
    cordic_agent_config cfg;

    cordic_item req;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(cordic_agent_config)::get(this, "", "agent_cfg", cfg)) begin
            `uvm_fatal("NOCFG", "cordic_agent_config não encontrado no config_db")
        end

        vif             = cfg.vif;
        width           = cfg.width;
        pipeline_mode   = cfg.pipeline_mode;

        if (vif == null) begin
            `uvm_fatal("NOVIF", "Virtual interface não configurada dentro do config")
        end

    endfunction
    
    virtual task run_phase(uvm_phase phase);
	// 2. Garante que o Driver começa a agir na PRÓXIMA borda de clock
        wait(vif.rst == 0);
	    `uvm_info("DRV", $sformatf("Modo PIPELINE: %0d | WIDTH = %0d", pipeline_mode, width), UVM_MEDIUM)

        forever begin
            seq_item_port.get_next_item(req);
            drive_transaction(req);
            seq_item_port.item_done();
        end
    endtask

    // Modulariza driving de sinais para clareza e manutenção
    virtual task drive_transaction(cordic_item trans);
	`uvm_info("DRV", $sformatf("Driving: %s", trans.convert2string()), UVM_LOW)
        
	vif.tb_cb.x <= trans.x & ((1 << trans.width) - 1);
        vif.tb_cb.y <= trans.y & ((1 << trans.width) - 1);
        vif.tb_cb.z <= '0; // ou trans.z se necessário
    


	vif.start <= 1;
	@(posedge vif.clk);
	vif.start <= 0;
	@(posedge vif.clk);

	// espera borda de subida de finished
	do begin
	    @(posedge vif.clk);
	end while (!vif.finished);
    endtask
    
endclass

