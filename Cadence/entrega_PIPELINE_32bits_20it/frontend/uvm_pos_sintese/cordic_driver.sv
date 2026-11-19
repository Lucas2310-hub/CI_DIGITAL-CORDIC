`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_driver extends uvm_driver #(cordic_item);
    `uvm_component_utils(cordic_driver)

    int unsigned width;
    virtual hiperbolic_cordic_param_if #(.WIDTH(`WIDTH)) vif;
    bit pipeline_mode;

    cordic_agent_config cfg;
    cordic_item req;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(cordic_agent_config)::get(
            this, "", "agent_cfg", cfg)) begin
            `uvm_fatal("NOCFG", "cordic_agent_config nao encontrado no config_db")
        end

        vif           = cfg.vif;
        width         = cfg.width;
        pipeline_mode = cfg.pipeline_mode;

        if (vif == null) begin
            `uvm_fatal("NOVIF", "Virtual interface nao configurada")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        wait (vif.rst == 0);

        `uvm_info("DRV",
            $sformatf("PIPELINE=%0d | WIDTH=%0d",
                      pipeline_mode, width),
            UVM_MEDIUM)

        if (pipeline_mode) begin
            drive_pipeline();
        end
        else begin
            forever begin
                seq_item_port.get_next_item(req);
                drive_transaction(req);
                seq_item_port.item_done();
            end
        end
    endtask

    // FSM: uma transacao por operacao; aguarda finished.
    virtual task drive_transaction(cordic_item trans);
        `uvm_info("DRV",
            $sformatf("Driving FSM: %s", trans.convert2string()),
            UVM_LOW)

        @(vif.tb_cb);
        vif.tb_cb.x     <= trans.x;
        vif.tb_cb.y     <= trans.y;
        vif.tb_cb.z     <= trans.z;
        vif.tb_cb.mode  <= trans.mode;
        vif.tb_cb.start <= 1'b1;

        @(vif.tb_cb);
        vif.tb_cb.start <= 1'b0;

        do begin
            @(vif.tb_cb);
        end while (vif.tb_cb.finished !== 1'b1);
    endtask

    // Pipeline: uma tentativa de envio por ciclo.
    // start acompanha entradas validas.
    virtual task drive_pipeline();
        forever begin
            @(vif.tb_cb);

            req = null;
            seq_item_port.try_next_item(req);

            if (req != null) begin
                vif.tb_cb.x     <= req.x;
                vif.tb_cb.y     <= req.y;
                vif.tb_cb.z     <= req.z;
                vif.tb_cb.mode  <= req.mode;
                vif.tb_cb.start <= 1'b1;

                `uvm_info("DRV",
                    $sformatf("Driving PIPELINE: %s",
                              req.convert2string()),
                    UVM_LOW)

                seq_item_port.item_done();
            end
            else begin
                vif.tb_cb.start <= 1'b0;
            end
        end
    endtask

endclass
